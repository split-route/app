import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;

import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'latency.dart' show effectiveServerIdProvider;
import 'services.dart';
import 'test_history.dart';

enum SpeedPhase { ping, download, upload, done }

/// A speed test: the one that runs, or the last that finished. Speeds are bytes per second.
class SpeedRun {
  const SpeedRun({
    this.phase = SpeedPhase.ping,
    this.progress = 0,
    this.ping = 0,
    this.jitter = 0,
    this.downPing = 0,
    this.upPing = 0,
    this.loss,
    this.down = 0,
    this.up = 0,
    this.used = 0,
    this.place = '',
    this.provider = '',
    this.tunnel = '',
    this.direct = false,
    this.at = 0,
    this.downs = const [],
    this.ups = const [],
    this.address,
  });
  final SpeedPhase phase;
  final double progress, ping, jitter, down, up;

  /// The ping while the download, and the upload, fills the line; 0 until it is known, and from an older service.
  final double downPing, upPing;

  /// The percentage of packets lost; null until it is known, and when the server carries no UDP.
  final double? loss;

  /// Bytes the test moved.
  final int used;

  /// The airport code of the data center that answered.
  final String place;

  /// Whose it is: cloudflare or apple; empty when the service doesn't say.
  final String provider;

  /// The id of the server it went through; empty for a pool of them, and when [direct] (the VPN was off).
  final String tunnel;
  final bool direct;

  /// When it finished, in milliseconds.
  final int at;

  /// The speed through each phase, five times a second.
  final List<double> downs, ups;

  /// Where its traffic left from; null until it is looked up, after the test, and when no one address says it.
  final pb.ExitIpResponse? address;

  SpeedRun next(pb.SpeedTestEvent e, int now) {
    final p = SpeedPhase.values.asNameMap()[e.phase] ?? phase;
    // An event at the start of a phase has no speed yet, and the one that ends it has the measurement, not a moment of it.
    final moment = e.progress > 0 && e.progress < 1;
    return SpeedRun(
      phase: p,
      progress: e.progress,
      ping: e.pingMs,
      jitter: e.jitterMs,
      downPing: e.downPingMs,
      upPing: e.upPingMs,
      loss: e.hasLossPercent() ? e.lossPercent : null,
      down: e.down,
      up: e.up,
      used: e.used.toInt(),
      place: e.place,
      provider: e.provider,
      tunnel: e.tunnel,
      direct: e.direct,
      at: p == SpeedPhase.done ? now : 0,
      // Pings again after a download: the server refused halfway and another one does the whole test.
      downs: p == SpeedPhase.ping ? const [] : (p == SpeedPhase.download && moment ? [...downs, e.down] : downs),
      ups: p == SpeedPhase.ping || p == SpeedPhase.download ? const [] : (p == SpeedPhase.upload && moment ? [...ups, e.up] : ups),
    );
  }

  Map<String, Object?> toJson() => {
    'ping': ping, 'jitter': jitter, 'downPing': downPing, 'upPing': upPing, 'loss': loss, 'down': down, 'up': up, 'used': used, 'place': place, 'provider': provider, 'tunnel': tunnel, 'direct': direct, 'at': at,
    'downs': [for (final v in downs) v.round()], 'ups': [for (final v in ups) v.round()],
    'address': addressToJson(direct ? maskedAddress(address) : address),
  };

  /// Null for what isn't a finished test.
  static SpeedRun? fromJson(Object? json) {
    try {
      final j = json as Map<String, dynamic>;
      double d(String k) => (j[k] as num).toDouble();
      List<double> all(String k) => [for (final v in j[k] as List) (v as num).toDouble()];
      return SpeedRun(phase: SpeedPhase.done, progress: 1, ping: d('ping'), jitter: d('jitter'), downPing: (j['downPing'] as num?)?.toDouble() ?? 0, upPing: (j['upPing'] as num?)?.toDouble() ?? 0, loss: (j['loss'] as num?)?.toDouble(), down: d('down'), up: d('up'), used: j['used'] as int, place: j['place'] as String, provider: j['provider'] as String? ?? '', tunnel: j['tunnel'] as String, direct: j['direct'] as bool, at: j['at'] as int, downs: all('downs'), ups: all('ups'), address: addressFromJson(j['address']));
    } catch (_) {
      return null;
    }
  }
}

final speedHistoryProvider = NotifierProvider<TestHistory<SpeedRun>, List<SpeedRun>>(() => TestHistory('speed_test', at: (r) => r.at, toJson: (r) => r.toJson(), fromJson: SpeedRun.fromJson));

class SpeedTestState {
  const SpeedTestState({this.run, this.running = false, this.error});
  final SpeedRun? run;
  final bool running;

  /// Why the last one failed, in the service's words.
  final String? error;
}

/// It goes on while another page is open; nothing else starts one, for it uses the person's data.
class SpeedTestNotifier extends Notifier<SpeedTestState> {
  StreamSubscription<pb.SpeedTestEvent>? _sub;

  SpeedRun? get _last => ref.read(speedHistoryProvider).firstOrNull;

  @override
  SpeedTestState build() {
    ref.onDispose(() => unawaited(_sub?.cancel()));
    ref.listen(speedHistoryProvider, (_, _) {
      if (!state.running) state = SpeedTestState(run: _last, error: state.error);
    });
    return SpeedTestState(run: _last);
  }

  void start() {
    if (state.running) return;
    var run = const SpeedRun();
    state = SpeedTestState(run: run, running: true);
    _sub = ref.read(apiProvider).speedTest().listen(
      (e) {
        run = run.next(e, DateTime.now().millisecondsSinceEpoch);
        state = SpeedTestState(run: run, running: true);
      },
      onError: (Object e) => _end(error: e is GrpcError ? e.message ?? e.codeName : '$e'),
      onDone: () {
        if (run.phase != SpeedPhase.done) return _end(error: '');
        _sub = null;
        state = SpeedTestState(run: run);
        ref.read(speedHistoryProvider.notifier).add(run);
        unawaited(_locate(run));
      },
      cancelOnError: true,
    );
  }

  /// Adds the address to the finished [run]: after it, so the question doesn't take part in the measurement.
  Future<void> _locate(SpeedRun run) async {
    if (!run.direct && run.tunnel.isEmpty) return; // a pool: each connection has its own
    try {
      final api = ref.read(apiProvider);
      final address = await (run.direct ? api.directIp() : api.exitIp());
      if (!ref.mounted || (!run.direct && ref.read(effectiveServerIdProvider) != run.tunnel)) return;
      ref.read(speedHistoryProvider.notifier).replace(run, SpeedRun.fromJson({...run.toJson(), 'address': addressToJson(address)})!);
    } catch (_) {}
  }

  void stop() {
    unawaited(_sub?.cancel());
    _end();
  }

  /// The last finished one is shown again.
  void _end({String? error}) {
    _sub = null;
    state = SpeedTestState(run: _last, error: error);
  }
}

final speedTestProvider = NotifierProvider<SpeedTestNotifier, SpeedTestState>(SpeedTestNotifier.new);
