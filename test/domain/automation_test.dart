import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/automation.dart';
import 'package:splitroute/store/database.dart';

Subscription sub(String id, {DateTime? updated, String error = ''}) => Subscription(id: id, name: id, lastError: error, updatedAt: updated, userAgent: '', maxServers: 0, includeFilter: '', excludeFilter: '', udpRelay: '', allowInsecure: '', tcpFastOpen: '', webPageUrl: '', supportUrl: '');

Rule rule(String id, {String source = 'release', String? url = 'x', DateTime? checked, DateTime? fetched, String error = '', int hours = 0, bool enabled = true}) => Rule(
    id: id, profileId: 'p1', name: id, enabled: enabled, source: source, action: 'direct', url: url, refreshHours: hours, checkedAt: checked, fetchedAt: fetched, lastError: error, entryCount: 0, position: 0);

void main() {
  final now = DateTime(2026, 12, 1, 12);

  test('a subscription is due when never updated or older than the interval', () {
    final s = [sub('new'), sub('fresh', updated: now.subtract(const Duration(hours: 2))), sub('old', updated: now.subtract(const Duration(hours: 25)))];
    expect(dueSubscriptions(s, now, intervalHours: 24), ['new', 'old']);
  });

  test('a failed update waits 15 minutes, or the interval when that is shorter, and not a day', () {
    final failed = sub('f', updated: now.subtract(const Duration(days: 3)), error: 'down');
    final tried = {'f': now.subtract(const Duration(minutes: 5))};
    expect(dueSubscriptions([failed], now, intervalHours: 24, lastAttempt: (id) => tried[id]), isEmpty);
    tried['f'] = now.subtract(const Duration(minutes: 16));
    expect(dueSubscriptions([failed], now, intervalHours: 24, lastAttempt: (id) => tried[id]), ['f']);
  });

  test('update on open makes each due once, then the interval rules', () {
    final s = [sub('a', updated: now.subtract(const Duration(hours: 1)))];
    expect(dueSubscriptions(s, now, intervalHours: 24, onOpen: true), ['a']);
    expect(dueSubscriptions(s, now, intervalHours: 24, onOpen: true, lastAttempt: (_) => now), isEmpty);
  });

  test('rules: never tried is due, own interval beats the default, only downloadable ones count', () {
    final r = [
      rule('never'),
      rule('fresh', checked: now.subtract(const Duration(hours: 1))),
      rule('own', checked: now.subtract(const Duration(hours: 5)), hours: 4),
      rule('custom', source: 'custom', url: null),
      rule('file', source: 'file', url: null),
      rule('failed', checked: now.subtract(const Duration(minutes: 20)), error: 'x'),
      rule('failedRecent', checked: now.subtract(const Duration(minutes: 3)), error: 'x'),
    ];
    expect(dueRules(r, now, defaultHours: 24), ['never', 'own', 'failed']);
  });

  test('a rule turned on downloads when it has no copy, or its copy is older than its interval while updates are on', () {
    bool stale(Rule r, {bool auto = true}) => staleOnEnable(r, now, defaultHours: 24, autoUpdate: auto);
    final old = now.subtract(const Duration(hours: 25));
    expect(stale(rule('never')), isTrue);
    expect(stale(rule('fresh', fetched: now.subtract(const Duration(hours: 2)))), isFalse);
    expect(stale(rule('old', fetched: old)), isTrue);
    expect(stale(rule('old', fetched: old), auto: false), isFalse, reason: 'updates off: only a missing copy is fetched');
    expect(stale(rule('own', fetched: old, hours: 48)), isFalse, reason: 'its own interval');
    expect(stale(rule('fixed', url: null)), isFalse, reason: 'nothing to download');
  });

  test('when the next is due agrees with what is due', () {
    DateTime ago(int h) => now.subtract(Duration(hours: h));
    expect(subscriptionsDue([], intervalHours: 6), isNull);
    expect(subscriptionsDue([sub('a', updated: ago(1)), sub('b', updated: ago(4))], intervalHours: 6), now.add(const Duration(hours: 2)));
    expect(subscriptionsDue([sub('a', updated: ago(1)), sub('new')], intervalHours: 6)!.isBefore(now), isTrue);
    expect(rulesDue([rule('fixed', url: null), rule('off', enabled: false)], defaultHours: 48), isNull);
    expect(rulesDue([rule('a', checked: ago(1)), rule('own', checked: ago(1), hours: 4)], defaultHours: 48), now.add(const Duration(hours: 3)));
    expect(rulesDue([rule('failed', checked: now, error: 'x')], defaultHours: 48), now.add(retryAfterFailure));
  });
}
