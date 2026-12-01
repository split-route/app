import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/state/app_state.dart';
import 'support/harness.dart';

/// Every page renders in both themes and both languages without a layout error, at the window's default and smallest sizes.
/// With `SHOTS=dir` set, each state is also written as a PNG (for a look at the screens without a window).
Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
  await inter.load();
}

Future<ProviderContainer> _pump(WidgetTester t, {String theme = 'light', String locale = 'en', Size size = const Size(950, 640)}) async {
  // Flutter's debug warning that it has no Cupertino strings for Persian is not an error of ours: the app uses no Cupertino widget,
  // and flutter_localizations has none for `fa` to install.
  final onError = FlutterError.onError;
  FlutterError.onError = (d) {
    if (!'${d.exception}'.startsWith("Warning: This application's locale")) { if (Platform.environment.containsKey('DBGERR')) FlutterError.dumpErrorToConsole(d); onError!(d); }
  };
  addTearDown(() => FlutterError.onError = onError);
  final h = await t.runAsync(() => harness(prefsValues: {'theme': theme, 'locale': locale, 'selectedServer': 's1'})) as Harness;
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
  await t.pump(const Duration(milliseconds: 400));
  return ProviderScope.containerOf(t.element(find.byType(Shell)));
}

Future<void> _shot(WidgetTester t, String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

Future<void> _go(WidgetTester t, ProviderContainer c, Destination d) async {
  c.read(navProvider.notifier).go(d);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  setUpAll(_loadFonts);

  for (final theme in ['light', 'dark']) {
    for (final locale in ['en', 'fa']) {
      // The desktop default, a narrow window (icon rail), and a phone's width at its tallest and at a short window.
      for (final size in [const Size(950, 640), const Size(760, 560), const Size(393, 852), const Size(393, 520)]) {
        testWidgets('every page: $theme $locale ${size.width.toInt()}x${size.height.toInt()}', (t) async {
          final c = await _pump(t, theme: theme, locale: locale, size: size);
          addTearDown(() => t.view.resetPhysicalSize());
          for (final d in Destination.values) {
            await _go(t, c, d);
            expect(tester(t), isNull, reason: d.name);
            await _shot(t, '${theme}_${locale}_${size.width.toInt()}x${size.height.toInt()}_${d.name}');
          }
          await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10)); // drift closes its streams on a zero-length timer
        });
      }
    }
  }

  testWidgets('connected home, servers tested', (t) async {
    final c = await _pump(t, theme: 'dark');
    addTearDown(() => t.view.resetPhysicalSize());
    c.read(connectionProvider.notifier).toggle();
    await t.pump(const Duration(seconds: 2));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await _shot(t, 'dark_en_connected_home');
    await _go(t, c, Destination.servers);
    c.read(serversProvider.notifier).test(all: true);
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _shot(t, 'dark_en_connected_servers');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10)); // drift closes its streams on a zero-length timer
  });
}

Object? tester(WidgetTester t) => t.takeException();
