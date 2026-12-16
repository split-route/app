import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'connection.dart';
import 'navigation.dart';
import 'services.dart';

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

/// How often the cards are asked when the service does not push: each answer carries every per-second sample since the last one.
const _every = Duration(seconds: 2);

/// With the service's stream open the speeds arrive as events, and the session totals are only read now and then.
const _everyLive = Duration(seconds: 10);

/// The engine's own per-second rates, while connected and Home is on screen: pushed by the service when its stream is open, else
/// asked of it every 2 seconds. The tun's byte counters count a proxied byte twice, so they read about double.
class TrafficNotifier extends Notifier<TrafficState> {
  Timer? _timer;
  StreamSubscription<pb.SpeedSample>? _events;
  int _since = 0;
  var _last = const TrafficState();

  @override
  TrafficState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _events?.cancel();
    });
    final live = ref.watch(watchLiveProvider);
    final on = ref.watch(connectionProvider.select((c) => c.phase == Phase.on));
    final home = ref.watch(
      navProvider.select((n) => n.page == Destination.home),
    );
    _timer?.cancel();
    _timer = null;
    _events?.cancel();
    _events = null;
    if (on && home) {
      if (live) {
        _events = ref.read(syncProvider.notifier).speeds.listen(_sample);
      }
      _timer = Timer.periodic(
        live ? _everyLive : _every,
        (_) => unawaited(_poll(speeds: !live)),
      );
      unawaited(_poll(speeds: !live));
    } else if (!on) {
      _since = 0;
      return _last = const TrafficState();
    }
    return _last;
  }

  List<double> _push(List<double> h, Iterable<double> v) =>
      [...h, ...v].takeLast(28);

  /// One speed the service pushed.
  void _sample(pb.SpeedSample s) {
    if (s.tMs.toInt() < _since) return; // already seen in a poll
    _since = s.tMs.toInt() + 1;
    state = _last = TrafficState(
      down: s.down.toDouble(),
      up: s.up.toDouble(),
      downHistory: _push(state.downHistory, [s.down.toDouble()]),
      upHistory: _push(state.upHistory, [s.up.toDouble()]),
      sessionDown: state.sessionDown,
      sessionUp: state.sessionUp,
      peakDown: state.peakDown,
      peakUp: state.peakUp,
    );
  }

  Future<void> _poll({required bool speeds}) async {
    try {
      final r = await ref
          .read(apiProvider)
          .traffic(
            sinceSpeedMs: !speeds
                ? 0
                : (_since == 0
                      ? DateTime.now().millisecondsSinceEpoch - 60000
                      : _since),
          );
      if (!r.recording) {
        debugPrint('traffic: the service is not recording (stats off)');
      }
      if (!r.recording) return;
      final session = r.hasSession() ? r.session : null;
      if (r.speeds.isEmpty) {
        // The totals alone (the stream carries the speeds).
        if (session != null) {
          state = _last = TrafficState(
            down: state.down,
            up: state.up,
            downHistory: state.downHistory,
            upHistory: state.upHistory,
            sessionDown: session.down.toInt(),
            sessionUp: session.up.toInt(),
            peakDown: session.peakDown.toDouble(),
            peakUp: session.peakUp.toDouble(),
          );
        }
        return;
      }
      _since = r.speeds.last.tMs.toInt() + 1;
      final downs = [for (final s in r.speeds) s.down.toDouble()];
      final ups = [for (final s in r.speeds) s.up.toDouble()];
      state = _last = TrafficState(
        down: downs.reduce((a, b) => a + b) / downs.length,
        up: ups.reduce((a, b) => a + b) / ups.length,
        downHistory: _push(state.downHistory, downs),
        upHistory: _push(state.upHistory, ups),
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

final trafficProvider = NotifierProvider<TrafficNotifier, TrafficState>(
  TrafficNotifier.new,
);
