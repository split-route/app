import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/state/app_state.dart';

import '../support/harness.dart';

void main() {
  for (final size in [const Size(1100, 900), const Size(393, 852)]) {
    testWidgets('edit mode slides the rules aside and leaves the final route alone; Block IPv6 and threat protection are not there (${size.width.toInt()} wide)', (t) async {
      final h = await t.runAsync(harness) as Harness;
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(() => t.view.resetPhysicalSize());
      await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
      await t.pump(const Duration(seconds: 1));
      ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.routing);
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }

      double x(String text) => t.getTopLeft(find.text(text)).dx;
      final lan = x('Bypass LAN'), last = x('Final route');
      await t.tap(find.byTooltip('Edit rules'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      final mid = x('Bypass LAN');
      await t.pump(const Duration(seconds: 1));
      final end = x('Bypass LAN');

      expect(end, greaterThan(lan));
      expect(mid, inExclusiveRange(lan, end), reason: 'the row moves over time, not at once');
      expect(find.text('Block IPv6'), findsNothing);
      expect(find.text('Threat protection'), findsNothing);
      expect(x('Final route'), last);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }
}
