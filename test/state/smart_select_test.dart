import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/state/smart_select.dart';

import '../support/harness.dart';

Future<void> until(bool Function() ok, {int ms = 3000}) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('timed out');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  late Harness h;
  late ProviderContainer c;
  var clock = DateTime(2026, 12, 1, 12);

  setUp(() async {
    h = await harness(prefsValues: {'selectedServer': 's1', 'vpnOn': true, 'smartSelect': true});
    c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
    clock = DateTime(2026, 12, 1, 12);
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(serversProvider, (_, _) {});
    await until(() => c.read(connectionProvider).phase == Phase.on);
    c.read(smartSelectProvider.notifier).now = () => clock;
    // Only s1..s3 take part: the rest of the pool does not answer.
    for (final s in MockData2.ids) {
      h.service.latency[s] = null;
    }
  });

  String selected() => c.read(prefsProvider).get(D.selectedServer);
  String? note() => c.read(smartSelectProvider).note;

  test('moves to a server that is faster by more than the tolerance, and says so', () async {
    h.service.latency.addAll({'s1': 400, 's2': 100});
    await c.read(smartSelectProvider.notifier).pass(SmartReason.enabled);
    await until(() => selected() == 's2');
    expect(note(), contains('Switched from Frankfurt 01 to Frankfurt 02'));
    expect(c.read(serversProvider).pings['s2'], 100, reason: 'the rows show the numbers as a manual test would');
  });

  test('stays when the best is not faster by more than the tolerance', () async {
    h.service.latency.addAll({'s1': 250, 's2': 200});
    await c.read(smartSelectProvider.notifier).pass(SmartReason.enabled);
    expect(selected(), 's1');
    expect(note(), contains('stays the best'));
  });

  test('nothing answered: nothing changes, and it says so', () async {
    await c.read(smartSelectProvider.notifier).pass(SmartReason.scheduled);
    expect(selected(), 's1');
    expect(note(), contains('no server answered'));
  });

  test('three misses of the active server in a row move it', () async {
    final n = c.read(smartSelectProvider.notifier);
    await n.poll(); // the first check is a full one: nothing answers, so nothing changes, and it waits a minute
    expect(selected(), 's1');
    clock = clock.add(const Duration(minutes: 5));
    h.service.latency.addAll({'s2': 100, 's3': 100}); // the active s1 stays unanswered
    for (var i = 0; i < 6 && selected() == 's1'; i++) {
      clock = clock.add(const Duration(seconds: 31));
      await n.poll();
    }
    expect(selected(), 's2');
    expect(note(), contains('Frankfurt 01 stopped answering'));
  });

  test('a person who chose another server meanwhile is left alone, and a server with a session is never judged', () async {
    final n = c.read(smartSelectProvider.notifier);
    c.read(prefsProvider.notifier).set(D.selectedServer, 'h2'); // OpenVPN
    await until(() => selected() == 'h2');
    h.service.latency['s2'] = 10;
    await n.pass(SmartReason.scheduled);
    expect(selected(), 'h2');
    expect(note(), contains('OpenVPN'));
  });
}

abstract final class MockData2 {
  static const ids = ['s1', 's2', 's3', 's4', 's5', 's6', 's7', 's8', 'a1', 'a2', 'a3', 'a4', 'h1', 'h3'];
}
