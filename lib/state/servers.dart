import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError, StatusCode;

import '../core/app_version.dart' show failureText;
import '../domain/credentials.dart' show takeOvpnSignIn;
import '../domain/describe.dart';
import '../domain/server_file.dart' show isClientFile, serverText;
import '../domain/server_form.dart' as form;
import '../domain/snapshot_builder.dart' show Secret, autoMembers, filesRev;
import '../domain/subscription_sync.dart';
import '../domain/warp.dart' show shownWarp, warpServer;
import '../link/daemon_link.dart' show streamApiRev;
import '../models/models.dart';
import '../net/http.dart';
import '../store/database.dart' as db;
import '../store/database.dart' show ServersCompanion, SubscriptionsCompanion;
import '../store/repository.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'connection.dart';
import 'navigation.dart';
import 'prefs.dart';
import 'server_risk.dart';
import 'services.dart';

// ───────────────────────── Servers

class ServersState {
  const ServersState({
    required this.servers,
    required this.subscriptions,
    this.selectedId,
    this.autoGroup = '',
    this.autoActive = const {},
    this.autoChecking = false,
    this.testing = const {},
    this.pings = const {},
    this.sortPings = const {},
    this.pingErrors = const {},
    this.query = '',
    this.pingFilter,
    this.updating = const {},
    this.message,
  });

  final List<Server> servers;
  final List<Subscription> subscriptions;
  final String? selectedId;

  /// The group whose Auto row is selected ('' none, '-' the servers with no subscription, else the subscription id).
  final String autoGroup;

  /// The servers in Auto's active set (the best few it keeps current), from the service.
  final Set<String> autoActive;
  final bool autoChecking;

  /// Group ids being tested; `''` is the hand-added group and `'*'` is every server.
  final Set<String> testing;

  /// Server id → milliseconds (null is a timeout).
  final Map<String, int?> pings;

  /// The results the list is sorted by: [pings] as of the last group or full test, Auto pass, or opening of the Servers page. A test of
  /// one server shows its result without moving its row.
  final Map<String, int?> sortPings;

  /// Server id → why its test failed, when it was not a plain timeout ("Not loaded", a TLS error...).
  final Map<String, String> pingErrors;
  final String query;

  /// Only servers that answered, or answered under this many ms; null shows all.
  final int? pingFilter;
  final Set<String> updating;

  /// The last thing that went wrong, for the page to show (a refused removal, a failed update).
  final String? message;

  Server? get selected {
    for (final s in servers) {
      if (s.id == selectedId) return s;
    }
    return null;
  }

  ServersState copyWith({
    List<Server>? servers,
    List<Subscription>? subscriptions,
    String? selectedId,
    Set<String>? testing,
    Map<String, int?>? pings,
    Map<String, int?>? sortPings,
    Map<String, String>? pingErrors,
    String? query,
    int? pingFilter,
    bool clearFilter = false,
    Set<String>? updating,
    String? message,
    bool clearMessage = false,
  }) =>
      ServersState(
        servers: servers ?? this.servers,
        subscriptions: subscriptions ?? this.subscriptions,
        selectedId: selectedId ?? this.selectedId,
        autoGroup: autoGroup,
        autoActive: autoActive,
        autoChecking: autoChecking,
        testing: testing ?? this.testing,
        pings: pings ?? this.pings,
        sortPings: sortPings ?? this.sortPings,
        pingErrors: pingErrors ?? this.pingErrors,
        query: query ?? this.query,
        pingFilter: clearFilter ? null : (pingFilter ?? this.pingFilter),
        updating: updating ?? this.updating,
        message: clearMessage ? null : (message ?? this.message),
      );
}

class ServersNotifier extends Notifier<ServersState> {
  // What lives only in the UI; the notifier outlives the rebuilds that follow a change in the database.
  var _pings = <String, int?>{};
  var _sortPings = <String, int?>{};
  var _pingErrors = <String, String>{};
  var _autoPassAt = 0; // the last full pass of Auto whose numbers were taken
  var _imported = false; // the service's last results are read once, at the start
  var _testing = <String>{};
  var _updating = <String>{};
  var _query = '';
  int? _pingFilter;
  String? _message;

