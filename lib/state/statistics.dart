import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/stats.dart';
import '../domain/usage.dart';
import '../link/daemon_link.dart';
import '../models/models.dart';
import '../store/database.dart' as db;
import '../store/database.dart' show TrafficBucketsCompanion;
import 'prefs.dart';
import 'services.dart';
import 'site_icons.dart';

// ───────────────────────── Statistics

/// Keeps the traffic table up to date: asks the service for the 5-minute buckets after its newest one every minute while the
/// service is reachable, and merges them (each field takes the larger value). The service always counts (Home's speeds come
/// from it), but nothing is stored while [K.statistics] is off, nor which app, site and server it was while [K.usage] is.
class TrafficLogNotifier extends Notifier<int> {
  Timer? _timer, _pruning;

  /// How long the statistics are kept: the longest range shown is 13 weeks.
  static const keptDays = 92;

  @override
  int build() {
    ref.onDispose(() {
      _timer?.cancel();
      _pruning?.cancel();
    });
    // By the clock: with the recording off, or no service to ask, nothing new comes that would push the old out.
    _pruning?.cancel();
    _pruning = Timer.periodic(const Duration(hours: 6), (_) => unawaited(prune()));
    unawaited(prune());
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

  /// Deletes what is older than [keptDays].
  Future<void> prune() async {
    try {
      final repo = ref.read(repoProvider), oldest = DateTime.now().subtract(const Duration(days: keptDays));
      await repo.pruneTraffic(oldest.millisecondsSinceEpoch ~/ 300000);
      await repo.pruneUsage(usageSlotOf(oldest));
    } catch (e) {
      debugPrint('statistics: ${e.runtimeType}'); // the next one tries again
    }
  }

  Future<void> pull() async {
    await _pullTotals();
    await _pullUsage();
  }

  /// Counts the deletions, so that an answer already on its way when one happens is not stored after it.
  int _deleted = 0;

  bool _pulling = false;

  Future<void> _pullUsage() async {
    final prefs = ref.read(prefsProvider);
    if (_pulling || !prefs.get(K.statistics) || !prefs.get(K.usage) || (ref.read(syncProvider).status?.apiRev ?? 0) < usageApiRev) return;
    _pulling = true;
    try {
      final repo = ref.read(repoProvider);
      final run = _deleted;
      final from = prefs.get(D.usageFrom);
      final r = await ref.read(apiProvider).usage(sinceSlot: math.max(await repo.newestUsage() ?? 0, from));
      if (run != _deleted || !ref.mounted) return;
      if (from != 0) await ref.read(prefsProvider.notifier).set(D.usageFrom, 0);
      if (r.entries.isEmpty) return;
      await repo.mergeUsage(usageRowsOf(r.entries));
      if (run != _deleted) return await repo.clearUsage();
      if (ref.mounted) state++;
    } catch (_) {
      // The next pull asks again.
    } finally {
      _pulling = false;
    }
  }

  static int _nextBucket() => DateTime.now().millisecondsSinceEpoch ~/ 300000 + 1;

  /// Turns [K.statistics] or [K.usage] on or off. Off, what is recorded stays until [reset]; the last minute's is fetched first, as the
  /// service drops it.
  Future<void> setRecording(PrefKey<bool> key, bool on) async {
    if (!on) await pull();
    final prefs = ref.read(prefsProvider.notifier);
    // What the service counted while it was off is not pulled.
    if (on && key == K.statistics) await prefs.set(D.statsFrom, _nextBucket());
    await prefs.set(key, on);
  }

  Future<void> _deleteUsage() async {
    _deleted++;
    await ref.read(siteIconsProvider).clear();
    ref.invalidate(siteIconProvider);
    await ref.read(repoProvider).clearUsage();
    final next = usageSlotOf(DateTime.now()) + 1;
    await ref.read(prefsProvider.notifier).set(D.usageFrom, next); // for when the service can't be told now
    state++;
    if ((ref.read(syncProvider).status?.apiRev ?? 0) < usageApiRev) return;
    try {
      await ref.read(apiProvider).usage(sinceSlot: next);
      await ref.read(prefsProvider.notifier).set(D.usageFrom, 0);
    } catch (_) {
      // The next pull tells it.
    }
  }

  Future<void> _pullTotals() async {
    try {
      final repo = ref.read(repoProvider);
      if (!ref.read(prefsProvider).get(K.statistics)) {
        // Asked from the next bucket on, the service forgets the ones before it.
        await ref.read(apiProvider).traffic(sinceBucket: _nextBucket());
        return;
      }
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
      state++;
    } catch (_) {
      // The next pull asks again from the newest bucket.
    }
  }

  Future<void> reset() async {
    await ref.read(repoProvider).resetTraffic();
    await ref.read(prefsProvider.notifier).set(D.statsFrom, _nextBucket());
    await _deleteUsage();
  }
}

final trafficLogProvider = NotifierProvider<TrafficLogNotifier, int>(TrafficLogNotifier.new);

/// Watched by what shows the numbers: they are fetched when it opens and, with true (today's), every 5 seconds while it is there and the
/// window can be seen. With false (a long range, which is much to add up and hardly changes) they go on as always, every minute.
final statsLiveProvider = Provider.autoDispose.family<void, bool>((ref, often) {
  void pull() {
    final seen = WidgetsBinding.instance.lifecycleState;
    if (!ref.mounted || seen == AppLifecycleState.hidden || seen == AppLifecycleState.paused) return;
    if (ref.read(syncProvider).link == LinkState.up) unawaited(ref.read(trafficLogProvider.notifier).pull());
  }

  if (often) {
    final timer = Timer.periodic(const Duration(seconds: 5), (_) => pull());
    ref.onDispose(timer.cancel);
  }
  unawaited(Future.microtask(pull));
});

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

/// What the usage is shown by, on Statistics' card and on the page with all of it.
class UsageByNotifier extends Notifier<UsageBy> {
  @override
  UsageBy build() => UsageBy.app;
  void choose(UsageBy by) => state = by;
}

final usageByProvider = NotifierProvider<UsageByNotifier, UsageBy>(UsageByNotifier.new);

/// The range Statistics shows.
final statsRangeProvider = Provider<StatsRange>((ref) {
  final name = ref.watch(prefsProvider.select((p) => p.get(K.statsRange)));
  return StatsRange.values.firstWhere((r) => r.name == name, orElse: () => StatsRange.today);
});

/// What each app, site or server carried in a range, the most first ([usageListMax] of them), as it grows.
final usageProvider = FutureProvider.autoDispose.family<List<UsageTotal>, (StatsRange, UsageBy)>((ref, q) {
  ref.watch(trafficLogProvider);
  return ref.watch(repoProvider).usageSince(_firstUsageSlot(q.$1), q.$2);
});

/// The same as it was when it was opened, for the page with all of it: rows that move and change places can't be read. So are the ones
/// below, of that page and of the details.
final usageListProvider = FutureProvider.autoDispose.family<List<UsageTotal>, (StatsRange, UsageBy)>(
  (ref, q) => ref.watch(repoProvider).usageSince(_firstUsageSlot(q.$1), q.$2),
);

/// The sites of a range with a text in their name, also those that are not among the ones [usageListProvider] has.
final usageFoundProvider = FutureProvider.autoDispose.family<List<UsageTotal>, (StatsRange, String)>((ref, q) {
  return ref.watch(repoProvider).usageSince(_firstUsageSlot(q.$1), UsageBy.site, find: q.$2);
});

/// What one app, site or server (its [UsageBy] and key) carried in a range.
final usageTotalProvider = FutureProvider.autoDispose.family<UsageTotal, (StatsRange, UsageBy, String)>((ref, q) {
  return ref.watch(repoProvider).usageTotal(_firstUsageSlot(q.$1), q.$2, q.$3);
});

/// The same by the others it was with, the most first.
final usageWithinProvider = FutureProvider.autoDispose.family<List<UsageTotal>, (StatsRange, UsageBy, String, UsageBy)>((ref, q) {
  return ref.watch(repoProvider).usageWithin(_firstUsageSlot(q.$1), q.$2, q.$3, q.$4);
});

int _firstUsageSlot(StatsRange range) {
  final (count, step) = rangeShape(range);
  return usageSlotOf(rangeStart(range, DateTime.now(), count, step));
}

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


