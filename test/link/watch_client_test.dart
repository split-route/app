import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/link/watch_client.dart';

void main() {
  test('opens again after a stream ends or fails, and reports live only while one is open', () async {
    final opened = <StreamController<int>>[];
    final lives = <bool>[];
    final got = <int>[];
    final c = WatchClient<int>(
      () {
        final s = StreamController<int>();
        opened.add(s);
        return s.stream;
      },
      onEvent: got.add,
      onLive: lives.add,
      maxDelay: const Duration(milliseconds: 20),
      random: Random(1),
    )..start();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(opened.length, 1);
    opened[0].add(1);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(c.live, isTrue);
    opened[0].addError('broken');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(opened.length, 2, reason: 'a failed stream is opened again');
    opened[1].add(2);
    await opened[1].close();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(opened.length, 3, reason: 'a finished stream is opened again');
    expect(got, [1, 2]);
    expect(lives, [true, false, true, false]);
    await c.stop();
  });

  test(
    'a stream that goes quiet is dropped by the watchdog and opened again',
    () async {
      var opens = 0;
      final c = WatchClient<int>(
        () {
          opens++;
          return StreamController<int>().stream; // never sends
        },
        onEvent: (_) {},
        watchdog: const Duration(milliseconds: 50),
        maxDelay: const Duration(milliseconds: 20),
      )..start();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(opens, greaterThan(2));
      await c.stop();
    },
  );

  test(
    'a stream that closes at once is not redialed in a tight loop',
    () async {
      var opens = 0;
      final c = WatchClient<int>(
        () {
          opens++;
          return Stream<int>.value(1); // one event, then closed
        },
        onEvent: (_) {},
        maxDelay: const Duration(seconds: 2),
        healthyAfter: const Duration(seconds: 30),
      )..start();
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(
        opens,
        lessThan(6),
        reason: 'the delay grows: 0.5 s, 1 s, 2 s, ...',
      );
      await c.stop();
    },
  );
}