  @override
  ServersState build() {
    ref.listen(syncProvider.select((s) => s.pushes), (_, _) => unawaited(_locate()));
    // Opening the Servers page sorts it by the latest results.
    ref.listen(navProvider.select((n) => n.page), (_, page) {
      if (page == Destination.servers) _set(sortPings: {..._pings});
    });
    final rows = ref.watch(serverRowsProvider).value ?? const <db.Server>[];
    final subs = ref.watch(subscriptionRowsProvider).value ?? const <db.Subscription>[];
    final selected = ref.watch(prefsProvider.select((p) => p.get(D.selectedServer)));
    // Rebuilt when a server's sign-in is refused (the service reports it failed); the sync itself changes every poll.
    ref.watch(syncProvider.select((s) => ([for (final e in s.status?.tunnels.entries ?? const <MapEntry<String, pb.TunnelStatus>>[]) if (e.value.state == 'failed' || e.value.state == 'needs_auth') e.key]..sort()).join(',')));
    // A test's lookup of where a server's traffic leaves: its country is kept in the row, so flags stay across runs and the next test can change them.
    ref.listen(syncProvider.select((s) => s.status?.exits), (_, e) => unawaited(_keepExits(e ?? const {})));
    ref.watch(secretsChangesProvider);
    // The connection going off ends the tests: they run through it, and a run left waiting holds the buttons and the service.
    ref.listen(connectionProvider.select((c) => c.phase), (prev, next) {
      if ((prev == Phase.on || prev == Phase.connecting) && (next == Phase.off || next == Phase.failed)) cancelTests();
    });
    // Auto's own tests, as the service makes them: each is the real answer of that server (a time, Timeout or the failure), shown at once.
    final autoTests = ref.read(syncProvider.notifier).autoTests.listen(_onAutoTest);
    ref.onDispose(autoTests.cancel);
    final secrets = ref.read(secretsProvider);
    final autoGroup = ref.watch(prefsProvider.select((p) => p.get(D.autoGroup)));
    // Auto's live state comes from the service: the server it is on, its active set, whether a pass is running.
    final autoKey = ref.watch(syncProvider.select((s) {
      final a = s.status?.hasAuto() == true ? s.status!.auto : null;
      return a == null ? '' : '${a.current}|${a.active.join(',')}|${a.checking}|${a.passAtMs}';
    }));
    var active = const <String>{};
    var checking = false;
    var autoCurrent = '';
    if (autoGroup.isNotEmpty && autoKey.isNotEmpty) {
      final parts = autoKey.split('|');
      autoCurrent = parts[0];
      active = parts[1].isEmpty ? const {} : parts[1].split(',').toSet();
      checking = parts[2] == 'true';
      // A full pass of Auto finished: its numbers are the newest for the group, so they are shown (and the list sorted by them).
      // A test the person runs after that is shown over them, until the next pass.
      final at = int.tryParse(parts[3]) ?? 0;
      if (at > _autoPassAt) {
        _autoPassAt = at;
        final a = ref.read(syncProvider).status?.auto;
        if (a != null) {
          _pings = {..._pings, for (final e in a.results.entries) e.key: e.value > 0 ? e.value : null};
          _sortPings = {..._pings};
          for (final e in a.results.entries) {
            if (e.value > 0) _pingErrors = {..._pingErrors}..remove(e.key);
          }
        }
      }
    }
    // The test results are the app's own. Once, when the service is first heard, the last ones it holds are taken (the numbers measured
    // while the app was closed); after that the app shows what it measured itself and the service's records are not read again.
    if (!_imported && ref.watch(syncProvider.select((s) => s.status != null))) {
      _imported = true;
      for (final e in ref.read(syncProvider).status!.tested.entries) {
        if (e.value.method != '' && e.value.method != 'connect') continue;
        if (_pings.containsKey(e.key)) continue;
        // An old answer says nothing about the server now: only those from the last hour are shown.
        if (DateTime.now().millisecondsSinceEpoch - e.value.atMs.toInt() > const Duration(hours: 1).inMilliseconds) continue;
        final ok = e.value.error.isEmpty && e.value.ms > 0;
        _pings = {..._pings, e.key: ok ? e.value.ms : null};
        if (!ok && e.value.error != 'Timeout' && e.value.error.isNotEmpty) {
          _pingErrors = {..._pingErrors, e.key: e.value.detail.isNotEmpty ? e.value.detail : e.value.error};
        }
      }
      _sortPings = {..._pings};
    }
    return ServersState(
      autoGroup: autoGroup,
      autoActive: active,
      autoChecking: checking,
      servers: [
        for (final r in rows)
          Server(
            id: r.id,
            // A provider's name that starts with a flag says the country itself: it is shown without the flag, and the flag is used as is.
            name: r.id == warpServer ? shownWarp(r.name) : leadingFlag(r.name)?.name ?? r.name,
            protocol: describeProtocol(r.protocol, r.options),
            kind: r.protocol,
            // The country kept for the server (the flag in its name, the address's, then where its traffic left from after a test), until
            // that is stored: the flag in the name (England's has no code, so it stays this way).
            flag: flagOf(r.country).ifEmpty(leadingFlag(r.name)?.flag ?? ''),
            groupId: r.subscriptionId,
            cdn: r.country == 'XC',
            needsAuth: r.needsAuth && secrets.serverSecret(r.id) == null,
          ),
      ],
      subscriptions: [
        for (final s in subs)
          Subscription(
            id: s.id,
            name: s.name,
            usedGb: s.usedBytes == null ? null : s.usedBytes! / 1e9,
            totalGb: s.totalBytes == null ? null : s.totalBytes! / 1e9,
            expiresInDays: s.expiresAt?.difference(DateTime.now()).inDays,
            expiresAt: s.expiresAt,
            webPageUrl: s.webPageUrl,
            supportUrl: s.supportUrl,
            updatedMinutesAgo: s.updatedAt == null ? 0 : DateTime.now().difference(s.updatedAt!).inMinutes,
          ),
      ],
      // While Auto is on, the server in use is the one it moved to.
      selectedId: autoCurrent.isNotEmpty ? autoCurrent : (selected.isEmpty ? firstServer([for (final r in rows) r.id]) : selected),
      testing: _testing,
      pings: _pings,
      sortPings: _sortPings,
      pingErrors: _pingErrors,
      query: _query,
      pingFilter: _pingFilter,
      updating: _updating,
      message: _message,
    );
  }

