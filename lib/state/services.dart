import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../core/platform.dart' show isAndroid, isMobile;
import '../domain/dns_list.dart';
import '../domain/fake_ip_range.dart';
import '../domain/proxy_credentials.dart' show httpPortBeside, newProxyPassword;
import '../domain/snapshot_builder.dart';
import '../domain/sync.dart';
import '../domain/warp.dart';
import '../link/daemon_link.dart';
import '../link/service_installer.dart';
import '../link/update_installer.dart';
import '../link/watch_client.dart';
import '../native/native_api.dart';
import '../net/http.dart';
import '../store/database.dart';
import '../store/files.dart';
import '../store/repository.dart';
import '../store/secrets.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'native_events.dart' show suspendedProvider;
import 'prefs.dart';

// What the app is built on. `main` (and the tests) override the first four with real or in-memory ones.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('override in main'),
);
final listFilesProvider = Provider<ListFiles>(
  (ref) => throw UnimplementedError('override in main'),
);
final secretsProvider = Provider<Secrets>(
  (ref) => throw UnimplementedError('override in main'),
);

/// Bumps when a sign-in changes (what the servers' "needs sign-in" depends on). It counts, because a provider whose value stays the same
/// tells nobody: without it only the first change after the app opened was seen.
final secretsChangesProvider = StreamProvider<int>((ref) {
  var n = 0;
  return ref.watch(secretsProvider).changes.map((_) => ++n);
});
final repoProvider = Provider<Repository>(
  (ref) => Repository(ref.watch(databaseProvider), ref.watch(secretsProvider)),
);

final nativeProvider = Provider<NativeApi>((ref) => defaultNative());
final fetcherProvider = Provider<Fetcher>((ref) => HttpFetcher());
final installerProvider = Provider<ServiceInstaller>(
  (ref) => ServiceInstaller(),
);
final downloaderProvider = Provider<Downloader>((ref) => HttpFetcher());

/// Where downloaded updates are staged; `main` points it into the app's support directory.
final updatesDirProvider = Provider<Directory>(
  (ref) => Directory(p.join(Directory.systemTemp.path, 'splitroute-updates')),
);
final updateInstallerProvider = Provider<UpdateInstaller>(
  (ref) => UpdateInstaller(
    fetcher: ref.watch(fetcherProvider),
    downloader: ref.watch(downloaderProvider),
    root: ref.watch(updatesDirProvider),
  ),
);

/// The privileged service over its local socket. On Android the core is the app's own: a call that finds it gone starts it again.
final apiProvider = Provider<ServiceApi>((ref) {
  final link = DaemonLink();
  ref.onDispose(link.close);
  return LinkedService(
    link,
    revive: isAndroid
        ? () {
            final prefs = ref.read(prefsProvider);
            return ServiceInstaller.reviveCore(vpnOn: prefs.get(D.vpnOn), vpn: !prefs.get(D.proxyMode));
          }
        : null,
  );
});

/// Every auto select mode with its subset, for the Auto rows and the snapshot.
final autoModeRowsProvider = StreamProvider<List<AutoModeWithServers>>(
  (ref) => ref.watch(repoProvider).watchAutoModes(),
);

final serverRowsProvider = StreamProvider<List<Server>>(
  (ref) => ref.watch(repoProvider).watchServers(),
);
final subscriptionRowsProvider = StreamProvider<List<Subscription>>(
  (ref) => ref.watch(repoProvider).watchSubscriptions(),
);
final profileRowsProvider = StreamProvider<List<Profile>>(
  (ref) => ref.watch(repoProvider).watchProfiles(),
);
final ruleRowsProvider = StreamProvider<List<Rule>>((ref) {
  final profile = ref.watch(prefsProvider.select((p) => p.get(D.profile)));
  return ref.watch(repoProvider).watchRules(profile);
});

/// The resolvers the tunnels use: what is stored that the service would accept, and the default when nothing is.
List<DnsEntry> _tunnelDns(Prefs p) => tunnelDnsEntries(
  p.get(K.dnsList),
  legacyType: p.get(K.dnsType),
  legacyServer: p.get(K.dnsServer),
);

/// Whether the kill switch can hold with the VPN switched off too. Not on Android: the block there ends with the app's process, so the
/// system's own "Block connections without VPN" does it.
final killAlwaysOfferedProvider = Provider<bool>((ref) => !isAndroid && (ref.watch(syncProvider.select((s) => s.status?.apiRev)) ?? killAlwaysRev) >= killAlwaysRev);

/// Whether it does: the kill switch is on, set to, and the tunnel (not the local proxy) is what it guards.
final killAlwaysProvider = Provider<bool>((ref) => ref.watch(killAlwaysOfferedProvider) && ref.watch(prefsProvider.select((p) => p.get(K.killSwitch) && p.get(K.killSwitchAlways) && !p.get(D.proxyMode))));

