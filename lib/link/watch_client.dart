import 'dart:async';
import 'dart:math';

/// Keeps one server stream (the service's Watch) open: opens it, hands over each event, and opens it again when it ends, fails or
/// goes quiet. Nothing is replayed: every new stream starts with the service's whole status, so a reconnect is complete by itself.
///
///  * Backoff doubles from 0.5 s to [maxDelay] with jitter, and resets only after a stream stayed up for [healthyAfter]: a service
///    that closes right after its first message must not be redialed in a tight loop.
///  * A stream that sends nothing for [watchdog] (the service sends a heartbeat every 15 s) is dropped and opened again.
///  * [onLive] is true from a stream's first event until it ends; callers poll more slowly while it is.
class WatchClient<T> {
  WatchClient(
    this._open, {
    required this.onEvent,
    this.onLive,
    this.watchdog = const Duration(seconds: 45),
    this.maxDelay = const Duration(seconds: 10),
    this.healthyAfter = const Duration(seconds: 30),
    Random? random,
  }) : _rnd = random ?? Random();

  final Stream<T> Function() _open;
  final void Function(T) onEvent;
  final void Function(bool live)? onLive;
  final Duration watchdog, maxDelay, healthyAfter;
  final Random _rnd;

  bool _running = false;
  bool _live = false;
  Completer<void>? _wake; // ends the wait between streams (stop)
  StreamSubscription<T>? _sub;

  bool get live => _live;
  bool get running => _running;

  void start() {
    if (_running) return;
    _running = true;
    unawaited(_loop());
  }

  Future<void> stop() async {
    _running = false;
    await _sub?.cancel();
    _sub = null;
    _wake?.complete();
    _setLive(false);
  }

  void _setLive(bool v) {
    if (_live == v) return;
    _live = v;
    onLive?.call(v);
  }

  Duration _delay(int attempt) {
    final base = min(maxDelay.inMilliseconds, 500 * (1 << min(attempt, 10)));
    return Duration(
      milliseconds: (base * (0.5 + _rnd.nextDouble() * 0.5)).round(),
    );
  }

  Future<void> _loop() async {
    var attempt = 0;
    while (_running) {
      final began = DateTime.now();
      final ended = Completer<void>();
      Timer? dog;
      void kick() {
        dog?.cancel();
        dog = Timer(watchdog, () {
          _sub?.cancel();
          if (!ended.isCompleted) ended.complete();
        });
      }

      try {
        _sub = _open().listen(
          (e) {
            kick();
            _setLive(true);
            onEvent(e);
          },
          onError: (Object _) {
            if (!ended.isCompleted) ended.complete();
          },
          onDone: () {
            if (!ended.isCompleted) ended.complete();
          },
          cancelOnError: true,
        );
        kick();
        await ended.future;
      } catch (_) {
        // opening failed: the same as a stream that ended
      }
      dog?.cancel();
      await _sub?.cancel();
      _sub = null;
      _setLive(false);
      if (!_running) return;
      attempt = DateTime.now().difference(began) >= healthyAfter
          ? 0
          : attempt + 1;
      _wake = Completer<void>();
      await Future.any([Future<void>.delayed(_delay(attempt)), _wake!.future]);
    }
  }
}
