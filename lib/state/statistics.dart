import 'dart:async';
import 'dart:math' as math;


import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/stats.dart';
import '../link/daemon_link.dart';
import '../models/models.dart';
import '../store/database.dart' as db;
import '../store/database.dart' show TrafficBucketsCompanion;
import 'prefs.dart';
import 'services.dart';

// ───────────────────────── Statistics

/// Keeps the traffic table up to date: asks the service for the 5-minute buckets after its newest one every minute while the
/// service is reachable, and merges them (each field takes the larger value). Recording is always on; nothing about where the
/// traffic went is kept.
class TrafficLogNotifier extends Notifier<int> {
  Timer? _timer;

  @override
  int build() {
    ref.onDispose(() => _timer?.cancel());
    final up = ref.watch(syncProvider.select((s) => s.link == LinkState.up));
    // A stream that (re)opens means the app may have missed buckets while it was away or the link was down: ask now, not at the next minute.
    ref.listen(watchLiveProvider, (_, live) {
      if (live) unawaited(pull());
    });
    _timer?.cancel();
    if (up) {
      _timer = Timer.periodic(const Duration(minutes: 1), (_) => unawaited(pull()));
      unawaited(pull());
    }
    return 0;
  }

  Future<void> pull() async {
    try {
      final repo = ref.read(repoProvider);
      final newest = math.max(await repo.newestBucket() ?? 0, ref.read(prefsProvider).get(D.statsFrom));
      final r = await ref.read(apiProvider).traffic(sinceBucket: newest);
      if (!r.recording || r.buckets.isEmpty) return;
      await repo.mergeTraffic([
        for (final b in r.buckets)
          TrafficBucketsCompanion(
            bucket: Value(b.bucket.toInt()),
            directDown: Value(b.directDown.toInt()),
            directUp: Value(b.directUp.toInt()),
            proxyDown: Value(b.proxyDown.toInt()),
            proxyUp: Value(b.proxyUp.toInt()),
            peakDown: Value(b.peakDown.toInt()),
            peakUp: Value(b.peakUp.toInt()),
          )
      ]);
      await repo.pruneTraffic(DateTime.now().subtract(const Duration(days: 92)).millisecondsSinceEpoch ~/ 300000);
      state++;
    } catch (_) {
      // The next pull asks again from the newest bucket.
    }
  }

  Future<void> reset() async {
    await ref.read(repoProvider).resetTraffic();
    await ref.read(prefsProvider.notifier).set(D.statsFrom, DateTime.now().millisecondsSinceEpoch ~/ 300000 + 1);
    state++;
  }
}

final trafficLogProvider = NotifierProvider<TrafficLogNotifier, int>(TrafficLogNotifier.new);

/// The columns of a range: hours for today, days for a week and a month, weeks for three months.
final statsProvider = Provider.family<List<StatBucket>, StatsRange>((ref, range) {
  ref.watch(trafficLogProvider);
  final rows = ref.watch(statsRowsProvider(range)).value ?? const <db.TrafficBucket>[];
  return aggregateStats(rows, range, DateTime.now());
});

final statsRowsProvider = FutureProvider.family<List<db.TrafficBucket>, StatsRange>((ref, range) {
  ref.watch(trafficLogProvider);
  final (count, step) = rangeShape(range);
  final first = rangeStart(range, DateTime.now(), count, step);
  return ref.watch(repoProvider).trafficSince(first.millisecondsSinceEpoch ~/ 300000);
});

/// Folded subscription groups (the preference stores their ids).
class CollapsedNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final raw = ref.read(prefsProvider).get(K.collapsed);
    return raw.isEmpty ? {} : raw.split(',').toSet();
  }

  void toggle(String id) {
    final next = {...state};
    next.contains(id) ? next.remove(id) : next.add(id);
    state = next;
    ref.read(prefsProvider.notifier).set(K.collapsed, next.join(','));
  }
}

final collapsedProvider = NotifierProvider<CollapsedNotifier, Set<String>>(CollapsedNotifier.new);