  void _onAutoTest(pb.AutoTest e) {
    final t = e.result;
    final ms = t.error.isEmpty && t.ms > 0 ? t.ms : null;
    // "The VPN is off" says nothing about the server itself: the last answer stays. "Not loaded" is shown: Auto could not test it.
    if (ms == null && t.error == 'The VPN is off') return;
    final errors = {..._pingErrors};
    if (ms != null || t.error.isEmpty || t.error == 'Timeout') {
      errors.remove(e.id);
    } else {
      errors[e.id] = t.detail.isNotEmpty ? '${t.error}: ${t.detail}' : t.error;
    }
    _set(pings: {..._pings, e.id: ms}, pingErrors: errors);
  }

  void _set({Set<String>? testing, Map<String, int?>? pings, Map<String, int?>? sortPings, Map<String, String>? pingErrors, Set<String>? updating, String? message, bool clearMessage = false}) {
    if (testing != null) _testing = testing;
    if (pings != null) _pings = pings;
    if (pingErrors != null) _pingErrors = pingErrors;
    if (updating != null) _updating = updating;
    if (clearMessage) _message = null;
    if (message != null) _message = message;
    if (sortPings != null) _sortPings = sortPings;
    state = state.copyWith(testing: _testing, pings: _pings, sortPings: _sortPings, pingErrors: _pingErrors, updating: _updating, message: _message, clearMessage: clearMessage);
  }

  Repository get _repo => ref.read(repoProvider);

  /// With servers present one is always selected: when none is (or the selected one is gone, or is a WARP nobody set up), the first becomes
  /// the active server.
  Future<void> _ensureSelected() async {
    final rows = await _repo.servers();
    final active = ref.read(prefsProvider).get(D.selectedServer);
    final first = firstServer([for (final r in rows) r.id]);
    if (first == null || first == active) return;
    if (!rows.any((x) => x.id == active) || ref.read(warpSetupProvider.notifier).needed(active)) await select(first, agreed: true);
  }

  /// Chooses a server. This is the only way out of Auto: its row is left when another server is chosen. [agreed]: it is not asked whether
  /// one that is not safe may be used (the server before it is gone).
  Future<void> select(String id, {bool agreed = false}) async {
    // While connected it would be used at once; off, connecting asks.
    if (ref.read(prefsProvider).get(D.vpnOn) && ref.read(warpSetupProvider.notifier).ask(id, () => unawaited(select(id)))) return;
    if (!agreed && ref.read(prefsProvider).get(D.vpnOn) && ref.read(unsafeServersProvider.notifier).ask([id], () => unawaited(select(id)))) return;
    final prefs = ref.read(prefsProvider.notifier);
    if (ref.read(prefsProvider).get(D.autoGroup).isNotEmpty) await prefs.set(D.autoGroup, '');
    await prefs.set(D.selectedServer, id);
    final recent = ref.read(prefsProvider).get(D.recentServers).split(',').where((x) => x.isNotEmpty && x != id);
    await prefs.set(D.recentServers, [id, ...recent.take(4)].join(','));
  }

  /// Selects a group's Auto row: the group's chosen mode moves the default route from now on.
  Future<void> selectAuto(String? groupId) async {
    final unsafe = ref.read(unsafeServersProvider.notifier);
    if (ref.read(prefsProvider).get(D.vpnOn) && unsafe.ask(unsafe.ofGroup(groupId), () => unawaited(selectAuto(groupId)))) return;
    final repo = ref.read(repoProvider);
    await repo.ensureAutoModes(groupId);
    // Auto never uses WARP, and it starts from the selected server.
    if (ref.read(prefsProvider).get(D.selectedServer) == warpServer) {
      final first = autoMembers(await repo.servers(), groupId).firstOrNull;
      if (first != null) await ref.read(prefsProvider.notifier).set(D.selectedServer, first.id);
    }
    await ref.read(prefsProvider.notifier).set(D.autoGroup, groupId ?? '-');
  }
  void setQuery(String q) {
    _query = q;
    state = state.copyWith(query: q);
  }

  void setPingFilter(int? ms) {
    _pingFilter = ms;
    state = ms == null ? state.copyWith(clearFilter: true) : state.copyWith(pingFilter: ms);
  }

