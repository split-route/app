import '../store/database.dart' show Subscription;

/// How far a subscription's data or time has run down: 0 fine, 1 running low, 2 nearly gone, 3 gone. The person is told once at each.
int dataStage(int? used, int? total) {
  if (used == null || total == null || total <= 0) return 0;
  final left = (total - used) / total;
  return left <= 0 ? 3 : (left < 0.05 ? 2 : (left < 0.15 ? 1 : 0));
}

int timeStage(DateTime? expires, DateTime now) {
  if (expires == null) return 0;
  final left = expires.difference(now);
  return left <= Duration.zero ? 3 : (left <= const Duration(days: 1) ? 2 : (left <= const Duration(days: 3) ? 1 : 0));
}

/// A subscription to tell the person about: [data] and [time] say which of the two (or both) reached a stage they were not told of.
typedef SubscriptionAlert = ({Subscription sub, bool data, bool time});

/// The alerts due now, and what has been told after them ([told]: subscription id to its data and time stage). A stage that falls (a
/// renewal, more data) is forgotten, so the next time it is told again.
({List<SubscriptionAlert> alerts, Map<String, List<int>> told}) subscriptionAlerts(List<Subscription> subs, Map<String, List<int>> told, DateTime now) {
  final alerts = <SubscriptionAlert>[];
  final next = <String, List<int>>{};
  for (final s in subs) {
    final stages = [dataStage(s.usedBytes, s.totalBytes), timeStage(s.expiresAt, now)];
    final was = told[s.id] ?? const [0, 0];
    final data = stages[0] > was[0], time = stages[1] > was[1];
    if (data || time) alerts.add((sub: s, data: data, time: time));
    if (stages.any((x) => x > 0)) next[s.id] = stages;
  }
  return (alerts: alerts, told: next);
}
