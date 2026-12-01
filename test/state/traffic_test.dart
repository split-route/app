import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

Future<void> until(bool Function() ok, {int ms = 4000}) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('timed out');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  test('the speed cards follow the service once a second while connected and Home is open', () async {
    final h = await harness(prefsValues: {'selectedServer': 's1', 'vpnOn': true});
    final c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(trafficProvider, (_, _) {});
    await until(() => c.read(connectionProvider).phase == Phase.on);
    await until(() => c.read(trafficProvider).down > 0);
    final first = c.read(trafficProvider).down;
    await until(() => c.read(trafficProvider).down != first, ms: 3000);
    expect(c.read(trafficProvider).downHistory.length, greaterThan(1));
    expect(c.read(trafficProvider).sessionDown, greaterThan(0));
  });
}
