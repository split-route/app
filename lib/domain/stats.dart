import 'dart:math' as math;

import '../models/models.dart';
import '../store/database.dart' as db;

/// How many columns a range has and what each spans: hours for today, days for a week and a month, weeks for three months.
(int, Duration) rangeShape(StatsRange r) => switch (r) {
      StatsRange.today => (24, const Duration(hours: 1)),
      StatsRange.week => (7, const Duration(days: 1)),
      StatsRange.month => (30, const Duration(days: 1)),
      StatsRange.threeMonths => (13, const Duration(days: 7)),
    };

/// The end of the last column: the end of this hour for today, the end of today otherwise.
DateTime rangeEnd(StatsRange r, DateTime now) =>
    r == StatsRange.today ? DateTime(now.year, now.month, now.day, now.hour + 1) : DateTime(now.year, now.month, now.day + 1);

DateTime rangeStart(StatsRange r, DateTime now, int count, Duration step) {
  final end = rangeEnd(r, now);
  // Calendar steps, not fixed ones: a day across a clock change is 23 or 25 hours.
  return r == StatsRange.today ? DateTime(end.year, end.month, end.day, end.hour - count) : DateTime(end.year, end.month, end.day - step.inDays * count);
}

const _slot = 300; // seconds in one bucket of the service's log

/// Puts the service's 5-minute buckets into a range's columns. A column's average speed is its bytes over the time recorded in
/// it (the buckets that carried something), so a quiet hour doesn't drag the average down; its peak is the fastest second.
List<StatBucket> aggregateStats(List<db.TrafficBucket> rows, StatsRange range, DateTime now) {
  final (count, step) = rangeShape(range);
  final first = rangeStart(range, now, count, step);
  final slots = <({DateTime start, DateTime end})>[];
  var t = first;
  for (var i = 0; i < count; i++) {
    final next = range == StatsRange.today ? DateTime(t.year, t.month, t.day, t.hour + 1) : DateTime(t.year, t.month, t.day + step.inDays);
    slots.add((start: t, end: next));
    t = next;
  }
  final pd = List.filled(count, 0), dd = List.filled(count, 0), pu = List.filled(count, 0), du = List.filled(count, 0);
  final peakD = List.filled(count, 0), peakU = List.filled(count, 0), active = List.filled(count, 0);
  for (final r in rows) {
    final at = DateTime.fromMillisecondsSinceEpoch(r.bucket * _slot * 1000);
    for (var i = 0; i < count; i++) {
      if (!at.isBefore(slots[i].start) && at.isBefore(slots[i].end)) {
        pd[i] += r.proxyDown;
        dd[i] += r.directDown;
        pu[i] += r.proxyUp;
        du[i] += r.directUp;
        peakD[i] = math.max(peakD[i], r.peakDown);
        peakU[i] = math.max(peakU[i], r.peakUp);
        if (r.proxyDown + r.directDown + r.proxyUp + r.directUp > 0) active[i]++;
        break;
      }
    }
  }
  return [
    for (var i = 0; i < count; i++)
      StatBucket(
        start: slots[i].start,
        end: slots[i].end,
        proxyDown: pd[i],
        directDown: dd[i],
        proxyUp: pu[i],
        directUp: du[i],
        avgDown: active[i] == 0 ? 0 : (pd[i] + dd[i]) / (active[i] * _slot),
        avgUp: active[i] == 0 ? 0 : (pu[i] + du[i]) / (active[i] * _slot),
        peakDown: peakD[i],
        peakUp: peakU[i],
      )
  ];
}
