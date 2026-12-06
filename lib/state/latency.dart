import 'dart:async';


import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import 'prefs.dart';
import 'services.dart';
import 'connection.dart';

// ───────────────────────── Latency card

/// The least time between two updates of the card while a test runs.
const _gap = Duration(seconds: 1);

class LatencyState {
  const LatencyState({this.running = false, this.progress = 0, this.result});
  final bool running;

  /// Requests sent, 0 to 10.
  final int progress;
  final LatencyResult? result;
}

/// Ten requests through the active server, sent back to back, the card updated at most once per `_gap`, the way Settings says to test (method, address, timeout). Ping is the
/// median, jitter the mean difference between consecutive answers, loss the share without an answer. The first three all failing
/// stops it.
class LatencyNotifier extends Notifier<LatencyState> {
  int _run = 0;

  @override
  LatencyState build() {
    ref.listen(connectionProvider.select((c) => c.phase), (prev, p) {
      _run++; // whatever was running measured another connection
      if (p == Phase.on) {
        unawaited(run());
      } else {
        state = const LatencyState();
      }
    });
    ref.listen(prefsProvider.select((p) => p.get(D.selectedServer)), (_, _) {
      if (ref.read(connectionProvider).phase == Phase.on) {
        _run++;
        unawaited(run());
      }
    });
    return const LatencyState();
  }

  Future<void> run() async {
    final id = ref.read(prefsProvider).get(D.selectedServer);
    if (state.running || id.isEmpty || ref.read(connectionProvider).phase != Phase.on) return;
    final mine = ++_run;
    final p = ref.read(prefsProvider);
    final method = p.get(K.testMethod);
    final api = ref.read(apiProvider);
    state = LatencyState(running: true, result: state.result);
    final times = <int?>[];
    var shown = DateTime.fromMillisecondsSinceEpoch(0);
    for (var i = 1; i <= 10; i++) {
      if (mine != _run || ref.read(connectionProvider).phase != Phase.on) return;
      int? ms;
      try {
        final r = await api.test([id], method: method == 'connect' ? '' : method, url: p.get(K.testUrl), timeoutMs: p.get(K.testTimeout) * 1000);
        final t = r.results[id];
        ms = t != null && t.error.isEmpty && t.ms > 0 ? t.ms : null;
      } catch (_) {}
      times.add(ms);
      if (mine != _run) return;
      if (times.length == 3 && times.every((t) => t == null)) {
        state = LatencyState(result: state.result);
        return;
      }
      // Requests go back to back and the progress follows each answer; the numbers are updated at most once per `_gap` (and always
      // at the end), so a fast network doesn't make their animation race.
      final last = i == 10;
      var result = state.result;
      if (last || DateTime.now().difference(shown) >= _gap) {
        shown = DateTime.now();
        result = _summary(times, id) ?? result;
      }
      state = LatencyState(running: !last, progress: i, result: result);
    }
  }

  /// Ping is the median of the answers so far, jitter the mean difference between consecutive answers, loss the share without one;
  /// null when nothing has answered yet.
  LatencyResult? _summary(List<int?> times, String id) {
    final seq = [for (final t in times) ?t];
    if (seq.isEmpty) return null;
    final ok = [...seq]..sort();
    var jitter = 0.0;
    for (var i = 1; i < seq.length; i++) {
      jitter += (seq[i] - seq[i - 1]).abs();
    }
    jitter = seq.length > 1 ? jitter / (seq.length - 1) : 0;
    final median = ok.length.isOdd ? ok[ok.length ~/ 2] : ((ok[ok.length ~/ 2 - 1] + ok[ok.length ~/ 2]) / 2).round();
    return LatencyResult(pingMs: median, jitterMs: jitter.round(), loss: 1 - ok.length / times.length, serverId: id);
  }
}

final latencyProvider = NotifierProvider<LatencyNotifier, LatencyState>(LatencyNotifier.new);

