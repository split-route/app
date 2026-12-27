import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart' show SprButton;
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/features/routing/rule_dialogs.dart';
import 'package:splitroute/state/app_state.dart';

import '../support/harness.dart';

void main() {
  testWidgets('a rule for the network this device is on takes its router in one tap, and is saved with it', (t) async {
    final native = FakeNative();
    final h = await t.runAsync(() => harness(native: native)) as Harness;
    t.view.physicalSize = const Size(1100, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await t.pump(const Duration(seconds: 1));
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.read(navProvider.notifier).go(Destination.routing);
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    unawaited(showAddRule(t.element(find.text('Final route'))));
    await settle();
    await t.tap(find.text('Add sites or addresses').last);
    await settle();
    await t.tap(find.widgetWithText(SprButton, 'Advanced').last);
    await settle();
    await t.enterText(find.descendant(of: find.byType(SprDialog), matching: find.byType(EditableText)).first, 'At home');
    final fold = find.text('Network you are on');
    await t.ensureVisible(fold);
    await t.tap(fold);
    await settle();
    // A Mac's service is not told the Wi-Fi's name, so only the router is offered.
    expect(find.text('Wi-Fi name'), findsNothing);
    final use = find.widgetWithText(SprButton, 'Use the current network');
    await t.ensureVisible(use);
    await settle();
    await t.tap(use);
    await settle();
    await t.tap(use); // again: it is there already
    await settle();
    expect(find.text('a4:91:b1:00:11:22'), findsOneWidget);
    await t.tap(find.text('Wi-Fi').last);
    await settle();
    await t.tap(find.widgetWithText(SprButton, 'Add').last);
    await settle();
    final r = c.read(rulesProvider).rules.firstWhere((r) => r.name == 'At home');
    final saved = await t.runAsync(() => c.read(rulesProvider.notifier).builderOf(r.id));
    expect(jsonEncode(saved!.$1), '{"gateway_mac_address":["a4:91:b1:00:11:22"],"network_type":["wifi"]}');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });
}