  void clearMessage() => _set(clearMessage: true);

  /// Removes a server. Returns why it can't be, or null.
  /// Why these servers can't be deleted: the active (selected) server is never removed, the connection would be left with none.
  String? _activeBlock(Iterable<String> ids) {
    final active = ref.read(prefsProvider).get(D.selectedServer);
    if (active.isEmpty || !ids.contains(active)) return null;
    final name = state.servers.where((x) => x.id == active).firstOrNull?.name;
    return '${name == null ? 'The active server' : '"$name" is the active server'}; choose another server first.';
  }

  Future<String?> remove(String id) async {
    final block = _activeBlock([id]);
    if (block != null) {
      _set(message: block);
      return block;
    }
    try {
      await _repo.removeServer(id);
    } on StoreError catch (e) {
      _set(message: e.message);
      return e.message;
    }
    if (ref.read(prefsProvider).get(D.selectedServer) == id) await ref.read(prefsProvider.notifier).set(D.selectedServer, '');
    return null;
  }

  /// Removes several servers. A server another one goes through can only go after that one, so what is refused is tried again while
  /// anything still goes; null when all are gone, else why the rest could not.
  Future<String?> removeAll(Iterable<String> ids) async {
    final block = _activeBlock(ids);
    if (block != null) {
      _set(message: block);
      return block;
    }
    final left = [...ids];
    String? why;
    for (var progress = true; left.isNotEmpty && progress;) {
      progress = false;
      for (final id in [...left]) {
        why = await remove(id);
        if (why == null) {
          left.remove(id);
          progress = true;
        }
      }
    }
    return left.isEmpty ? null : why;
  }

  /// Completes when the running tests are to stop (the connection went off): each run holds the one it started with.
  var _stop = Completer<void>();

  /// Ends the tests that run: the service drops what has not answered, nothing is recorded for it, and the buttons are free again.
  void cancelTests() {
    if (!_stop.isCompleted) _stop.complete();
    _stop = Completer<void>();
    if (_testing.isNotEmpty) _set(testing: <String>{});
  }