/// Whether there is no internet now because of it: the VPN is off and the service says the block is in force.
final internetBlockedProvider = Provider<bool>((ref) =>
    ref.watch(killAlwaysProvider) && !ref.watch(prefsProvider.select((p) => p.get(D.vpnOn))) && ref.watch(syncProvider.select((s) => s.status?.killSwitch.armed ?? false)));

/// The preferences whose change reaches the service: everything the snapshot is built from.
const snapshotPrefs = <PrefKey<dynamic>>[
  D.vpnOn,
  D.selectedServer,
  D.autoGroup,
  K.testUrl,
  D.profile, //
  K.killSwitch,
  K.killSwitchAlways,
  K.killSwitchLan,
  K.blockStun,
  K.blockDnsBypass,
  K.blockQuic,
  K.statistics,
  K.usage,
  K.tlsFingerprint, K.tlsFragment, K.tlsRecordFragment, //
  K.dnsType,
  K.dnsServer,
  K.dnsList,
  K.dnsDirect,
  K.preferServerDns,
  K.fakeIp,
  K.fakeIpRange,
  K.tunStack,
  K.tunMtu,
  K.tunExclude,
  K.otherVpn,
  K.dnsHosts, K.mdns, K.dnsCache, K.dnsCacheSize, K.dnsStale, //
  K.udpTimeout, K.udpMapping, K.udpFiltering, K.udpNatMax, //
  K.warp, K.warpProtocol, K.warpMtu, K.warpServer, K.warpPort, K.warpName, //
  D.proxyMode, D.proxyPort, D.proxyHttpPort, D.proxyLan, D.proxyShare, D.proxyAuth, D.proxyUser,
];

/// Whether the service is being installed or replaced: it is gone for a moment and comes back by itself.
class ServiceReplaced extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final serviceReplacedProvider = NotifierProvider<ServiceReplaced, bool>(ServiceReplaced.new);

/// Owns the [SupervisorSync] and the poll that drives it, and is what the rest of the app reads of the service.
class SyncNotifier extends Notifier<SyncState> {
  late final SupervisorSync sync;
  Timer? _poll;
  WatchClient<pb.WatchEvent>? _watch;
  int _ticks = 0;
  bool _background = false; // a phone's app that is out of sight: the stream is closed and the poll slow
  Timer? _pauseTimer;
  AppLifecycleListener? _lifecycle;
  final _speeds = StreamController<pb.SpeedSample>.broadcast();

  /// The per-second speeds the service pushes (empty while the stream is down).
  Stream<pb.SpeedSample> get speeds => _speeds.stream;

  final _autoTests = StreamController<pb.AutoTest>.broadcast();

  /// Auto select's own test results, each as the service has it (empty while the stream is down or the service is older than rev 35).
  Stream<pb.AutoTest> get autoTests => _autoTests.stream;

  /// A connectivity test sets this: the service then loads every server, OpenVPN ones too.
  set loadAll(bool v) {
    sync.loadAll = v;
    sync.markDirty();
  }

  @override
  SyncState build() {
    sync = SupervisorSync(
      ref.watch(apiProvider),
      _build,
      onState: (s) {
        state = s;
        _startWatch(s);
      },
    );
    ref.onDispose(() {
      _poll?.cancel();
      unawaited(_watch?.stop());
      _pauseTimer?.cancel();
      _lifecycle?.dispose();
      unawaited(_speeds.close());
      unawaited(_autoTests.close());
      sync.dispose();
    });

    void dirty<T>(T? previous, T next) => sync.markDirty();
    ref.listen(serverRowsProvider, dirty);
    ref.listen(ruleRowsProvider, dirty);
    ref.listen(profileRowsProvider, dirty);
    ref.listen(autoModeRowsProvider, dirty);
    ref.listen(suspendedProvider, (a, b) => sync.markDirty());
    // A new proxy password (or any sign-in) must reach the service, which holds the one it was last sent.
    ref.listen(secretsChangesProvider, dirty);
    // Prefs reads the live store, so the old and the new object can't be compared: keep the values last seen.
    List<Object?> seen(Prefs p) => [for (final k in snapshotPrefs) p.get(k)];
    var last = seen(ref.read(prefsProvider));
    ref.listen(prefsProvider, (_, p) {
      final now = seen(p), vpn = snapshotPrefs.indexOf(D.vpnOn);
      if (last[vpn] == true && now[vpn] == false) sync.turnedOff();
      for (var i = 0; i < now.length; i++) {
        if (now[i] != last[i]) {
          last = now;
          sync.markDirty();
          break;
        }
      }
    });

    // The service's stream carries the changes, so while it is open the poll is only a safety net (every 30 s); it is the 2 s poll again the
    // moment the stream is down, and against a service without the stream, always.
    _poll = Timer.periodic(const Duration(seconds: 2), (_) {
      if ((_watch?.live == true || _background) && ++_ticks % 15 != 0) return;
      unawaited(sync.poll());
    });
    unawaited(sync.poll());
    return const SyncState();
  }

