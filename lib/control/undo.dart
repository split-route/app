import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_state.dart';
import '../state/prefs.dart';
import '../state/services.dart';
import '../store/database.dart' as db;

/// What decides where the traffic goes, at one moment.
class Checkpoint {
  Checkpoint._(this.prefs, this.profile, this.rules);
  final Map<PrefKey<dynamic>, Object?> prefs;
  final db.Profile? profile;
  final Map<String, db.Rule> rules;

  static const _keys = [...snapshotPrefs, D.pausedUntil];

  static Future<Checkpoint> take(Ref ref) async {
    final p = ref.read(prefsProvider), repo = ref.read(repoProvider);
    final id = p.get(D.profile);
    return Checkpoint._(
      {for (final k in _keys) k: p.get(k)},
      (await repo.profiles()).where((x) => x.id == id).firstOrNull,
      {for (final r in await repo.rules(id)) r.id: r},
    );
  }
}

/// The part of a rule a person decides; its download results change by themselves.
List<Object?> _choice(db.Rule r) => [r.name, r.action, r.serverId, r.enabled, r.spec, r.url, r.position];
bool _same(db.Rule a, db.Rule b) => _choice(a).join('\u0000') == _choice(b).join('\u0000');

/// One change: puts the old value back, unless it was changed again since (the person's own change stays).
typedef _Step = ({Object key, Future<void> Function(Ref ref) back});

/// The changes that are undone at [at] unless they are kept.
class UndoState {
  const UndoState({this.at, this.undone});
  final DateTime? at;

  /// When changes were last undone by themselves: the program that made them may have been cut off, and asks later.
  final DateTime? undone;
}

/// Undoes what another program changed about the connection unless it says, in time, that it still gets through. A program whose own
/// traffic goes through the VPN could otherwise cut itself off with nobody at the screen.
/// ponytail: held in memory, so quitting the app keeps the changes.
class UndoNotifier extends Notifier<UndoState> {
  final _steps = <_Step>[];
  Timer? _timer;

  @override
  UndoState build() {
    ref.onDispose(() => _timer?.cancel());
    return const UndoState();
  }

  /// Notes what changed since [before]; whether anything did. A change on top of one that waits keeps the first old value.
  Future<bool> note(Checkpoint before) async {
    final now = await Checkpoint.take(ref);
    final steps = <_Step>[];
    for (final MapEntry(key: k, value: old) in before.prefs.entries) {
      final set = now.prefs[k];
      if (set == old) continue;
      steps.add((key: k.name, back: (ref) async {
        if (ref.read(prefsProvider).get(k) != set) return;
        if (k == D.vpnOn && old == true) ref.read(syncProvider.notifier).sync.retry(const ['*']);
        await ref.read(prefsProvider.notifier).set<Object>(PrefKey<Object>(k.name, k.def as Object), old!);
      }));
    }
    final was = before.profile, isNow = was == null ? null : (await ref.read(repoProvider).profiles()).where((x) => x.id == was.id).firstOrNull;
    if (was != null && isNow != null && (was.finalAction, was.finalServerId) != (isNow.finalAction, isNow.finalServerId)) {
      steps.add((key: 'final:${was.id}', back: (ref) async {
        final repo = ref.read(repoProvider);
        final cur = (await repo.profiles()).where((x) => x.id == was.id).firstOrNull;
        if (cur == null || (cur.finalAction, cur.finalServerId) != (isNow.finalAction, isNow.finalServerId)) return;
        final server = (await repo.servers()).any((s) => s.id == was.finalServerId) ? was.finalServerId : null;
        await repo.setFinalRoute(was.id, was.finalAction, server);
      }));
    }
    if (was != null) {
      for (final r in await ref.read(repoProvider).rules(was.id)) {
        final old = before.rules[r.id];
        if (old != null && _same(old, r)) continue;
        steps.add((key: 'rule:${r.id}', back: (ref) => _ruleBack(ref, old, r)));
      }
    }
    for (final s in steps) {
      final i = _steps.indexWhere((x) => x.key == s.key);
      if (i < 0) {
        _steps.add(s);
      } else {
        // Undone newest first: this change, then the one before it.
        final first = _steps[i].back;
        _steps[i] = (key: s.key, back: (ref) async {
          await s.back(ref);
          await first(ref);
        });
      }
    }
    return steps.isNotEmpty;
  }

  static Future<void> _ruleBack(Ref ref, db.Rule? old, db.Rule set) async {
    final repo = ref.read(repoProvider), rules = ref.read(rulesProvider.notifier);
    final cur = (await repo.rules(set.profileId)).where((x) => x.id == set.id).firstOrNull;
    if (cur == null || !_same(cur, set)) return;
    if (old == null) return rules.remove(set.id);
    final server = (await repo.servers()).any((s) => s.id == old.serverId) ? old.serverId : null;
    await repo.updateRule(
      old.id,
      db.RulesCompanion(name: Value(old.name), action: Value(old.action), serverId: Value(server), enabled: Value(old.enabled), spec: Value(old.spec), url: Value(old.url), position: Value(old.position), entryCount: Value(old.entryCount)),
    );
    if (old.url != set.url && old.url != null) unawaited(rules.retryDownload(old.id));
  }

  /// Starts, or starts again, the time the changes have.
  void arm(Duration d) {
    if (_steps.isEmpty) return;
    _timer?.cancel();
    _timer = Timer(d, () => unawaited(undo(byItself: true)));
    state = UndoState(at: DateTime.now().add(d), undone: state.undone);
  }

  /// The changes stay. False when none waited.
  bool keep() {
    final had = _steps.isNotEmpty;
    _timer?.cancel();
    _steps.clear();
    state = UndoState(undone: state.undone);
    return had;
  }

  /// Puts everything that waits back.
  Future<bool> undo({bool byItself = false}) async {
    _timer?.cancel();
    final steps = _steps.reversed.toList();
    _steps.clear();
    state = UndoState(undone: byItself ? DateTime.now() : state.undone);
    for (final s in steps) {
      await s.back(ref);
    }
    if (steps.isNotEmpty) await ref.read(syncProvider.notifier).sync.flush();
    return steps.isNotEmpty;
  }
}

final undoProvider = NotifierProvider<UndoNotifier, UndoState>(UndoNotifier.new);
