import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import 'services.dart';
import 'navigation.dart';
import 'connection.dart';

// ───────────────────────── Traffic (Home's speed cards)

class TrafficState {
  const TrafficState({
    this.down = 0,
    this.up = 0,
    this.downHistory = const [],
    this.upHistory = const [],
    this.sessionDown = 0,
    this.sessionUp = 0,
    this.peakDown = 0,
    this.peakUp = 0,
  });

  /// Bytes per second.
  final double down, up;
  final List<double> downHistory, upHistory;
  final int sessionDown, sessionUp;
  final double peakDown, peakUp;
}

/// How often the cards refresh; each answer carries every per-second sample since the last one.
const _every = Duration(seconds: 2);

/// The engine's own per-second rates, asked of the service every 2 seconds while connected and Home is on screen: the tun's byte
/// counters count a proxied byte twice, so they read about double.
class TrafficNotifier extends Notifier<TrafficState> {
  Timer? _timer;
  int _since = 0;
  var _last = const TrafficState();

  @override
  TrafficState build() {
    ref.onDispose(() => _timer?.cancel());
    final on = ref.watch(connectionProvider.select((c) => c.phase == Phase.on));
    final home = ref.watch(navProvider.select((n) => n.page == Destination.home));
    _timer?.cancel();
    _timer = null;
    if (on && home) {
      _timer = Timer.periodic(_every, (_) => unawaited(_poll()));
      unawaited(_poll());
    } else if (!on) {
      _since = 0;
      return _last = const TrafficState();
    }
    return _last;
  }

  Future<void> _poll() async {
    try {
      final r = await ref.read(apiProvider).traffic(sinceSpeedMs: _since == 0 ? DateTime.now().millisecondsSinceEpoch - 60000 : _since);
      if (!r.recording) debugPrint('traffic: the service is not recording (stats off)');
      if (!r.recording || r.speeds.isEmpty) return;
      _since = r.speeds.last.tMs.toInt() + 1;
      List<double> push(List<double> h, Iterable<double> v) => [...h, ...v].takeLast(28);
      final downs = [for (final s in r.speeds) s.down.toDouble()];
      final ups = [for (final s in r.speeds) s.up.toDouble()];
      final session = r.hasSession() ? r.session : null;
      state = _last = TrafficState(
        down: downs.reduce((a, b) => a + b) / downs.length,
        up: ups.reduce((a, b) => a + b) / ups.length,
        downHistory: push(state.downHistory, downs),
        upHistory: push(state.upHistory, ups),
        sessionDown: session?.down.toInt() ?? state.sessionDown,
        sessionUp: session?.up.toInt() ?? state.sessionUp,
        peakDown: session?.peakDown.toDouble() ?? state.peakDown,
        peakUp: session?.peakUp.toDouble() ?? state.peakUp,
      );
    } catch (e) {
      // A missed second is a gap in the meter, not an error; it is logged for a developer.
      debugPrint('traffic: $e');
    }
  }
}

extension on List<double> {
  List<double> takeLast(int n) => length <= n ? this : sublist(length - n);
}

final trafficProvider = NotifierProvider<TrafficNotifier, TrafficState>(TrafficNotifier.new);

