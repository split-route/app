import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../domain/subscription_alert.dart';
import '../l10n/app_localizations.dart';
import 'background.dart';
import 'native_events.dart' show l10nFor;
import 'prefs.dart';
import 'services.dart';

/// Tells the person when a subscription's data or time is running out, once at each stage ([subscriptionAlerts]): the shell shows the
/// state in a dialog when the app is on screen, else it is a notification. The automation looks after each tick.
class SubscriptionAlertNotifier extends Notifier<List<SubscriptionAlert>> {
  @override
  List<SubscriptionAlert> build() => const [];

  void clear() => state = const [];

  Future<void> check() async {
    final p = ref.read(prefsProvider);
    final saved = p.get(D.subAlerts);
    var told = const <String, List<int>>{};
    try {
      told = {for (final e in (jsonDecode(saved) as Map<String, dynamic>).entries) e.key: (e.value as List).cast<int>()};
    } catch (_) {} // nothing told yet
    final r = subscriptionAlerts(await ref.read(repoProvider).subscriptions(), told, DateTime.now());
    final now = jsonEncode(r.told);
    if (now != saved) await ref.read(prefsProvider.notifier).set(D.subAlerts, now);
    if (r.alerts.isEmpty) return;
    final seen = WidgetsBinding.instance.lifecycleState;
    if (!ref.read(backgroundProvider) && (seen == null || seen == AppLifecycleState.resumed)) {
      state = [...state, ...r.alerts];
      return;
    }
    final l = l10nFor(p.get(K.locale));
    await ref.read(nativeProvider).notify(l.subAlertTitle, subscriptionAlertText(l, r.alerts));
  }
}

final subscriptionAlertProvider = NotifierProvider<SubscriptionAlertNotifier, List<SubscriptionAlert>>(SubscriptionAlertNotifier.new);

/// One line a subscription: its name, then what is left of what the alert is about.
String subscriptionAlertText(AppL10n l, List<SubscriptionAlert> alerts) => [
      for (final a in alerts)
        '${a.sub.name}: ${[
          if (a.data) l.subAlertData(bytesText((a.sub.totalBytes! - a.sub.usedBytes!).clamp(0, a.sub.totalBytes!))),
          if (a.time) _time(l, a.sub.expiresAt!.difference(DateTime.now())),
        ].join(l.listComma)}',
    ].join('\n');

String _time(AppL10n l, Duration left) => left <= Duration.zero
    ? l.expiredLabel
    : left.inHours >= 24
        ? l.daysLeft(left.inDays)
        : (left.inHours >= 1 ? l.hoursLeft(left.inHours) : l.minutesLeft(left.inMinutes < 1 ? 1 : left.inMinutes));
