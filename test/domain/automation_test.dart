import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/automation.dart';
import 'package:splitroute/store/database.dart';

Subscription sub(String id, {DateTime? updated, String error = ''}) => Subscription(id: id, name: id, lastError: error, updatedAt: updated, userAgent: '', maxServers: 0, includeFilter: '', excludeFilter: '', udpRelay: '', allowInsecure: '', tcpFastOpen: '', webPageUrl: '', supportUrl: '');

Rule rule(String id, {String source = 'release', String? url = 'x', DateTime? checked, String error = '', int hours = 0}) => Rule(
    id: id, profileId: 'p1', name: id, description: '', source: source, action: 'direct', url: url, refreshHours: hours, etag: '', sha256: '', checkedAt: checked, lastError: error, entries: 0, position: 0);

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
}
