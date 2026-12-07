import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import 'connection.dart';
import 'prefs.dart';
import 'services.dart';

// ───────────────────────── Latency card

class LatencyState {
  const LatencyState({this.running = false, this.progress = 0, this.result});
  final bool running;

  /// Requests sent in the run, 0 to 3.
  final int progress;
  final LatencyResult? result;
}

/// The server the default route is on now: the one auto select moved to while Auto is on, else the one the person chose.
final effectiveServerIdProvider = Provider<String>((ref) {
  final chosen = ref.watch(prefsProvider.select((p) => p.get(D.selectedServer)));
  final auto = ref.watch(prefsProvider.select((p) => p.get(D.autoGroup))).isNotEmpty;
  final current = ref.watch(syncProvider.select((s) => s.status?.hasAuto() == true ? s.status!.auto.current : ''));
  return auto && current.isNotEmpty ? current : chosen;
});

/// Whether Auto shares the default route over several servers (Auto Balanced, Round Robin): no single server carries the traffic, so
/// there is no one server or exit address to show.
final autoPooledProvider = Provider<bool>((ref) => ref.watch(syncProvider.select((s) => s.status?.hasAuto() == true && s.status!.auto.pooled)));

/// What the card shows: the service's own measurement of the default server (three requests: when the connection comes up, when the
/// server changes, every five minutes, and when asked), never one the app makes. A result for another server than the current one is
/// not shown. The service keeps the last one, so the card has it when the app opens.
class LatencyNotifier extends Notifier<LatencyState> {
  bool _asked = false;

  @override
  LatencyState build() {
    final on = ref.watch(connectionProvider.select((c) => c.phase == Phase.on));
    final id = ref.watch(effectiveServerIdProvider);
    final l = ref.watch(syncProvider.select((s) => s.status?.hasLatency() == true ? s.status!.latency : null));
    if (!on || l == null || l.tunnel != id) {
      return LatencyState(running: _asked && on);
    }
    if (!l.running) _asked = false;
    return LatencyState(
      running: l.running || _asked,
      progress: l.sent,
      result: l.sent == 0 || (l.pingMs == 0 && l.running)
          ? null
          : LatencyResult(
              pingMs: l.pingMs,
              jitterMs: l.jitterMs,
              loss: l.lossPct / 100,
              serverId: l.tunnel,
              at: l.atMs.toInt() == 0 ? null : DateTime.fromMillisecondsSinceEpoch(l.atMs.toInt()),
            ),
    );
  }

  /// Asks the service for a measurement now.
  Future<void> run() async {
    if (state.running || ref.read(connectionProvider).phase != Phase.on) return;
    _asked = true;
    ref.invalidateSelf();
    try {
      await ref.read(apiProvider).runLatency();
    } catch (_) {
      _asked = false;
      ref.invalidateSelf();
    }
  }
}

final latencyProvider = NotifierProvider<LatencyNotifier, LatencyState>(LatencyNotifier.new);
