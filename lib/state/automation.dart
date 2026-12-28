import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/automation.dart';
import '../domain/builtin_rules.dart';
import '../link/daemon_link.dart';
import 'app_state.dart';
import 'auto_connect.dart';
import 'background.dart';
import 'prefs.dart';
import 'services.dart';
import 'subscription_alert.dart';
import 'threats.dart';

/// What the app does by itself while it runs, driven by a one-minute tick: subscription and list updates when they are due, and
/// "always on". With the app closed the system looks every hour whether a subscription is due, and starts the app out of sight for it
/// ([update]). The connection never depends on it.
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

  Future<void>? _running;

  /// One at a time: a second call waits for the one that runs.
  Future<void> tick() => _running ??= _tick().whenComplete(() => _running = null);

  /// What the system started the app for (or woke it for), an update or a threat to tell of: once the service answers, then the app may go
  /// again.
  Future<void> update() async {
    for (var i = 0; i < 120 && ref.read(syncProvider).link != LinkState.up; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    try {
      if (ref.read(syncProvider).link == LinkState.up) {
        await tick();
        await ref.read(threatWatchProvider.notifier).idle;
      }
    } finally {
      await ref.read(nativeProvider).endBackground();
    }
  }

  /// Tells the system whether to look while the app is closed, and leaves it the time of the next update.
  Future<void> _planClosed(Prefs p) async {
    final subs = await ref.read(repoProvider).subscriptions();
    final on = p.get(K.subAutoUpdate) && subs.isNotEmpty;
    if (on) {
      final due = nextSubscriptionUpdate(subs, DateTime.now(), intervalHours: p.get(K.subInterval)).millisecondsSinceEpoch;
      // Written only when it moved: this runs every minute.
      if ((due - p.get(D.subDue)).abs() > 5 * 60000) await ref.read(prefsProvider.notifier).set(D.subDue, due);
    }
    if (on == _planned) return;
    await ref.read(nativeProvider).setBackgroundUpdates(on);
    _planned = on;
  }

  bool? _planned;

  Future<void> _tick() async {
    final closed = ref.read(backgroundProvider);
    final p = ref.read(prefsProvider);
    final repo = ref.read(repoProvider);
    final now = DateTime.now();
    final up = ref.read(syncProvider).link == LinkState.up;

    // Always on: connect when the app opens, if the switch is off. Never adds a retry: a failed server stays failed.
    if (up && !closed && !_connectedOnOpen) {
      _connectedOnOpen = true;
      if (p.get(K.alwaysOn) && !p.get(D.vpnOn) && p.get(D.pausedUntil) == 0 && p.get(D.selectedServer).isNotEmpty && !await ref.read(autoConnectProvider.notifier).keepsOff()) await ref.read(prefsProvider.notifier).set(D.vpnOn, true);
    }

    if (p.get(K.subAutoUpdate)) {
      final due = dueSubscriptions(
        await repo.subscriptions(),
        now,
        intervalHours: p.get(K.subInterval),
        onOpen: p.get(K.subOnOpen) && !_opened && !closed,
        lastAttempt: (id) => _attempt[id],
      );
      for (final id in due) {
        _attempt[id] = now;
        await ref.read(serversProvider.notifier).updateSubscription(id);
      }
    }
    if (!closed) _opened = true;
    await ref.read(subscriptionAlertProvider.notifier).check();
    await _planClosed(p);

    if (!closed) {
      final auto = p.get(K.ruleAutoUpdate), rules = await repo.rules(p.get(D.profile));
      // Threat protection came turned on, so its lists are fetched the first time whatever that setting says: without them it blocks nothing.
      final due = dueRules(auto ? rules : [for (final r in rules) if (r.builtin == BuiltinRule.threats.name && r.fetchedAt == null) r], now, defaultHours: p.get(K.ruleInterval), onOpen: auto && p.get(K.ruleOnOpen) && !_rulesOpened);
      final n = ref.read(rulesProvider.notifier);
      final threats = rules.where((r) => r.builtin == BuiltinRule.threats.name).firstOrNull;
      // Its first failure is followed by quicker tries; so is every start of the app while it has no lists yet.
      final quick = threats != null && threats.enabled && (due.contains(threats.id) && threats.lastError.isEmpty || threats.fetchedAt == null && !_rulesOpened);
      for (final id in {if (quick) threats.id, ...due}) {
        if (!await n.download(id) && quick && id == threats.id && ref.mounted) unawaited(n.retryLater(id));
      }
      _rulesOpened = true;
    }
  }
}

/// When the subscriptions and the routing rules were last tried and are next due, for Settings: from their own rows, so an update by hand
/// counts too. No last: never tried; no next: there is nothing to update.
typedef UpdateTimes = ({DateTime? last, DateTime? next});

final updateTimesProvider = FutureProvider.autoDispose<({UpdateTimes subs, UpdateTimes rules})>((ref) async {
  ref.watch(serversProvider.select((s) => s.subscriptions));
  ref.watch(rulesProvider.select((s) => s.rules));
  final p = ref.watch(prefsProvider);
  final repo = ref.watch(repoProvider);
  final subs = await repo.subscriptions(), rules = await repo.rules(p.get(D.profile));
  DateTime? latest(Iterable<DateTime?> times) => times.nonNulls.fold(null, (a, b) => a == null || b.isAfter(a) ? b : a);
  final tried = p.get(K.subLast);
  return (
    subs: (
      last: latest([if (tried > 0) DateTime.fromMillisecondsSinceEpoch(tried), for (final s in subs) s.updatedAt]),
      next: subscriptionsDue(subs, intervalHours: p.get(K.subInterval)),
    ),
    rules: (last: latest([for (final r in rules) if (r.url != null) r.checkedAt]), next: rulesDue(rules, defaultHours: p.get(K.ruleInterval))),
  );
});

final automationProvider = NotifierProvider<AutomationNotifier, void>(AutomationNotifier.new);
