import 'dart:async';
import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/controls.dart' show SprSearchField;
import 'package:splitroute/features/servers/add_flow.dart' show canScanQr;
import 'package:splitroute/features/settings/advanced_page.dart';
import 'package:splitroute/features/settings/general_page.dart';
import 'package:splitroute/features/settings/settings_tabs.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/models/models.dart' show StatBucket, StatsRange;
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart' show K, prefsProvider;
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

  testWidgets('a phone opens Settings from More as a page of its own; a swipe changes its tab, and back closes it', (t) async {
    final c = await _pump(t, size: const Size(393, 852));
    addTearDown(() => t.view.resetPhysicalSize());
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    c.read(navProvider.notifier).go(Destination.more);
    await settle();
    await t.tap(find.byTooltip('Settings'));
    await settle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(c.read(navProvider).page, Destination.more, reason: 'the page under it stays');

    // A swipe toward the start, away from the screen's edge, shows the next tab.
    expect(find.byType(AdvancedPage), findsNothing);
    await t.dragFrom(const Offset(300, 500), const Offset(-250, 0));
    await settle();
    expect(find.byType(AdvancedPage), findsOneWidget);
    expect(find.byType(GeneralPage), findsNothing);

    await t.tap(find.byTooltip('Back'));
    await settle();
    expect(find.byType(SettingsScreen), findsNothing);

    // The system's back (Android) closes it too.
    await t.tap(find.byTooltip('Settings'));
    await settle();
    await t.binding.handlePopRoute();
    await settle();
    expect(find.byType(SettingsScreen), findsNothing);

    // A drag from the screen's edge is the system's (iOS's swipe back): the tabs do not take it.
    await t.tap(find.byTooltip('Settings'));
    await settle();
    await t.dragFrom(const Offset(390, 500), const Offset(-250, 0));
    await settle();
    expect(find.byType(GeneralPage), findsOneWidget);
    expect(find.byType(AdvancedPage), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
  });

  testWidgets('a phone-wide Home has Add on the right and on the left the QR scan where the device has a camera (a Mac), else Settings', (t) async {
    await _pump(t, size: const Size(393, 852));
    addTearDown(() => t.view.resetPhysicalSize());
    final left = find.byTooltip(canScanQr ? 'Scan QR code' : 'Settings'), add = find.byTooltip('Add servers');
    expect(left, findsOneWidget);
    expect(find.byTooltip('QR code from an image'), findsNothing);
    expect(t.getCenter(left).dx, lessThan(t.getCenter(add).dx));
    if (!canScanQr) {
      await t.tap(left);
      await t.pump(); // the page's first frame is offstage
      await t.pump(const Duration(milliseconds: 400));
      expect(find.byType(SettingsScreen), findsOneWidget);
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10)); // drift closes its streams on a zero-length timer
  });

  testWidgets('a phone-wide Servers page has QR scan on the left of its header (on these tests\' Mac), Add on the right, and Latency test in the search row', (t) async {
    final c = await _pump(t, size: const Size(393, 852));
    addTearDown(() => t.view.resetPhysicalSize());
    await _go(t, c, Destination.servers);
    final test = find.byTooltip('Latency test').first, add = find.byTooltip('Add servers'), search = find.byType(SprSearchField);
    expect(t.getCenter(test).dy, closeTo(t.getCenter(search).dy, 1), reason: 'beside the search');
    if (canScanQr) {
      final qr = find.byTooltip('Scan QR code');
      expect(t.getCenter(qr).dx, lessThan(t.getCenter(add).dx));
      expect(t.getCenter(qr).dy, closeTo(t.getCenter(add).dy, 1), reason: 'both in the header');
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10)); // drift closes its streams on a zero-length timer
  });

  testWidgets("a chart's tooltip fades in over the slot under the pointer and out when it leaves", (t) async {
    // A day of traffic in every slot, so the chart has a column under the pointer wherever it is.
    final now = DateTime.now();
    final buckets = [
      for (var i = 0; i < 24; i++)
        StatBucket(
          start: now.subtract(Duration(hours: 24 - i)),
          end: now.subtract(Duration(hours: 23 - i)),
          proxyDown: 4 << 20, directDown: 1 << 20, proxyUp: 1 << 20, directUp: 1 << 19,
          avgDown: 1000, peakDown: 4000, avgUp: 500, peakUp: 2000,
        ),
    ];
    final h = await t.runAsync(harness) as Harness;
    t.view.physicalSize = const Size(950, 1400); // tall: the charts are below the totals, and a scrolled-off chart is not built
    t.view.devicePixelRatio = 1;
    addTearDown(() => t.view.resetPhysicalSize());
    await t.pumpWidget(ProviderScope(
      overrides: [
        ...h.overrides,
        statsRowsProvider.overrideWith((_, _) async => const []),
        // A week has fewer slots than a day: the slot last touched may be past its end.
        statsProvider.overrideWith((_, range) => range == StatsRange.today ? buckets : buckets.sublist(0, 7)),
      ],
      child: const SplitrouteApp(),
    ));
    await t.pump(const Duration(milliseconds: 400));
    final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
    await _go(t, c, Destination.statistics);
    await t.pump(const Duration(seconds: 1)); // the columns rise
    final chart = find.byType(BarChart);
    expect(chart, findsOneWidget);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    final box = t.getRect(chart);
    // Across the chart's columns, until one answers.
    double opacity() => t.widgetList<AnimatedOpacity>(find.descendant(of: find.byType(Stack), matching: find.byType(AnimatedOpacity))).firstOrNull?.opacity ?? 0;
    for (var x = box.left + 10; x < box.right - 60 && opacity() == 0; x += 6) {
      await mouse.moveTo(Offset(x, box.bottom - 40));
      await t.pump();
    }
    expect(opacity(), 1, reason: 'shown over a column');
    // Above a bar's top, and between two bars, the slot still answers: a line, the tooltip, and the other bars dimmed.
    double alphaOf(int i) => t.widget<BarChart>(chart).data.barGroups[i].barRods.first.rodStackItems.first.color!.a;
    final share = (box.width - 56) / 24;
    for (final dx in [5.5, 5.95]) {
      await mouse.moveTo(Offset(box.left + share * dx, box.top + 4));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(opacity(), 1, reason: 'shown at $dx, above the bars');
      expect([alphaOf(5), alphaOf(6)], [1, closeTo(0.45, 0.01)], reason: 'the slot at $dx');
    }
    await t.pump(const Duration(milliseconds: 500));
    await _shot(t, 'traffic_hover');
    // The speed chart: the slot's four points stand out in their own colors, growing over time, and the rest steps back.
    final speedBox = t.getRect(find.byType(LineChart));
    FlDotCirclePainter dot(int bar, int slot) {
      final b = t.widget<LineChart>(find.byType(LineChart)).data.lineBarsData[bar];
      return b.dotData.getDotPainter(b.spots[slot], 0, b, slot) as FlDotCirclePainter;
    }
    expect([dot(2, 5).radius, dot(2, 5).color.a], [3, 1], reason: 'at rest');
    await mouse.moveTo(Offset(speedBox.left + (speedBox.width - 56) * 5 / 23, speedBox.top + 60));
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    expect(dot(2, 5).radius, allOf(greaterThan(3), lessThan(4.5)), reason: 'on its way');
    await t.pump(const Duration(milliseconds: 300));
    expect([for (var b = 0; b < 4; b++) dot(b, 5).radius], everyElement(4.5));
    expect([dot(2, 5).color, dot(3, 5).color], [dot(0, 5).color, dot(1, 5).color], reason: 'a peak has the color of its average');
    await _shot(t, 'speed_focus');
    expect([dot(2, 9).radius, dot(2, 9).color.a], [3, closeTo(0.45, 0.01)], reason: 'another slot');
    // The tooltip is beside the line, whichever side has room, and never leaves the chart.
    final line = t.getRect(find.byType(LineChart));
    for (final (at, right) in [(0.02, true), (0.4, true), (0.88, false)]) {
      await mouse.moveTo(Offset(line.left + line.width * at, line.bottom - 60));
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      final plot = line.width - 56;
      final x = line.left + plot * (line.width * at / plot * 23).round() / 23;
      final tip = t.getRect(find.ancestor(of: find.textContaining('avg', findRichText: true).last, matching: find.byType(Container)).first);
      expect(right ? tip.left - x : x - tip.right, closeTo(12, 0.5), reason: 'at $at');
      expect(tip.left >= line.left && tip.right <= line.right && tip.top >= line.top && tip.bottom <= line.bottom, isTrue, reason: 'inside at $at');
      await _shot(t, 'speed_hover_$at');
    }
    await mouse.moveTo(Offset(box.left - 200, box.top - 200));
    await t.pump();
    expect(opacity(), 0, reason: 'fading out once the pointer leaves');
    // A late hour touched, then a range with fewer slots: the fading tooltip's slot is past the new data's end.
    for (var x = box.right - 60; x > box.left + box.width / 2 && opacity() == 0; x -= 4) {
      await mouse.moveTo(Offset(x, box.bottom - 40));
      await t.pump();
    }
    expect(opacity(), 1, reason: 'shown over a late column');
    await mouse.moveTo(Offset(box.left - 200, box.top - 200));
    await t.pump();
    await t.runAsync(() => c.read(prefsProvider.notifier).set(K.statsRange, StatsRange.week.name));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(t.takeException(), isNull, reason: 'a range with fewer slots after a late one was touched');
    expect(t.widget<BarChart>(find.byType(BarChart)).data.barGroups, hasLength(7), reason: 'the week shown');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10)); // drift closes its streams on a zero-length timer
  });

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
    unawaited(c.read(serversProvider.notifier).test(all: true));
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _shot(t, 'dark_en_connected_servers');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10)); // drift closes its streams on a zero-length timer
  });
}

Object? tester(WidgetTester t) => t.takeException();
