import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../domain/fake_ip_range.dart';
import '../domain/resolver_address.dart';
import '../domain/proxy_credentials.dart' show newProxyPassword;
import '../domain/snapshot_builder.dart';
import '../domain/sync.dart';
import '../link/daemon_link.dart';
import '../link/service_installer.dart';
import '../link/update_installer.dart';
import '../native/native_api.dart';
import '../net/http.dart';
import '../store/database.dart';
import '../store/files.dart';
import '../store/legacy_import.dart';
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

/// Bumps when a sign-in changes (what the servers' "needs sign-in" depends on).
final secretsChangesProvider = StreamProvider<void>(
  (ref) => ref.watch(secretsProvider).changes,
);
final repoProvider = Provider<Repository>(
  (ref) => Repository(ref.watch(databaseProvider)),
);

/// Where the Swift app kept its data; tests point it elsewhere.
final legacyRootProvider = Provider<LegacyRoot>((ref) => LegacyRoot.standard());
final legacyImporterProvider = Provider<LegacyImporter>(
  (ref) => LegacyImporter(
    root: ref.watch(legacyRootProvider),
    repo: ref.watch(repoProvider),
    files: ref.watch(listFilesProvider),
    secrets: ref.watch(secretsProvider),
    setPref: <T>(k, v) => ref.read(prefsProvider.notifier).set(k, v),
  ),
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

/// The privileged service over its local socket.
final apiProvider = Provider<ServiceApi>((ref) {
  final link = DaemonLink();
  ref.onDispose(link.close);
  return LinkedService(link);
});

/// Every auto select mode with its subset, for the Auto rows and the snapshot.
final autoModeRowsProvider = StreamProvider<List<AutoModeWithServers>>((ref) => ref.watch(repoProvider).watchAutoModes());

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

/// The preferences whose change reaches the service: everything the snapshot is built from.
/// The resolver the settings keep, read once: null for the default, or when what is stored is none the service would accept.
ResolverEndpoint? _dnsEndpoint(Prefs p) {
  final raw = p.get(K.dnsServer);
  return raw.isEmpty ? null : parseResolverEndpoint(raw, type: p.get(K.dnsType));
}

const _snapshotPrefs = <PrefKey<dynamic>>[
  D.vpnOn,
  D.selectedServer,
  D.autoGroup,
  K.testMethod, K.testUrl, K.testTimeout,
  D.profile, //
  K.killSwitch,
  K.killSwitchLan,
  K.blockIpv6,
  K.blockStun,
  K.blockQuic,
  K.bootstrap,
  K.tlsFingerprint, K.tlsFragment, K.tlsRecordFragment, //
  K.dnsType, K.dnsServer, K.preferServerDns, K.fakeIp, K.fakeIpRange, K.tunMtu,
  D.proxyMode, D.proxyPort, D.proxyLan, D.proxyAuth, D.proxyUser,
];

/// Owns the [SupervisorSync] and the poll that drives it, and is what the rest of the app reads of the service.
class SyncNotifier extends Notifier<SyncState> {
  late final SupervisorSync sync;
  Timer? _poll;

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
        _markRefused(s);
      },
    );
    ref.onDispose(() {
      _poll?.cancel();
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
    List<Object?> seen(Prefs p) => [for (final k in _snapshotPrefs) p.get(k)];
    var last = seen(ref.read(prefsProvider));
    ref.listen(prefsProvider, (_, p) {
      final now = seen(p);
      for (var i = 0; i < now.length; i++) {
        if (now[i] != last[i]) {
          last = now;
          sync.markDirty();
          break;
        }
      }
    });

    _poll = Timer.periodic(
      const Duration(seconds: 2),
      (_) => unawaited(sync.poll()),
    );
    unawaited(sync.poll());
    return const SyncState();
  }

  /// The service turns a refused sign-in into a failed tunnel (so it is never sent again). The app marks the server too: it asks for
  /// a new sign-in and sends nothing until it has one, whatever else triggers a snapshot (retrying bad credentials locks accounts).
  void _markRefused(SyncState s) {
    final secrets = ref.read(secretsProvider);
    for (final e
        in s.status?.tunnels.entries ??
            const <MapEntry<String, pb.TunnelStatus>>[]) {
      if (e.value.state == 'failed' &&
          e.value.error.contains('refused by the server') &&
          !secrets.isRefused(e.key)) {
        unawaited(secrets.markRefused(e.key));
      }
    }
  }

  Future<BuiltSnapshot> _build(
    Set<String> retry,
    bool loadAll,
    int? rev,
  ) async {
    final repo = ref.read(repoProvider);
    final p = ref.read(prefsProvider);
    final files = ref.read(listFilesProvider);
    final servers = await repo.servers();
    final rules = await repo.rules(p.get(D.profile));
    // The default route belongs to the active profile (a profile that went away leaves the first one's).
    final profiles = await repo.profiles();
    final profile = profiles.where((x) => x.id == p.get(D.profile)).firstOrNull ?? profiles.firstOrNull;
    // The proxy's login. A shared proxy always has one, and the service refuses a snapshot that shares it without: if the secrets file
    // could not be read (or the password is gone), a new password is made here rather than sending no login, which would make the
    // service refuse everything, even turning the VPN off.
    final proxyLogin = p.get(D.proxyMode) && (p.get(D.proxyLan) || p.get(D.proxyAuth));
    if (proxyLogin && ref.read(secretsProvider).proxyPassword.isEmpty) {
      await ref.read(secretsProvider).setProxyPassword(newProxyPassword());
    }
    final autoGroup = p.get(D.autoGroup);
    AutoPlan? auto;
    if (autoGroup.isNotEmpty) {
      final gid = autoGroup == '-' ? null : autoGroup;
      final m = (await repo.autoModes()).where((x) => x.mode.groupId == gid && x.mode.chosen).firstOrNull;
      if (m != null) {
        auto = AutoPlan(
          groupId: gid,
          strategy: m.mode.strategy,
          hasSubset: m.mode.hasSubset,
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
    return buildSnapshot(
      SnapshotInput(
        auto: auto,
        testMethod: p.get(K.testMethod),
        testUrl: p.get(K.testUrl),
        testTimeoutSec: p.get(K.testTimeout),
        vpn: p.get(D.vpnOn),
        servers: servers,
        rules: rules,
        selectedId: p.get(D.selectedServer).isEmpty
            ? null
            : p.get(D.selectedServer),
        finalAction: profile?.finalAction ?? 'tunnel',
        finalServerId: (profile?.finalServerId ?? '').isEmpty ? null : profile!.finalServerId,
        blockQuic: p.get(K.blockQuic),
        blockStun: p.get(K.blockStun),
        blockIpv6: p.get(K.blockIpv6),
        tlsFingerprint: p.get(K.tlsFingerprint),
        tlsFragment: p.get(K.tlsFragment),
        tlsRecordFragment: p.get(K.tlsRecordFragment),
        bootstrap: const {'auto', 'system'}.contains(p.get(K.bootstrap))
            ? p.get(K.bootstrap)
            : (canonicalResolver(p.get(K.bootstrap)) ?? 'auto'),
        // A stored address the service would refuse is sent as the default: one bad setting must not stop the VPN. A stored URL
        // carries its own protocol.
        dnsType: _dnsEndpoint(p)?.type ?? p.get(K.dnsType),
        dnsServer: _dnsEndpoint(p)?.host ?? '',
        dnsPort: _dnsEndpoint(p)?.port ?? 0,
        dnsPath: _dnsEndpoint(p)?.path ?? '',
        // Like the resolver: a stored range the service would refuse is sent as the default, so one bad setting can't stop the VPN.
        fakeIp: p.get(K.fakeIp),
        fakeIpRange: canonicalFakeIpRange(p.get(K.fakeIpRange)) ?? '',
        preferServerDns: p.get(K.preferServerDns),
        tunMtu: p.get(K.tunMtu),
        killSwitch: p.get(K.killSwitch),
        killSwitchLan: p.get(K.killSwitchLan),
        proxyPort: p.get(D.proxyMode) ? p.get(D.proxyPort) : 0,
        proxyLan: p.get(D.proxyLan),
        // The login: the person's, or none for a loopback proxy that asked for none. A shared proxy always has one (the service
        // refuses it otherwise), and a missing password is never sent as an empty login.
        proxyUser: proxyLogin ? p.get(D.proxyUser) : '',
        proxyPass: proxyLogin ? ref.read(secretsProvider).proxyPassword : '',
        secrets: ref.read(secretsProvider).forSnapshot,
        retry: retry,
        loadAll: loadAll,
        suspended: ref.read(suspendedProvider),
        serviceRev: rev,
        listText: (r) => files.text(r.id),
        listData: (r) => files.data(r.id),
      ),
    );
  }
}

final syncProvider = NotifierProvider<SyncNotifier, SyncState>(
  SyncNotifier.new,
);
