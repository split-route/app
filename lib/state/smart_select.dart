import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/smart_lists.dart';
import '../domain/smart_select.dart';
import '../models/models.dart';
import '../store/database.dart' as db;
import 'app_state.dart';
import 'native_events.dart' show networkChangeProvider;
import 'prefs.dart';
import 'services.dart';

enum SmartReason { enabled, scheduled, failed, manual, network }

class SmartState {
  const SmartState({this.checking = false, this.note});
  final bool checking;

  /// What the last check did, for the Servers page ("Switched from A to B at 12:03: B is faster").
  final String? note;
}

/// Keeps the default route on the best server (see `domain/smart_select.dart` for the rules). It checks when turned on, on a
/// schedule, after a manual full test, and when the active server stops answering: one request through it every 30 s, three
/// misses in a row.
class SmartSelectNotifier extends Notifier<SmartState> {
  Timer? _timer;
  var _lastPass = DateTime.fromMillisecondsSinceEpoch(0);
  var _lastProbe = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime? _pauseUntil;
  var _failures = 0;
  var _checking = false;
  final _switches = <DateTime>[];
  final _leftAt = <String, DateTime>{};

  /// Overridable in tests.
  DateTime Function() now = DateTime.now;

  @override
  SmartState build() {
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => unawaited(poll()));
    // Turned on, or the connection came up: check at once.
    ref.listen(prefsProvider.select((p) => p.get(K.smartSelect)), (was, on) {
      _failures = 0;
      if (on) {
        _lastPass = DateTime.fromMillisecondsSinceEpoch(0);
        unawaited(poll());
      }
    });
    ref.listen(prefsProvider.select((p) => p.get(K.smartSelect)), (was, on) {
      if (on == true && was != true) unawaited(ref.read(nativeProvider).requestNotifications());
    });
    ref.listen(connectionProvider.select((c) => c.phase), (was, phase) {
      if (phase != Phase.on) _lastPass = DateTime.fromMillisecondsSinceEpoch(0);
    });
    return const SmartState();
  }

  void _set({bool? checking, String? note}) {
    if (checking != null) _checking = checking;
    state = SmartState(checking: _checking, note: note ?? state.note);
  }

  Future<db.Server?> _active() async {
    final id = ref.read(prefsProvider).get(D.selectedServer);
    return (await ref.read(repoProvider).servers()).where((s) => s.id == id).firstOrNull;
  }

  /// One tick: decides whether a check is due.
  Future<void> poll() async {
    final p = ref.read(prefsProvider);
    if (!p.get(K.smartSelect) || ref.read(connectionProvider).phase != Phase.on || _checking) {
      _failures = 0;
      return;
    }
    final active = await _active();
    if (active == null || hasSession(active)) return;
    final t = now();
    if (_pauseUntil != null && t.isBefore(_pauseUntil!)) return;
    // The network changed: once it has settled for a few seconds, look again.
    final changed = ref.read(networkChangeProvider);
    if (changed != null && t.difference(changed) >= const Duration(seconds: 3)) {
      ref.read(networkChangeProvider.notifier).clear();
      if (p.get(K.smartOnNetwork)) return pass(SmartReason.network);
    }
    final every = Duration(minutes: p.get(K.smartInterval));
    if (every > Duration.zero && t.difference(_lastPass) >= every) return pass(SmartReason.scheduled);
    final healthSeconds = p.get(K.smartHealth);
    if (healthSeconds == 0) return; // the active server is not watched
    if (t.difference(_lastProbe) < (_failures > 0 ? const Duration(seconds: 5) : Duration(seconds: healthSeconds))) return;
    _lastProbe = t;
    _set(checking: true);
    try {
      final ms = await _measure(active.id);
      if (ms != null) {
        _failures = 0;
        return;
      }
      if (++_failures < probesToSwitch) return;
      _failures = 0;
    } finally {
      _set(checking: false);
    }
    await pass(SmartReason.failed, alreadyChecking: true);
  }

  /// One request through a server, with the test's address and timeout: its time, or null.
  Future<int?> _measure(String id) async {
    final p = ref.read(prefsProvider);
    try {
      final r = await ref.read(apiProvider).test([id], url: p.get(K.testUrl), timeoutMs: p.get(K.testTimeout) * 1000);
      final x = r.results[id];
      return x != null && x.error.isEmpty && x.ms > 0 ? x.ms : null;
    } catch (_) {
      return null;
    }
  }

  /// Measures the servers worth comparing and moves to the best one; says what it did either way.
  Future<void> pass(SmartReason reason, {bool alreadyChecking = false}) async {
    final active = await _active();
    if (active == null) return;
    if (hasSession(active)) {
      _set(note: 'Auto Select works with proxy servers. The active OpenVPN server stays.');
      return;
    }
    if (!alreadyChecking) _set(checking: true);
    try {
      final t = now();
      _lastPass = t;
      if (reason == SmartReason.failed) _leftAt[active.id] = t;
      final all = await ref.read(repoProvider).servers();
      final scopePref = validScope(ref.read(prefsProvider).get(K.smartScope), decodeSmartLists(ref.read(prefsProvider).get(K.smartLists)));
      final listId = listIdOf(scopePref);
      final list = listId == null ? null : decodeSmartLists(ref.read(prefsProvider).get(K.smartLists)).where((x) => x.id == listId).firstOrNull;
      final scope = list != null ? SmartScope.custom : (scopePref == 'group' ? SmartScope.group : SmartScope.all);
      final pool = smartPool(all, active: active, scope: scope, custom: list?.servers ?? const {}, leftAt: _leftAt, now: t);
      final results = <String, int>{};
      final shown = <String, int?>{};
      var next = 0;
      Future<void> worker() async {
        while (next < pool.length) {
          final s = pool[next++];
          if (ref.read(connectionProvider).phase != Phase.on) return; // turned off in the middle: nothing is recorded or changed
          final ms = await _measure(s.id);
          shown[s.id] = ms;
          if (ms != null) results[s.id] = ms;
        }
      }

      await Future.wait([for (var i = 0; i < 8; i++) worker()]);
      if (ref.read(connectionProvider).phase != Phase.on) return;
      // The rows show these numbers as a manual test's, and sorting by ping applies once the check is done.
      ref.read(serversProvider.notifier).recordPings(shown);
      await _apply(active, all, results, reason);
    } finally {
      _set(checking: false);
    }
  }

  Future<void> _apply(db.Server active, List<db.Server> all, Map<String, int> results, SmartReason reason) async {
    final p = ref.read(prefsProvider);
    final t = now();
    final at = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final pick = smartPick(active: active.id, results: results, tolerance: p.get(K.smartTolerance));
    final target = pick == null ? null : all.where((s) => s.id == pick).firstOrNull;
    if (target == null) {
      _set(note: results.isEmpty ? 'Checked at $at: no server answered. Nothing was changed.' : 'Checked at $at: ${active.name} stays the best server.');
      if (!results.containsKey(active.id)) _pauseUntil = t.add(const Duration(seconds: 60));
      return;
    }
    final automatic = reason != SmartReason.enabled && reason != SmartReason.manual;
    _switches.removeWhere((x) => t.difference(x) >= switchWindow);
    if (automatic && _switches.length >= maxSwitches) {
      _set(note: 'Checked at $at: ${target.name} is better, but servers were switched $maxSwitches times in the last half hour, so nothing was changed.');
      _pauseUntil = t.add(const Duration(minutes: 10));
      return;
    }
    if (ref.read(prefsProvider).get(D.selectedServer) != active.id) return; // the person chose another one meanwhile
    ref.read(serversProvider.notifier).select(target.id);
    _switches.add(t);
    _pauseUntil = t.add(const Duration(seconds: 120)); // let the new server settle before it is judged
    final why = results.containsKey(active.id) ? '${target.name} is faster' : '${active.name} stopped answering';
    _set(note: 'Switched from ${active.name} to ${target.name} at $at: $why.');
    if (automatic) unawaited(ref.read(nativeProvider).notify('Server switched', '$why, so Splitroute is now using ${target.name}.'));
  }

  /// After a manual full test: the same choice from the numbers it measured, with no new requests.
  Future<void> applyAfterTest() async {
    final p = ref.read(prefsProvider);
    if (!p.get(K.smartSelect) || !p.get(K.smartAfterTest) || ref.read(connectionProvider).phase != Phase.on || p.get(K.testMethod) != 'connect') return;
    final active = await _active();
    if (active == null || hasSession(active)) return;
    final all = await ref.read(repoProvider).servers();
    final pings = ref.read(serversProvider).pings;
    final results = <String, int>{for (final e in pings.entries) if (e.value != null) e.key: e.value!};
    _lastPass = now();
    await _apply(active, all, results, SmartReason.manual);
  }
}

final smartSelectProvider = NotifierProvider<SmartSelectNotifier, SmartState>(SmartSelectNotifier.new);
