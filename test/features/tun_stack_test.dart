import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/state/navigation.dart';

import '../support/harness.dart';

void main() {
  testWidgets('the TUN stack chosen under Advanced reaches the service, and System sends the default', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'})) as Harness;
    t.view.physicalSize = const Size(1100, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await settle();
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.advanced);
    await settle();
    expect(h.service.applied!.tun.stack, '');

    await t.tap(find.text('System'));
    await settle();
    await t.tap(find.text('gVisor').last);
    await settle();
    expect(h.service.applied!.tun.stack, 'gvisor');

    await t.tap(find.text('gVisor'));
    await settle();
    await t.tap(find.text('System').last);
    await settle();
    expect(h.service.applied!.tun.stack, '');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