  /// Opens the service's event stream once it is known to have one. A service older than that is only polled.
  void _startWatch(SyncState s) {
    if (_watch != null ||
        s.link != LinkState.up ||
        (s.status?.apiRev ?? 0) < streamApiRev) {
      return;
    }
    final api = ref.read(apiProvider);
    _watch = WatchClient<pb.WatchEvent>(
      api.watch,
      onEvent: (e) {
        if (e.hasStatus()) unawaited(sync.onStatus(e.status));
        if (e.hasSpeed()) _speeds.add(e.speed);
        if (e.hasAutoTest()) _autoTests.add(e.autoTest);
      },
      onLive: (v) {
        ref.read(watchLiveProvider.notifier).set(v);
        if (!v) _ticks = 0;
      },
    )..start();
    // A phone's app out of sight gets no use of the stream and would wake for every event: it is closed after a short while and opened
    // again on return (the status it opens with, and a pull of the traffic buckets, make up for what passed). Desktop windows stay live.
    if (isMobile && _lifecycle == null) {
      _lifecycle = AppLifecycleListener(
        onStateChange: (st) {
          final away =
              st == AppLifecycleState.paused || st == AppLifecycleState.hidden;
          _pauseTimer?.cancel();
          if (away) {
            _pauseTimer = Timer(const Duration(seconds: 20), () {
              _background = true;
              unawaited(_watch?.stop());
            });
          } else if (st == AppLifecycleState.resumed) {
            if (_background) {
              _background = false;
              _watch?.start();
            }
            unawaited(sync.poll());
          }
        },
      );
      // An engine started with no screen (Android's Quick Settings tile) sees no change of state until the app is opened: it starts
      // out of sight.
      final st = WidgetsBinding.instance.lifecycleState;
      if (st != AppLifecycleState.resumed && st != AppLifecycleState.inactive) {
        _background = true;
        unawaited(_watch?.stop());
      }
    }
  }

  pb.WarpSpec? _warpSpec(Prefs p, String position) => warpSpec(
    position: position,
    protocol: p.get(K.warpProtocol),
    account: ref.read(secretsProvider).warpAccount,
    mtu: p.get(K.warpMtu),
    server: p.get(K.warpServer),
    port: p.get(K.warpPort),
    serverName: p.get(K.warpName),
  );

  /// What the service would be sent now, with the servers' credentials.
  Future<pb.Snapshot> snapshot() async => (await _build(const {}, false, state.status?.apiRev)).snapshot;