  /// Tests servers, all through the engine, so it needs the connection on. One run at a time: while one runs, another is refused.
  /// [connect] false: only while the connection is already on (a test nobody asked for never turns the VPN on).
  Future<void> test({String? groupId, bool all = false, String? serverId, List<String>? ids, bool connect = true}) async {
    if (_testing.isNotEmpty) return;
    if (!connect && ref.read(connectionProvider).phase != Phase.on) return;
    final setup = ref.read(warpSetupProvider.notifier);
    // One of WARP asks for its account; so does one that has to connect to it first.
    final off = ref.read(connectionProvider).phase != Phase.on && ref.read(prefsProvider).get(D.autoGroup).isEmpty;
    if (setup.ask(serverId ?? (off ? state.selectedId ?? '' : ''), () => unawaited(test(groupId: groupId, all: all, serverId: serverId, ids: ids)))) return;
    // It turns the connection on first, which would ask the same and leave the test waiting.
    final unsafe = ref.read(unsafeServersProvider.notifier);
    if (const {Phase.off, Phase.failed}.contains(ref.read(connectionProvider).phase) && !ref.read(prefsProvider).get(D.vpnOn) && unsafe.ask(unsafe.inUse(), () => unawaited(test(groupId: groupId, all: all, serverId: serverId, ids: ids)))) return;
    // One server added or edited: its own row shows the progress. Several (a subscription update): only their groups do.
    final keys = all
        ? {'*'}
        : ids == null
            ? {serverId ?? groupId ?? ''}
            : ids.length == 1
                ? {ids.first}
                : {for (final s in state.servers) if (ids.contains(s.id)) s.groupId ?? ''};
    final single = serverId != null || ids?.length == 1;
    final targets = ids ?? [for (final s in state.servers) if (serverId != null ? s.id == serverId : (all || s.groupId == groupId) && _testable(s.id)) s.id];
    if (targets.isEmpty) return;
    final stop = _stop;
    bool stopped() => stop.isCompleted;
    _set(testing: {..._testing, ...keys});
    final p = ref.read(prefsProvider);
    final api = ref.read(apiProvider);
    // With the connection off it is turned on first (and left on), instead of every server showing Failed.
    if (!await _connected(stop)) {
      if (!stopped()) _set(testing: {..._testing}..removeAll(keys), message: 'Could not connect, so the servers were not tested.');
      return;
    }
    // The run replaces their last results: those go now, and each new one shows as it comes (a run cut short leaves them empty).
    _set(pings: {..._pings}..removeWhere((id, _) => targets.contains(id)), pingErrors: {..._pingErrors}..removeWhere((id, _) => targets.contains(id)));
    void record(String id, int? ms, String? why) {
      if (stopped()) return; // a test cut short says nothing about the server
      if (why != null) debugPrint('test $id: $why');
      final errors = {..._pingErrors};
      why == null ? errors.remove(id) : errors[id] = why;
      final pings = {..._pings, id: ms};
      // A group or every server is sorted again as each answers; one server keeps its place.
      _set(pings: pings, sortPings: single ? null : {..._sortPings, id: ms}, pingErrors: errors);
    }

    // A service with the stream (rev 34) runs the whole test in one call and sends each result as it is ready. If the stream breaks,
    // what has not answered is tested the old way, one call each.
    final pending = [...targets];
    if ((ref.read(syncProvider).status?.apiRev ?? 0) >= streamApiRev) {
      final done = Completer<void>();
      final sub = api.testStream(pending, url: p.get(K.testUrl), timeoutMs: testTimeoutSec * 1000).listen(
        (e) {
          pending.remove(e.id);
          final t = e.result;
          final ms = t.error.isEmpty && t.ms > 0 ? t.ms : null;
          record(e.id, ms, ms == null && t.error.isNotEmpty && t.error != 'Timeout' ? (t.detail.isNotEmpty ? '${t.error}: ${t.detail}' : t.error) : null);
        },
        onError: (Object e, StackTrace st) {
          if (!done.isCompleted) done.completeError(e, st);
        },
        onDone: () {
          if (!done.isCompleted) done.complete();
        },
        cancelOnError: true,
      );
      // Cancelling the call ends the run in the service too (it drops what has not answered).
      unawaited(stop.future.then((_) {
        unawaited(sub.cancel());
        if (!done.isCompleted) done.complete();
      }));
      try {
        await done.future;
      } on GrpcError catch (e) {
        debugPrint('test stream: $e');
        if (e.code == StatusCode.deadlineExceeded) {
          // The run is not coming back: what has not answered timed out (asking each again would wait the same).
          for (final id in pending) {
            record(id, null, null);
          }
          pending.clear();
        }
      } catch (e) {
        debugPrint('test stream: $e');
      }
    }
    var next = 0;
    Future<void> worker() async {
      while (next < pending.length && !stopped()) {
        final id = pending[next++];
        int? ms;
        String? why;
        try {
          final r = await api.test([id], url: p.get(K.testUrl), timeoutMs: testTimeoutSec * 1000);
          final t = r.results[id];
          ms = t != null && t.error.isEmpty && t.ms > 0 ? t.ms : null;
          if (ms == null && t != null && t.error.isNotEmpty && t.error != 'Timeout') why = t.detail.isNotEmpty ? '${t.error}: ${t.detail}' : t.error;
        } on GrpcError catch (e) {
          why = e.message ?? 'The service did not answer.';
        } catch (e) {
          why = '$e';
        }
        record(id, ms, why);
      }
    }

    await Future.wait([for (var i = 0; i < 10; i++) worker()]);
    if (!stopped()) _set(testing: {..._testing}..removeAll(keys));
  }

  /// Not a WARP with no account, or one that is in use around another server.
  bool _testable(String id) =>
      id != warpServer || !ref.read(warpSetupProvider.notifier).needed(id) && (ref.read(prefsProvider).get(K.warp).isEmpty || state.selectedId == id);

