import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/state/navigation.dart';

import '../support/harness.dart';

void main() {
  testWidgets("another VPN's address typed under Advanced reaches the service; a network is refused", (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'})) as Harness;
    t.view.physicalSize = const Size(1100, 2400);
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
    expect(h.service.applied!.killSwitchFrom, isEmpty);

    await t.ensureVisible(find.text("Other VPN's address"));
    // The dialog first asks the system for this Mac's addresses, which takes real time.
    await t.runAsync(() async {
      await t.tap(find.text("Other VPN's address"));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await settle();
    await t.enterText(find.byType(EditableText).last, '100.64.0.0/10');
    await t.tap(find.text('Save'));
    await settle();
    expect(find.text('"100.64.0.0/10" is not a single IPv4 address.'), findsOneWidget);

    await t.enterText(find.byType(EditableText).last, '100.92.0.7');
    // Saved from where the dialog was opened: in real time too.
    await t.runAsync(() async {
      await t.tap(find.text('Save'));
      await t.pump();
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await settle();
    expect(h.service.applied!.killSwitchFrom, ['100.92.0.7']);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }, skip: !Platform.isMacOS);
}
