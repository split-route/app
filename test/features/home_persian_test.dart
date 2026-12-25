import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';

import '../support/harness.dart';

void main() {
  // With the app's own fonts: the test font is shorter than Vazirmatn, and hides text that does not fit.
  testWidgets("Home's header fits in Persian on a phone, with larger system text too", (t) async {
    await t.runAsync(() async {
      for (final file in ['Inter', 'Vazirmatn-NL']) {
        final bytes = ByteData.sublistView(File('assets/fonts/$file.ttf').readAsBytesSync());
        await (FontLoader(file.split('-').first)..addFont(Future.value(bytes))).load();
      }
    });
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'fa', 'selectedServer': 's1', 'vpnOn': true})) as Harness;
    t.view.physicalSize = const Size(393, 852);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    for (final scale in [1.0, 1.15]) {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      for (var i = 0; i < 10; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(t.takeException(), isNull, reason: 'text scale $scale');
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });
}