  Future<bool> _connected(Completer<void> stop) async {
    final conn = ref.read(connectionProvider.notifier);
    if (ref.read(connectionProvider).phase == Phase.on) return true;
    if (ref.read(connectionProvider).phase != Phase.connecting) conn.toggle();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    for (var i = 0; i < 150 && !stop.isCompleted; i++) {
      final phase = ref.read(connectionProvider).phase;
      if (phase == Phase.on) return true;
      if (phase == Phase.failed || phase == Phase.off && i > 5) return false;
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return false;
  }

  // ───── adding

  void _tellSkipped(List<pb.Skipped> skipped) {
    if (skipped.isNotEmpty) ref.read(skippedServersProvider.notifier).tell([for (final s in skipped) '${s.label}: ${s.reason}']);
  }

  /// Adds the servers in pasted text (share links, a sing-box or WireGuard configuration). Returns how many were added and
  /// why others were skipped.
  /// [wireGuardName] names a WireGuard configuration, which has no name of its own (its file's name). Without [test] the caller tests
  /// the servers itself ([testAfterSync]), several imports at once.
  Future<({int added, List<String> ids, List<String> skipped})> addFromText(String text, {String? subscriptionId, String? wireGuardName, bool test = true}) async {
    return addNodes(await ref.read(apiProvider).parseLinks(text), subscriptionId: subscriptionId, wireGuardName: wireGuardName, test: test);
  }

  /// What a file holds. [password] opens the certificates in it (`needsPassword` in the answer). A service from before it could read files
  /// is given the text.
  Future<pb.Nodes> readFile(String path, List<int> data, {String password = ''}) {
    final api = ref.read(apiProvider);
    if ((ref.read(syncProvider).status?.apiRev ?? 0) >= filesRev) return api.parseFile(data, password: password);
    if (isClientFile(path)) throw const StoreError('This file needs a newer service. Update it from Settings > Advanced.');
    return api.parseLinks(serverText(data));
  }

  /// Adds the servers the service found in a text or a file, with the sign-ins that came beside them; the rest as in [addFromText].
  Future<({int added, List<String> ids, List<String> skipped})> addNodes(pb.Nodes nodes, {String? subscriptionId, String? wireGuardName, bool test = true}) async {
    var added = 0;
    final ids = <String>[];
    for (final n in nodes.nodes) {
      final signIn = Secret(username: n.username, password: n.password);
      if (n.protocol == 'openvpn') {
        ids.add(await addOpenVpn(n.name, utf8.decode(n.options), signIn: n.password.isEmpty ? null : signIn, test: false));
        added++;
        continue;
      }
      final row = await _repo.addServer(
        name: nodes.nodes.length == 1 && n.protocol == 'wireguard' ? wireGuardName ?? n.name : n.name,
        protocol: n.protocol,
        options: utf8.decode(n.options),
        subscriptionId: subscriptionId,
        sourceHash: ref.read(secretsProvider).hashOptions(utf8.decode(n.options)),
        warning: n.warning,
      );
      if (signIn.hasSignIn) await ref.read(secretsProvider).saveServer(row.id, signIn);
      ids.add(row.id);
      added++;
    }
    if (added > 0) await _ensureSelected();
    if (test) unawaited(testAfterSync(ids));
    if (added > 0) _tellSkipped(nodes.skipped);
    return (added: added, ids: ids, skipped: [for (final s in nodes.skipped) '${s.label}: ${s.reason}']);
  }

  /// Adds an OpenVPN profile after the core has checked it, and returns its ID. [signIn] is saved with it, or without one, the profile's own;
  /// with neither, or an empty one, it is asked for when the server connects. [test] as in [addFromText].
  Future<String> addOpenVpn(String name, String profile, {Secret? signIn, bool test = true}) async {
    final check = await ref.read(apiProvider).checkProfile(profile);
    if (check.refused.isNotEmpty) throw StoreError(check.refused);
    final own = takeOvpnSignIn(profile);
    if (own != null) {
      profile = own.profile;
      signIn ??= Secret(username: own.username, password: own.password);
    }
    final s = await _repo.addServer(
      name: name,
      protocol: 'openvpn',
      options: profile,
      needsAuth: check.needsAuth,
      keyEncrypted: check.keyEncrypted,
      warning: check.scripts.isEmpty ? '' : 'Runs ${check.scripts.join(', ')}',
    );
    if (signIn != null && (signIn.hasSignIn || signIn.keyPassword.isNotEmpty)) await ref.read(secretsProvider).saveServer(s.id, signIn);
    if (ref.read(prefsProvider).get(D.selectedServer).isEmpty) await select(s.id);
    if (test) unawaited(testAfterSync([s.id]));
    return s.id;
  }

  /// Writes the country a test found for each server into its row (the exit's country wins over the guess made from the address).
  Future<void> _keepExits(Map<String, pb.ExitInfo> exits) async {
    try {
      if (exits.isEmpty) return;
      for (final s in await _repo.servers()) {
        final c = exits[s.id]?.country ?? '';
        if (c.isNotEmpty && c != s.country) await _repo.updateServer(s.id, ServersCompanion(country: Value(c)));
      }
    } catch (_) {
      // A courtesy; the next change of the exits writes it again.
    }
  }

  /// Tests servers just added or changed, once the service has them (it learns them from the next snapshot), only while the VPN is
  /// already on: a change never turns it on (Android would ask for VPN permission). A test that passes also finds the server's exit,
  /// which sets its flag; without one the flag comes from the address lookup (_locate).
  Future<void> testAfterSync(List<String> ids) async {
    if (ids.isEmpty || ref.read(connectionProvider).phase != Phase.on) return;
    final before = ref.read(syncProvider).pushes;
    for (var i = 0; i < 25 && ref.mounted && ref.read(syncProvider).pushes == before; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    if (ref.mounted) await test(ids: ids, connect: false); // test() checks again: the VPN may have gone off meanwhile
  }

  final _locateTried = <String>{};

  /// A first flag for a server that has none (just added, or never tested): the service looks the address up offline (DB-IP and the
  /// CDN list), a batch at a time. It knows the servers only from the snapshot it was last given, so this runs after each accepted
  /// snapshot, not when the row is added. Each server is asked once per run. A saved flag is never changed here: only a test's exit
  /// changes it (_keepExits).
  Future<void> _locate() async {
    try {
      final servers = (await _repo.servers()).where((s) => s.country.isEmpty && _locateTried.add(s.id)).toList();
      // A name that starts with a country's flag is trusted: that is the country, no lookup.
      final named = <String>{};
      for (final s in servers) {
        final code = flagEmojiCode(leadingFlag(s.name)?.flag ?? '');
        if (code == null) continue;
        named.add(s.id);
        await _repo.updateServer(s.id, ServersCompanion(country: Value(code)));
      }
      for (var i = 0; i < servers.length; i += 40) {
        final batch = servers.skip(i).where((s) => !named.contains(s.id)).take(40).toList();
        final r = await ref.read(apiProvider).serverCountries([for (final s in batch) s.id]);
        // Read after the lookup: a test that finished meanwhile wrote the exit's country, which an address guess must not replace.
        final exits = ref.read(syncProvider).status?.exits ?? const <String, pb.ExitInfo>{};
        for (final s in batch) {
          final c = r.countries[s.id];
          if (c != null && (exits[s.id]?.country ?? '').isEmpty) await _repo.updateServer(s.id, ServersCompanion(country: Value(c)));
        }
      }
    } catch (_) {
      // Flags are a courtesy: the service may be down or busy, and the next change asks again.
    }
  }

  // ───── subscriptions

  Future<Subscription?> addSubscription(String name, String url, {String userAgent = '', int max = 0, String include = '', String exclude = '', String udpRelay = '', String allowInsecure = '', String tcpFastOpen = ''}) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !const {'http', 'https'}.contains(uri.scheme) || uri.host.isEmpty) {
      _set(message: 'A subscription address must be an http or https address.');
      return null;
    }
    // The name: what was typed, else the provider's profile-title (set after the first fetch), else the text after # in the address, else
    // its host. The fragment only names the group until the provider's own title replaces it.
    var fragment = uri.fragment;
    try {
      fragment = Uri.decodeComponent(fragment);
    } catch (_) {}
    final typed = name.trim();
    final fallback = fragment.trim().isNotEmpty ? fragment.trim() : uri.host;
    // Nothing is created until the provider has answered with servers: a failed try leaves no empty group behind, and the caller keeps the
    // address to fix.
    final ({FetchResult res, pb.Nodes parsed}) first;
    try {
      final res = await ref.read(fetcherProvider).get(uri, userAgent: userAgent.isEmpty ? null : userAgent, allowHttp: true);
      if (res.status != 200) throw FetchError('${uri.host} answered HTTP ${res.status}.');
      final parsed = await ref.read(apiProvider).parseLinks(res.text);
      if (parsed.nodes.isEmpty) throw const StoreError('No servers in the answer.');
      first = (res: res, parsed: parsed);
    } on FetchError catch (e) {
      _set(message: failureText('Could not read the subscription.', e.message));
      return null;
    } on StoreError catch (e) {
      _set(message: e.message);
      return null;
    } catch (e) {
      _set(message: failureText('Could not read the subscription.', e is GrpcError ? e.message : '$e'));
      return null;
    }
    final row = await _repo.addSubscription(typed.isEmpty ? fallback : typed);
    await ref.read(secretsProvider).saveSubscriptionUrl(row.id, url.trim());
    await _repo.updateSubscription(row.id, SubscriptionsCompanion(userAgent: Value(userAgent), maxServers: Value(max), includeFilter: Value(include), excludeFilter: Value(exclude), udpRelay: Value(udpRelay), allowInsecure: Value(allowInsecure), tcpFastOpen: Value(tcpFastOpen)));
    await updateSubscription(row.id, nameFromHeaders: typed.isEmpty, first: first);
    // A group with no server is never left behind: whatever stopped the servers from being saved (it was kept on the group only) is
    // shown, and the caller keeps the address.
    if (!(await _repo.servers()).any((x) => x.subscriptionId == row.id)) {
      final saved = (await _repo.subscriptions()).where((x) => x.id == row.id).firstOrNull;
      final why = saved == null || saved.lastError.isEmpty ? null : saved.lastError;
      await removeSubscription(row.id);
      _set(message: failureText('No server could be added from this subscription.', why));
      return null;
    }
    _tellSkipped(first.parsed.skipped);
    return Subscription(id: row.id, name: row.name);
  }

