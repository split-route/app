import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/features/home/home_widgets.dart' show PowerButton;
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';

import '../support/harness.dart';

/// With the kill switch on, a stop asks the one question that no setting skips: stopping also lifts the kill switch's block.
Future<ProviderContainer> _connected(WidgetTester t, Map<String, Object> prefs) async {
  final h = await t.runAsync(() => harness(prefsValues: {'selectedServer': 's1', ...prefs})) as Harness;
  t.view.physicalSize = const Size(950, 640);
  t.view.devicePixelRatio = 1;
  addTearDown(() => t.view.resetPhysicalSize());
  await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
  await t.pump(const Duration(milliseconds: 400));
  final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
  c.read(connectionProvider.notifier).toggle();
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(seconds: 1));
  }
  expect(c.read(connectionProvider).phase, Phase.on);
  return c;
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
  await inter.load();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('kill switch on: stopping asks, and "Before disconnecting" off does not skip it', (t) async {
    final c = await _connected(t, {'killSwitch': true, 'confirmDisconnect': false});
    await t.tap(find.byType(PowerButton));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Disconnect and lift the kill switch?'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pump(const Duration(milliseconds: 400));
    expect(c.read(connectionProvider).phase, Phase.on, reason: 'cancel keeps the connection');

    await t.tap(find.byType(PowerButton));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Disconnect').last);
    await t.pump(const Duration(seconds: 2));
    expect(c.read(connectionProvider).phase, Phase.off);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
  });

  testWidgets('kill switch off and "Before disconnecting" off: stops at once, no question', (t) async {
    final c = await _connected(t, {'killSwitch': false, 'confirmDisconnect': false});
    await t.tap(find.byType(PowerButton));
    await t.pump(const Duration(seconds: 2));
    expect(find.text('Disconnect and lift the kill switch?'), findsNothing);
    expect(c.read(connectionProvider).phase, Phase.off);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
  });
}
