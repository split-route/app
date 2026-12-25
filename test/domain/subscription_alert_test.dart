import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/automation.dart';
import 'package:splitroute/domain/subscription_alert.dart';
import 'package:splitroute/store/database.dart';

final now = DateTime(2026, 12, 1, 12);

Subscription sub(String id, {int? used, int? total, Duration? left, DateTime? updated, String error = ''}) => Subscription(
    id: id, name: id, lastError: error, updatedAt: updated, usedBytes: used, totalBytes: total, expiresAt: left == null ? null : now.add(left),
    userAgent: '', maxServers: 0, includeFilter: '', excludeFilter: '', udpRelay: '', allowInsecure: '', tcpFastOpen: '', webPageUrl: '', supportUrl: '');

void main() {
  test('each stage of data and time is told once, and again after a renewal', () {
    var told = <String, List<int>>{};
    List<(String, bool, bool)> look(Subscription s) {
      final r = subscriptionAlerts([s], told, now);
      told = r.told;
      return [for (final a in r.alerts) (a.sub.id, a.data, a.time)];
    }

    expect(look(sub('a', used: 50, total: 100, left: const Duration(days: 20))), isEmpty);
    expect(look(sub('a', used: 90, total: 100, left: const Duration(days: 20))), [('a', true, false)]);
    expect(look(sub('a', used: 91, total: 100, left: const Duration(days: 20))), isEmpty);
    expect(look(sub('a', used: 91, total: 100, left: const Duration(days: 3))), [('a', false, true)]);
    expect(look(sub('a', used: 96, total: 100, left: const Duration(hours: 20))), [('a', true, true)]);
    expect(look(sub('a', used: 100, total: 100, left: const Duration(hours: -1))), [('a', true, true)]);
    expect(look(sub('a', used: 130, total: 100, left: const Duration(days: -9))), isEmpty);
    // Renewed.
    expect(look(sub('a', used: 0, total: 100, left: const Duration(days: 30))), isEmpty);
    expect(told, isEmpty);
    expect(look(sub('a', used: 90, total: 100, left: const Duration(days: 20))), [('a', true, false)]);
  });

  test('a subscription with no limit and no end is never told about', () {
    expect(subscriptionAlerts([sub('a', used: 5), sub('b', used: 5, total: 0), sub('c')], const {}, now).alerts, isEmpty);
  });

  test('the next update with the app closed is the first one due; a failed one is tried again in an hour', () {
    final fresh = sub('a', updated: now.subtract(const Duration(hours: 1))), old = sub('b', updated: now.subtract(const Duration(hours: 20)));
    expect(nextSubscriptionUpdate([fresh, old], now, intervalHours: 24), now.add(const Duration(hours: 4)));
    expect(nextSubscriptionUpdate([fresh, sub('c', updated: now, error: 'x')], now, intervalHours: 24), now.add(const Duration(hours: 1)));
  });
}
