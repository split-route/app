import '../store/database.dart';

/// A failed update waits this long, or the interval when that is shorter, before the next try: a network that is down must not be
/// hammered, and one that just came back must not wait a day.
const retryAfterFailure = Duration(minutes: 15);

Duration _wait(Duration interval, bool failed) => failed && retryAfterFailure < interval ? retryAfterFailure : interval;

/// The subscriptions whose update is due: never updated, or last good update older than the interval (a failed one is tried again
/// after [retryAfterFailure]). [onOpen] makes every one due once at launch.
List<String> dueSubscriptions(List<Subscription> subs, DateTime now, {required int intervalHours, bool onOpen = false, DateTime? Function(String id)? lastAttempt}) {
  final interval = Duration(hours: intervalHours);
  return [
    for (final s in subs)
      if (_subDue(s, now, interval, onOpen, lastAttempt?.call(s.id))) s.id
  ];
}

bool _subDue(Subscription s, DateTime now, Duration interval, bool onOpen, DateTime? attempt) {
  final failed = s.lastError.isNotEmpty;
  if (attempt != null && now.difference(attempt) < _wait(interval, failed)) return false; // tried this session
  if (onOpen && attempt == null) return true;
  final last = s.updatedAt;
  return last == null || now.difference(last) >= interval;
}

/// The rules whose download is due: every one turned on that downloads something (a release or imported list, a built-in rule's
/// lists, a custom rule's rule-sets). Each is checked at its own interval (0: the default); one that was never
/// tried is due at once; a failed one waits [retryAfterFailure].
/// [onOpen] makes every downloadable one due once at launch.
List<String> dueRules(List<Rule> rules, DateTime now, {required int defaultHours, bool onOpen = false}) {
  return [
    for (final r in rules)
      if (r.url != null && r.enabled && (onOpen || _ruleDue(r, now, Duration(hours: r.refreshHours == 0 ? defaultHours : r.refreshHours)))) r.id
  ];
}

/// A rule just turned on is downloaded at once when it has no copy yet, or (with automatic updates on) its copy is older than its
/// interval: it was skipped while it was off.
bool staleOnEnable(Rule r, DateTime now, {required int defaultHours, required bool autoUpdate}) {
  if (r.url == null) return false;
  final got = r.fetchedAt;
  if (got == null) return true;
  return autoUpdate && now.difference(got) >= Duration(hours: r.refreshHours == 0 ? defaultHours : r.refreshHours);
}

bool _ruleDue(Rule r, DateTime now, Duration interval) {
  final checked = r.checkedAt;
  if (checked == null) return true;
  return now.difference(checked) >= _wait(interval, r.lastError.isNotEmpty);
}