  Future<BuiltSnapshot> _build(
    Set<String> retry,
    bool loadAll,
    int? rev,
  ) async {
    final repo = ref.read(repoProvider);
    final p = ref.read(prefsProvider);
    final files = ref.read(listFilesProvider);
    // With their credentials, which the database does not hold.
    final secrets = ref.read(secretsProvider);
    final servers = [for (final s in await repo.servers()) s.copyWith(options: secrets.withCredentials(s.id, s.protocol, s.options))];
    final rules = await repo.rules(p.get(D.profile));
    final profiles = await repo.profiles();
    // The saved profile, or the first when it was removed (what the routing page shows too).
    final profile = profiles.where((x) => x.id == p.get(D.profile)).firstOrNull ?? profiles.firstOrNull;
    // The proxy in the VPN's place, or beside it for other devices. Its login: if the secrets file could not be read (or the password is
    // gone), a new password is made here rather than sending no login, which would open the proxy to everyone.
    final beside = !p.get(D.proxyMode) && p.get(D.proxyShare);
    final proxyLogin = (p.get(D.proxyMode) || beside) && p.get(D.proxyAuth);
    if (proxyLogin && ref.read(secretsProvider).proxyPassword.isEmpty) {
      await ref.read(secretsProvider).setProxyPassword(newProxyPassword());
    }
    final autoGroup = p.get(D.autoGroup);
    AutoPlan? auto;
    if (autoGroup.isNotEmpty) {
      final gid = autoGroup == '-' ? null : autoGroup;
      final m = (await repo.autoModes())
          .where((x) => x.mode.subscriptionId == gid && x.mode.chosen)
          .firstOrNull;
      if (m != null) {
        auto = AutoPlan(
          groupId: gid,
          strategy: m.mode.strategy,
          hasSubset: m.mode.hasSubset,
          country: m.mode.country,
          subset: m.servers,
          activeCount: m.mode.activeCount,
          toleranceMs: m.mode.toleranceMs,
          tolerancePct: m.mode.tolerancePct,
          minStayS: m.mode.minStayS,
          intervalS: m.mode.intervalS,
          jitterWeight: m.mode.jitterWeight,
          maxSwitches: m.mode.maxSwitches,
          stickyTtlS: m.mode.stickyTtlS,
        );
      }
    }
    final tunnelDns = _tunnelDns(p);
    return buildSnapshot(
      SnapshotInput(
        appsOutsideVpn: isAndroid,
        auto: auto,
        testUrl: p.get(K.testUrl),
        testTimeoutSec: checkTimeoutSec,
        vpn: p.get(D.vpnOn),
        servers: servers,
        rules: rules,
        selectedId: p.get(D.selectedServer).isEmpty
            ? null
            : p.get(D.selectedServer),
        blockQuic: p.get(K.blockQuic),
        blockStun: p.get(K.blockStun),
        blockDnsBypass: p.get(K.blockDnsBypass),
        usage: p.get(K.statistics) && p.get(K.usage),
        tlsFingerprint: p.get(K.tlsFingerprint),
        tlsFragment: p.get(K.tlsFragment),
        tlsRecordFragment: p.get(K.tlsRecordFragment),
        // A stored address the service would refuse is sent as the default: one bad setting must not stop the VPN. A stored URL
        // carries its own protocol.
        dnsType: tunnelDns.first.endpoint?.type ?? '',
        dnsServer: tunnelDns.first.endpoint?.host ?? '',
        dnsPort: tunnelDns.first.endpoint?.port ?? 0,
        dnsPath: tunnelDns.first.endpoint?.path ?? '',
        dnsFallback: tunnelDns.skip(1).toList(),
        dnsDirect: directDnsEntries(p.get(K.dnsDirect)),
        // Like the resolver: a stored range the service would refuse is sent as the default, so one bad setting can't stop the VPN.
        fakeIp: p.get(K.fakeIp),
        fakeIpRange: canonicalFakeIpRange(p.get(K.fakeIpRange)) ?? '',
        preferServerDns: p.get(K.preferServerDns),
        tunStack: p.get(K.tunStack),
        tunMtu: p.get(K.tunMtu),
        tunExclude: p.get(K.tunExclude),
        otherVpn: p.get(K.otherVpn),
        dnsHosts: p.get(K.dnsHosts),
        mdns: p.get(K.mdns),
        dnsCache: p.get(K.dnsCache),
        dnsCacheSize: p.get(K.dnsCacheSize),
        dnsStale: p.get(K.dnsStale),
        warp: _warpSpec(p, p.get(K.warp)),
        warpAsServer: ref.read(secretsProvider).warpAccount == null ? null : _warpSpec(p, warpServer),
        udpTimeout: p.get(K.udpTimeout),
        udpMapping: p.get(K.udpMapping),
        udpFiltering: p.get(K.udpFiltering),
        udpNatMax: p.get(K.udpNatMax),
        killSwitch: p.get(K.killSwitch),
        killSwitchAlways: p.get(K.killSwitchAlways) && !isAndroid,
        killSwitchLan: p.get(K.killSwitchLan),
        proxyPort: p.get(D.proxyMode) || beside ? p.get(D.proxyPort) : 0,
        proxyHttpPort: p.get(D.proxyMode) || beside ? httpPortBeside(p.get(D.proxyPort), p.get(D.proxyHttpPort)) : 0,
        proxyLan: beside || p.get(D.proxyLan),
        proxyBeside: beside,
        proxyUser: proxyLogin ? p.get(D.proxyUser) : '',
        proxyPass: proxyLogin ? ref.read(secretsProvider).proxyPassword : '',
        secrets: ref.read(secretsProvider).forSnapshot,
        retry: retry,
        loadAll: loadAll,
        suspended: ref.read(suspendedProvider),
        serviceRev: rev,
        listText: (r) => files.text(r.id),
        listData: (r) => files.data(r.id),
        listSets: (r) => files.sets(r.id),
        finalAction: profile?.finalAction ?? 'tunnel',
        finalServerId: profile?.finalServerId,
      ),
    );
  }
}

/// Whether the service's event stream is open now. A new stream (the first, or after a break) is the moment to fetch what was missed.
class WatchLive extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final watchLiveProvider = NotifierProvider<WatchLive, bool>(WatchLive.new);

final syncProvider = NotifierProvider<SyncNotifier, SyncState>(
  SyncNotifier.new,
);
