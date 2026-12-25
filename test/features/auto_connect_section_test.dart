import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/platform.dart' as os;
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/domain/auto_connect.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart';

import '../support/harness.dart';

/// `SHOTS=/tmp/shots` writes what the section looks like (see shots_test.dart).
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/auto_$name.png'));
}

void main() {
  setUpAll(() async {
    for (final (family, file) in [('Inter', 'Inter'), ('Vazirmatn', 'Vazirmatn-NL')]) {
      final f = File('assets/fonts/$file.ttf');
      if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  });

  for (final (lang, width) in [('en', 1100.0), ('fa', 420.0)]) {
    testWidgets('the network the device is on is trusted once, under a given name, and removed after a question ($lang)', skip: !os.isMacOS && !os.isAndroid, (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'autoConnect': true, 'locale': lang}, native: FakeNative())) as Harness;
      t.view.physicalSize = Size(width, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
      await t.pump(const Duration(seconds: 1));
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      final fa = lang == 'fa';
      c.read(navProvider.notifier).go(Destination.general);
      await settle();
      final add = find.widgetWithText(SprButton, fa ? 'افزودن این شبکه' : 'Add this network');
      await t.ensureVisible(add);
      await settle();
      await t.tap(add);
      await settle();
      await t.enterText(find.descendant(of: find.byType(SprDialog), matching: find.byType(EditableText)), 'Home');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await settle();
      List<TrustedNetwork> saved() => parseTrusted(c.read(prefsProvider).get(K.trustedNetworks));
      expect([for (final n in saved()) (n.name, n.keys.single)], [('Home', 'a4:91:b1:00:11:22')]);
      await _shot(lang);
      await t.ensureVisible(add);
      await t.tap(add); // it is there already: no question, no second row
      await settle();
      expect(find.byType(SprDialog), findsNothing);
      expect(saved(), hasLength(1));

      final bin = find.byTooltip(fa ? 'حذف' : 'Delete').first;
      await Scrollable.ensureVisible(t.element(bin), alignment: 0.5);
      await settle();
      await t.tap(bin);
      await settle();
      expect(saved(), hasLength(1), reason: 'nothing goes before the answer');
      await t.tap(find.descendant(of: find.byType(SprDialog), matching: find.widgetWithText(SprButton, fa ? 'حذف' : 'Delete')));
      await settle();
      expect(saved(), isEmpty);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });
  }
}