  /// Null when it went through (or is already on its way), else why not. [first] is the answer a new subscription was checked with, so the
  /// first fill does not ask the provider twice.
  Future<String?> updateSubscription(String id, {bool nameFromHeaders = false, ({FetchResult res, pb.Nodes parsed})? first}) async {
    if (_updating.contains(id)) return null;
    _set(updating: {..._updating, id});
    try {
      await ref.read(prefsProvider.notifier).set(K.subLast, DateTime.now().millisecondsSinceEpoch);
      final url = ref.read(secretsProvider).subscriptionUrl(id);
      final sub = (await _repo.subscriptions()).firstWhere((s) => s.id == id);
      if (url == null) throw const StoreError('This subscription has no saved address.');
      final res = first?.res ?? await ref.read(fetcherProvider).get(Uri.parse(url), userAgent: sub.userAgent.isEmpty ? null : sub.userAgent, allowHttp: true);
      if (res.status != 200) throw StoreError('${Uri.parse(url).host} answered HTTP ${res.status}.');
      final parsed = first?.parsed ?? await ref.read(apiProvider).parseLinks(res.text);
      if (parsed.nodes.isEmpty) throw const StoreError('No servers in the answer.');
      // What the subscription forces on every server (UDP relay, insecure certificates, TCP Fast Open) is applied before the hash,
      // so an answer that did not change is no change.
      final nodes = pb.Nodes(skipped: parsed.skipped, nodes: [for (final n in parsed.nodes) _forced(sub, n)]);
      final all = await _repo.servers();
      final p = ref.read(prefsProvider);
      final plan = planSubscriptionSync(
        stored: [for (final s in all) if (s.subscriptionId == id) s],
        nodes: nodes.nodes,
        include: sub.includeFilter,
        exclude: sub.excludeFilter,
        max: sub.maxServers,
        needed: {
          if (p.get(D.selectedServer).isNotEmpty) p.get(D.selectedServer),
          for (final s in all) ?s.viaServerId,
        },
        hash: ref.read(secretsProvider).hashOptions,
        lacksCredentials: (have, n) => !ref.read(secretsProvider).hasCredentials(have.id, n.protocol, utf8.decode(n.options)),
      );
      final changed = <String>[...plan.update.keys];
      for (final n in plan.add) {
        final row = await _repo.addServer(name: n.name, protocol: n.protocol, options: utf8.decode(n.options), subscriptionId: id, sourceHash: ref.read(secretsProvider).hashOptions(utf8.decode(n.options)), warning: n.warning);
        changed.add(row.id);
      }
      // A changed server keeps its flag: only a test's exit changes a saved country (_keepExits).
      for (final e in plan.update.entries) {
        await _repo.updateServer(e.key, ServersCompanion(options: Value(utf8.decode(e.value.options)), sourceHash: Value(ref.read(secretsProvider).hashOptions(utf8.decode(e.value.options)))));
      }
      for (final r in plan.remove) {
        await _repo.removeServer(r);
      }
      await _ensureSelected();
      unawaited(testAfterSync(changed)); // new and changed servers; the rest keep their results
      final u = parseUserinfo(res.headers['subscription-userinfo']);
      final title = nameFromHeaders ? subscriptionTitle(res.headers) : null;
      if (title != null) await _repo.renameSubscription(id, title);
      await _repo.updateSubscription(
        id,
        SubscriptionsCompanion(
          updatedAt: Value(DateTime.now()),
          lastError: Value(plan.note ?? ''),
          usedBytes: Value(u.used),
          totalBytes: Value(u.total),
          expiresAt: Value(u.expires),
          webPageUrl: Value(providerLink(res.headers, 'profile-web-page-url')),
          supportUrl: Value(providerLink(res.headers, 'support-url')),
        ),
      );
      return null;
    } on FetchError catch (e) {
      await _repo.updateSubscription(id, SubscriptionsCompanion(lastError: Value(e.message)));
      _set(message: e.message);
      return e.message;
    } on StoreError catch (e) {
      await _repo.updateSubscription(id, SubscriptionsCompanion(lastError: Value(e.message)));
      _set(message: e.message);
      return e.message;
    } catch (e) {
      final why = e is GrpcError ? e.message ?? 'The service refused it.' : 'Could not update the subscription.';
      await _repo.updateSubscription(id, SubscriptionsCompanion(lastError: Value(why)));
      _set(message: why);
      return why;
    } finally {
      _set(updating: {..._updating}..remove(id));
    }
  }

