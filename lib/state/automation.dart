import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/automation.dart';
import '../link/daemon_link.dart';
import 'app_state.dart';
import 'prefs.dart';
import 'services.dart';

/// What the app does by itself while it runs, driven by a one-minute tick: subscription and list updates when they are due, and
/// "always on". Nothing runs after the app quits. The connection never depends on it.
class AutomationNotifier extends Notifier<void> {
  Timer? _timer;
  final _attempt = <String, DateTime>{};
  var _opened = false;
  var _rulesOpened = false;
  var _connectedOnOpen = false;

  @override
  void build() {
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => unawaited(tick()));
    // The first look waits for the service to answer once (always on needs to know it is there).
    ref.listen(syncProvider.select((s) => s.link), (_, link) {
      if (link == LinkState.up) unawaited(tick());
    });
  }

  Future<void> tick() async {
    final p = ref.read(prefsProvider);
    final repo = ref.read(repoProvider);
    final now = DateTime.now();
    final up = ref.read(syncProvider).link == LinkState.up;

    // Always on: connect when the app opens, if the switch is off. Never adds a retry: a failed server stays failed.
    if (up && !_connectedOnOpen) {
      _connectedOnOpen = true;
      if (p.get(K.alwaysOn) && !p.get(D.vpnOn) && p.get(D.selectedServer).isNotEmpty) await ref.read(prefsProvider.notifier).set(D.vpnOn, true);
    }

    if (p.get(K.subAutoUpdate)) {
      final due = dueSubscriptions(
        await repo.subscriptions(),
        now,
        intervalHours: p.get(K.subInterval),
        onOpen: p.get(K.subOnOpen) && !_opened,
        lastAttempt: (id) => _attempt[id],
      );
      if (due.isNotEmpty) await ref.read(prefsProvider.notifier).set(K.subLast, now.millisecondsSinceEpoch);
      for (final id in due) {
        _attempt[id] = now;
        await ref.read(serversProvider.notifier).updateSubscription(id, auto: true);
      }
    }
    _opened = true;

    if (p.get(K.ruleAutoUpdate)) {
      final rules = await repo.rules(p.get(D.profile));
      final due = dueRules(rules, now, defaultHours: p.get(K.ruleInterval), onOpen: p.get(K.ruleOnOpen) && !_rulesOpened);
      if (due.isNotEmpty) await ref.read(prefsProvider.notifier).set(K.ruleLast, now.millisecondsSinceEpoch);
      for (final id in due) {
        await ref.read(rulesProvider.notifier).download(id);
      }
      _rulesOpened = true;
    }
  }
}

final automationProvider = NotifierProvider<AutomationNotifier, void>(AutomationNotifier.new);
