import 'dart:async';

import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/domain/builtin_rules.dart';
import 'package:splitroute/native/installed_apps.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/store/database.dart';

import '../support/harness.dart';

void main() {
  testWidgets('the apps rule lists the installed apps; a ticked one is saved, and the rule turns on', (t) async {
    if (!BuiltinRule.apps.offered) return;
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final h = await t.runAsync(harness) as Harness;
    t.view.physicalSize = const Size(1100, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(() => t.view.resetPhysicalSize());
    await t.pumpWidget(ProviderScope(
      overrides: [
        ...h.overrides,
        installedAppsProvider.overrideWith((ref) async => const [InstalledApp('/Applications/Bank.app', 'Bank', null), InstalledApp('/Applications/Game.app', 'Game', null)]),
      ],
      child: const SplitrouteApp(),
    ));
    await t.pump(const Duration(seconds: 1));
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.routing);
    await t.pump(const Duration(seconds: 1));

    expect(find.textContaining('No apps selected', findRichText: true), findsOneWidget);
    // A tap turns a rule on or off: its editor is in its menu.
    await t.tap(find.text('Bypass apps'), buttons: kSecondaryButton);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Edit').last);
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Bank'), findsOneWidget);
    expect(find.text('No apps chosen'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, 'ga');
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Bank'), findsNothing);
    await t.tap(find.text('Game'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('1 app chosen'), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.pump(const Duration(seconds: 1));

    Rule? saved;
    unawaited((h.db.select(h.db.rules)..where((r) => r.builtin.equals('apps'))).getSingle().then((r) => saved = r));
    for (var i = 0; i < 100 && saved == null; i++) {
      await t.pump(const Duration(milliseconds: 20));
    }
    expect(appsOf(saved!.spec), ['/Applications/Game.app']);
    expect(saved!.enabled, isTrue);
    expect(find.textContaining('1 App', findRichText: true), findsOneWidget, reason: 'the row says how many apps it has');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