  pb.Node _forced(db.Subscription sub, pb.Node n) {
    if (sub.udpRelay.isEmpty && sub.allowInsecure.isEmpty && sub.tcpFastOpen.isEmpty) return n;
    try {
      final o = Map<String, dynamic>.from(jsonDecode(utf8.decode(n.options)) as Map);
      final f = form.applyForced(o, udpRelay: sub.udpRelay, allowInsecure: sub.allowInsecure, tcpFastOpen: sub.tcpFastOpen);
      return f.toString() == o.toString() ? n : (pb.Node.fromBuffer(n.writeToBuffer())..options = utf8.encode(jsonEncode(f)));
    } catch (_) {
      return n;
    }
  }

  Future<String?> removeSubscription(String id) async {
    final block = _activeBlock([for (final x in state.servers) if (x.groupId == id) x.id]);
    if (block != null) {
      _set(message: block);
      return block;
    }
    try {
      await _repo.removeSubscription(id);
      return null;
    } on StoreError catch (e) {
      _set(message: e.message);
      return e.message;
    }
  }
}

final serversProvider = NotifierProvider<ServersNotifier, ServersState>(ServersNotifier.new);


extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

/// The servers an import that added others left out, each with why. The shell says it, wherever the import came from.
class SkippedServersNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];
  void tell(List<String> skipped) => state = skipped;
}

final skippedServersProvider = NotifierProvider<SkippedServersNotifier, List<String>>(SkippedServersNotifier.new);
