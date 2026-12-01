import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/stats.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/store/database.dart' as db;

db.TrafficBucket row(DateTime at, {int down = 1000, int up = 100, int peak = 50}) => db.TrafficBucket(
    bucket: at.millisecondsSinceEpoch ~/ 300000, directDown: down ~/ 4, directUp: up ~/ 4, proxyDown: down - down ~/ 4, proxyUp: up - up ~/ 4, peakDown: peak, peakUp: peak ~/ 2);

void main() {
  final now = DateTime(2026, 12, 1, 15, 20);

  test('today has 24 hourly columns ending with this hour; a week has 7 days', () {
    final today = aggregateStats(const [], StatsRange.today, now);
    expect(today, hasLength(24));
    expect(today.last.start, DateTime(2026, 12, 1, 15));
    expect(today.last.end, DateTime(2026, 12, 1, 16));
    expect(today.first.start, DateTime(2026, 11, 30, 16));
    final week = aggregateStats(const [], StatsRange.week, now);
    expect([week.length, week.last.end], [7, DateTime(2026, 12, 2)]);
    expect(aggregateStats(const [], StatsRange.threeMonths, now), hasLength(13));
  });

  test('buckets land in their column; the average is over the time recorded, the peak is the fastest second', () {
    final rows = [
      row(DateTime(2026, 12, 1, 15, 0), down: 3000, peak: 40),
      row(DateTime(2026, 12, 1, 15, 5), down: 3000, peak: 90),
      row(DateTime(2026, 12, 1, 14, 0), down: 600),
      row(DateTime(2026, 12, 1, 15, 10), down: 0, up: 0), // carried nothing: not recorded time
    ];
    final s = aggregateStats(rows, StatsRange.today, now);
    final h15 = s.last;
    expect(h15.down, 6000);
    expect(h15.avgDown, 6000 / (2 * 300), reason: 'two active slots, not three');
    expect(h15.peakDown, 90);
    expect(s[s.length - 2].down, 600);
    expect(s.first.down, 0);
  });

  test('what falls outside the range is left out', () {
    final s = aggregateStats([row(DateTime(2026, 11, 1, 10)), row(DateTime(2026, 12, 2, 10))], StatsRange.today, now);
    expect(s.fold<int>(0, (n, b) => n + b.down), 0);
  });
}
