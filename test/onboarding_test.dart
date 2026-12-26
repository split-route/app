import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart' show SprButton;
import 'package:splitroute/core/widgets/flag_icon.dart';
import 'package:splitroute/domain/builtin_rules.dart';
import 'package:splitroute/features/onboarding/onboarding_page.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/features/upgrade/wait_page.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/store/database.dart';
import 'support/harness.dart';

/// The first-run page: shown until Get started, in both themes and languages without a layout error; what it saves. With `SHOTS=dir`
/// set, each state is also written as a PNG.
Future<Harness> _pump(WidgetTester t, {String theme = 'system', String locale = 'system', Size size = const Size(950, 640)}) async {
  final onError = FlutterError.onError;
  FlutterError.onError = (d) {
    if (!'${d.exception}'.startsWith("Warning: This application's locale")) onError!(d);
  };
  addTearDown(() => FlutterError.onError = onError);
  final h = await t.runAsync(() => harness(prefsValues: {K.onboarded.name: false, 'theme': theme, 'locale': locale})) as Harness;
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(() => t.view.resetPhysicalSize());
  await t.pumpWidget(ProviderScope(
    overrides: h.overrides,
    child: const SplitrouteApp(),
  ));
  await t.pump(const Duration(milliseconds: 1000));
  return h;
}

/// A database call made on the test's clock, which runs the app's own database work too (the sync engine's): one made in real time
/// would wait behind that work for good.
Future<T> _db<T>(WidgetTester t, Future<T> call) async {
  T? value;
  var done = false;
  unawaited(call.then((v) {
    value = v;
    done = true;
  }));
  for (var i = 0; i < 100 && !done; i++) {
    await t.pump(const Duration(milliseconds: 20));
  }
  expect(done, isTrue, reason: 'the database call finished');
  return value as T;
}

Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(milliseconds: 10)); // drift closes its streams on a zero-length timer
}

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
    await inter.load();
    final icons = File('${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev/lucide_icons_flutter-4.0.5/assets/lucide.ttf');
    if (icons.existsSync()) await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  });

  for (final theme in ['light', 'dark']) {
    for (final locale in ['en', 'fa']) {
      for (final size in [const Size(950, 640), const Size(393, 852), const Size(393, 600)]) {
        final name = 'onboarding_${theme}_${locale}_${size.width.toInt()}x${size.height.toInt()}';
        testWidgets(name, (t) async {
          await _pump(t, theme: theme, locale: locale, size: size);
          expect(find.byType(OnboardingPage), findsOneWidget);
          expect(t.takeException(), isNull);
          await _shot(name);
          await _end(t);
        });
      }
    }
  }

  testWidgets('a look applies as it is picked; Get started saves the language and the region in every profile, and opens the app', (t) async {
    // Reduced motion: no theme reveal, whose picture of the screen never finishes under the test clock.
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final h = await _pump(t, size: const Size(950, 760));
    final c = ProviderScope.containerOf(t.element(find.byType(OnboardingPage)));
    await _db(t, h.db.addBuiltinRules('p2')); // the seeded second profile is raw rows: give it what every profile has
    await t.pump();

    await t.tap(find.text('Dark'));
    await t.pump(const Duration(milliseconds: 300));
    expect(c.read(prefsProvider).get(K.theme), 'dark');

    await t.tap(find.byKey(const ValueKey('onboarding-region')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(SprFlagIcon), findsAtLeast(5), reason: 'each country in the menu has its flag');
    await t.tap(find.text('Afghanistan').last);
    await t.pump(const Duration(milliseconds: 300));

    await t.tap(find.text('Get started'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 500));
    final p = c.read(prefsProvider);
    expect(p.get(K.onboarded), isTrue);
    expect(p.get(K.locale), isNot('system'), reason: "the system's language, now the person's choice");
    expect(find.byType(Shell), findsOneWidget);
    final rules = await _db(t, (h.db.select(h.db.rules)..where((r) => r.builtin.equals(BuiltinRule.country.name))).get());
    expect(rules, hasLength(2));
    expect([for (final r in rules) r.url], everyElement(countryRuleSets('af').join('\n')));
    // The download failed (these tests are offline) and waits to try again: a rule turned off ends that.
    await _db(t, h.db.update(h.db.rules).write(const RulesCompanion(enabled: Value(false))));
    await t.pump(const Duration(seconds: 6));
    await _end(t);
  });

  testWidgets('on a computer, the button installs the service first, then it is Get started', (t) async {
    if (!Platform.isMacOS && !Platform.isLinux) return;
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final h = await t.runAsync(() => harness(prefsValues: {K.onboarded.name: false})) as Harness;
    h.service.down = true;
    t.view.physicalSize = const Size(950, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(() => t.view.resetPhysicalSize());
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await t.pump(const Duration(seconds: 2));
    expect(find.widgetWithText(SprButton, 'Get started'), findsNothing, reason: 'no service yet');
    expect(find.byType(SprButton), findsOneWidget, reason: 'the row only says how the service is');
    expect(find.text('Not installed'), findsOneWidget);
    await _shot('onboarding_not_installed');

    await t.tap(find.widgetWithText(SprButton, 'Install service'));
    for (var i = 0; i < 40 && find.text('Installed').evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 250));
    }
    expect(find.text('Installed'), findsOneWidget);
    await t.pump(const Duration(seconds: 2)); // the page over it says it is ready, then goes
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(WaitPage), findsNothing);
    expect(t.widget<SprButton>(find.byType(SprButton)).label, 'Get started');
    expect(t.widget<SprButton>(find.byType(SprButton)).onPressed, isNotNull);
    await _shot('onboarding_installed');
    await _end(t);
  });
}
