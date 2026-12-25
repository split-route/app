import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/licenses.dart';
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/features/settings/licenses_page.dart';
import 'package:splitroute/state/navigation.dart';

import '../support/harness.dart';

void main() {
  test('a package is shown by its short name', () {
    for (final (path, name, owner) in [('github.com/database64128/tfo-go/v2', 'tfo-go', 'database64128'), ('golang.org/x/crypto', 'x/crypto', 'golang.org'), ('go.uber.org/zap/exp', 'zap/exp', 'go.uber.org'), ('Go', 'Go', ''), ('flutter_riverpod', 'flutter_riverpod', '')]) {
      expect(packageName(path), (name: name, owner: owner));
    }
  });

  testWidgets('About opens the licenses, which have the notice, the fonts and the core, and Esc closes them', (t) async {
    registerLicenses();
    final all = (await t.runAsync(() => LicenseRegistry.licenses.toList()))!;
    final names = {for (final e in all) ...e.packages};
    final own = [for (final e in all) if (e.packages.contains('Split Route')) e.paragraphs.map((p) => p.text).join(' ')].join();
    expect(own, allOf(contains('Based on Split Route (https://github.com/split-route)'), contains('TERMS AND CONDITIONS')));
    expect(names, containsAll(['Split Route', 'Inter', 'Vazirmatn', 'Go', 'github.com/sagernet/sing-box']));

    if (Platform.environment['SHOTS'] != null) await (FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())))).load();
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', 'theme': 'dark'})) as Harness;
    t.view.physicalSize = const Size(1000, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> shot(String name) async {
      final dir = Platform.environment['SHOTS'];
      if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
    }

    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await settle();
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.about);
    await settle();
    await shot('about');
    await t.tap(find.text('Licenses'));
    await settle();
    expect(find.byType(LicensesPage), findsOneWidget);
    expect(find.textContaining('DB-IP.com'), findsOneWidget);
    await shot('licenses');
    await t.enterText(find.byType(EditableText), 'SING-BOX');
    await settle();
    await t.tap(find.text('sing-box'));
    await settle();
    expect(find.byType(SprDialog), findsOneWidget);
    await shot('license_text');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle();
    expect(find.byType(SprDialog), findsNothing);
    primaryFocus?.unfocus();
    await settle();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle();
    expect(find.byType(LicensesPage), findsNothing);
    expect(find.text('GPL-3.0-or-later'), findsOneWidget, reason: 'back on About');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });
}
