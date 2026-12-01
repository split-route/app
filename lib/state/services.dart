import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/resolver_address.dart';
import '../domain/snapshot_builder.dart';
import '../domain/sync.dart';
import '../link/daemon_link.dart';
import '../link/service_installer.dart';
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
final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('override in main'));
final listFilesProvider = Provider<ListFiles>((ref) => throw UnimplementedError('override in main'));
final secretsProvider = Provider<Secrets>((ref) => throw UnimplementedError('override in main'));
/// Bumps when a sign-in changes (what the servers' "needs sign-in" depends on).
final secretsChangesProvider = StreamProvider<void>((ref) => ref.watch(secretsProvider).changes);
final repoProvider = Provider<Repository>((ref) => Repository(ref.watch(databaseProvider)));
/// Where the Swift app kept its data; tests point it elsewhere.
final legacyRootProvider = Provider<LegacyRoot>((ref) => LegacyRoot.standard());
final legacyImporterProvider = Provider<LegacyImporter>((ref) => LegacyImporter(
      root: ref.watch(legacyRootProvider),
      repo: ref.watch(repoProvider),
      files: ref.watch(listFilesProvider),
      secrets: ref.watch(secretsProvider),
      setPref: <T>(k, v) => ref.read(prefsProvider.notifier).set(k, v),
    ));
final nativeProvider = Provider<NativeApi>((ref) => defaultNative());
final fetcherProvider = Provider<Fetcher>((ref) => HttpFetcher());
final installerProvider = Provider<ServiceInstaller>((ref) => ServiceInstaller());

/// The privileged service over its local socket.
final apiProvider = Provider<ServiceApi>((ref) {
  final link = DaemonLink();
  ref.onDispose(link.close);
  return LinkedService(link);
});

final serverRowsProvider = StreamProvider<List<Server>>((ref) => ref.watch(repoProvider).watchServers());
final subscriptionRowsProvider = StreamProvider<List<Subscription>>((ref) => ref.watch(repoProvider).watchSubscriptions());
final profileRowsProvider = StreamProvider<List<Profile>>((ref) => ref.watch(repoProvider).watchProfiles());
final ruleRowsProvider = StreamProvider<List<Rule>>((ref) {
  final profile = ref.watch(prefsProvider.select((p) => p.get(D.profile)));
  return ref.watch(repoProvider).watchRules(profile);
});

/// The preferences whose change reaches the service: everything the snapshot is built from.
const _snapshotPrefs = <PrefKey<dynamic>>[
  D.vpnOn, D.selectedServer, D.routingOn, D.finalAction, D.finalServer, D.profile, //
  K.killSwitch, K.killSwitchLan, K.blockIpv6, K.blockStun, K.blockQuic, K.bootstrap, K.tlsFingerprint, //
  K.dnsType, K.dnsServer, K.tunStack, K.tunMtu,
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
    sync = SupervisorSync(ref.watch(apiProvider), _build, onState: (s) {
      state = s;
      _markRefused(s);
    });
    ref.onDispose(() {
      _poll?.cancel();
      sync.dispose();
    });

    void dirty<T>(T? previous, T next) => sync.markDirty();
    ref.listen(serverRowsProvider, dirty);
    ref.listen(ruleRowsProvider, dirty);
    ref.listen(suspendedProvider, (a, b) => sync.markDirty());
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

    _poll = Timer.periodic(const Duration(seconds: 2), (_) => unawaited(sync.poll()));
    unawaited(sync.poll());
    return const SyncState();
  }

  /// The service turns a refused sign-in into a failed tunnel (so it is never sent again). The app marks the server too: it asks for
  /// a new sign-in and sends nothing until it has one, whatever else triggers a snapshot (retrying bad credentials locks accounts).
  void _markRefused(SyncState s) {
    final secrets = ref.read(secretsProvider);
    for (final e in s.status?.tunnels.entries ?? const <MapEntry<String, pb.TunnelStatus>>[]) {
      if (e.value.state == 'failed' && e.value.error.contains('refused by the server') && !secrets.isRefused(e.key)) {
        unawaited(secrets.markRefused(e.key));
      }
    }
  }

  Future<BuiltSnapshot> _build(Set<String> retry, bool loadAll, int? rev) async {
    final repo = ref.read(repoProvider);
    final p = ref.read(prefsProvider);
    final files = ref.read(listFilesProvider);
    final servers = await repo.servers();
    final rules = await repo.rules(p.get(D.profile));
    final finalServer = p.get(D.finalServer);
    return buildSnapshot(SnapshotInput(
      vpn: p.get(D.vpnOn),
      servers: servers,
      rules: rules,
      listsOn: p.get(D.routingOn),
      selectedId: p.get(D.selectedServer).isEmpty ? null : p.get(D.selectedServer),
      finalAction: p.get(D.finalAction),
      finalServerId: finalServer.isEmpty ? null : finalServer,
      blockQuic: p.get(K.blockQuic),
      blockStun: p.get(K.blockStun),
      blockIpv6: p.get(K.blockIpv6),
      tlsFingerprint: p.get(K.tlsFingerprint),
      bootstrap: const {'auto', 'system'}.contains(p.get(K.bootstrap)) ? p.get(K.bootstrap) : (canonicalResolver(p.get(K.bootstrap)) ?? 'auto'),
      dnsType: p.get(K.dnsType),
      // A stored address the service would refuse is sent as the default: one bad setting must not stop the VPN.
      dnsServer: canonicalResolver(p.get(K.dnsServer)) ?? '',
      tunStack: p.get(K.tunStack),
      tunMtu: p.get(K.tunMtu),
      killSwitch: p.get(K.killSwitch),
      killSwitchLan: p.get(K.killSwitchLan),
      secrets: ref.read(secretsProvider).forSnapshot,
      retry: retry,
      loadAll: loadAll,
      suspended: ref.read(suspendedProvider),
      serviceRev: rev,
      listText: (r) => files.text(r.id),
      listData: (r) => files.data(r.id),
    ));
  }
}

final syncProvider = NotifierProvider<SyncNotifier, SyncState>(SyncNotifier.new);
