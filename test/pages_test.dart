import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/responsive.dart' show kCardRowMin, kCompactMax, kMediumMax;
import 'package:splitroute/core/widgets/basics.dart' show SprFigure, SprSwitch;
import 'package:splitroute/core/widgets/controls.dart' show SprSearchField;
import 'package:splitroute/domain/snapshot_builder.dart' show killAlwaysRev;
import 'package:splitroute/features/home/home_widgets.dart' show NavTile, SpeedCard;
import 'package:splitroute/features/servers/add_flow.dart' show canScanQr;
import 'package:splitroute/features/settings/advanced_page.dart';
import 'package:splitroute/features/settings/general_page.dart';
import 'package:splitroute/features/settings/kill_switch_section.dart' show KillSwitchSection;
import 'package:splitroute/features/settings/proxy_section.dart' show ConnectionModeDialog;
import 'package:splitroute/features/settings/settings_tabs.dart';
import 'package:splitroute/features/shell/bottom_nav.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/features/statistics/statistics_page.dart';
import 'package:splitroute/models/models.dart' show StatBucket, StatsRange;
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart' show D, K, prefsProvider;
import 'support/fonts.dart';
import 'support/harness.dart';

/// Every page renders in both themes and both languages without a layout error, at the window's default and smallest sizes.
/// With `SHOTS=dir` set, each state is also written as a PNG (for a look at the screens without a window).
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
  setUpAll(loadAppFonts);

  for (final theme in ['light', 'dark']) {
    for (final locale in ['en', 'fa']) {
      // The desktop default, a narrow window (icon rail), and a phone's width at its tallest and at a short window.
      for (final size in [const Size(950, 640), const Size(kMediumMax, 640), const Size(kCardRowMin + 148, 560), const Size(393, 852), const Size(393, 520)]) {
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

  testWidgets("a phone has Settings in its bottom bar, with a swipe between its tabs; Statistics opens from More's first card", (t) async {
    final c = await _pump(t, size: const Size(393, 852));
    addTearDown(() => t.view.resetPhysicalSize());
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    final bar = find.byType(BottomNav);
    expect(find.descendant(of: bar, matching: find.bySemanticsLabel('Statistics')), findsNothing);
    await t.tap(find.descendant(of: bar, matching: find.byIcon(LucideIcons.settings)));
    await settle();
    expect(find.byType(GeneralPage), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);

    // A swipe over the tabs' content changes the tab, not the page of the bar.
    await t.dragFrom(const Offset(300, 500), const Offset(-250, 0));
    await settle();
    expect(find.byType(AdvancedPage), findsOneWidget);
    expect(find.byType(GeneralPage), findsNothing);
    expect(c.read(navProvider).page, Destination.advanced);
    expect(find.descendant(of: bar, matching: find.text('Settings')), findsOneWidget);

    await t.tap(find.descendant(of: bar, matching: find.byIcon(LucideIcons.layoutGrid)));
    await settle();
    expect(find.byType(SettingsScreen), findsNothing);
    await t.tap(find.text("Today's usage"));
    await settle();
    expect(find.byType(StatisticsPage), findsOneWidget);
    expect(t.getCenter(find.text('Statistics').last).dx, closeTo(393 / 2, 1), reason: 'one button on its left, two on its right');
    // What is drawn of an icon starts at the content's edge, 16 in: a chevron has 8 of its 24 empty at each side, the dots 2.
    expect(t.getRect(find.byIcon(LucideIcons.chevronLeft).last).left + 8, 16);
    expect(393 - t.getRect(find.byIcon(LucideIcons.ellipsis).last).right + 2, 16);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle();
    expect(find.byType(StatisticsPage), findsNothing);
    expect(c.read(navProvider).page, Destination.more);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
  });

  testWidgets('a phone-wide Home has only the app\'s name in its header, centered; adding servers is on the Servers page', (t) async {
    final c = await _pump(t, size: const Size(393, 852));
    addTearDown(() => t.view.resetPhysicalSize());
    for (final tip in ['Add servers', 'Scan QR code', 'QR code from an image', 'Settings']) {
      expect(find.byTooltip(tip), findsNothing, reason: tip);
    }
    final icon = t.getRect(find.byWidgetPredicate((w) => w is Image && w.width == 32)), name = t.getRect(find.text('Split Route'));
    expect((icon.left + name.right) / 2, closeTo(393 / 2, 1));
    c.read(navProvider.notifier).go(Destination.servers);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byTooltip('Add servers'), findsOneWidget);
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
    // Each axis is labeled up to a line at or above its highest value, one line per label.
    final traffic = t.widget<BarChart>(chart).data, speed = t.widget<LineChart>(find.byType(LineChart)).data;
    final tops = [
      (chart, traffic.maxY, traffic.gridData.horizontalInterval!, [for (final g in traffic.barGroups) g.barRods.first.toY]),
      (find.byType(LineChart), speed.maxY, speed.gridData.horizontalInterval!, [for (final b in speed.lineBarsData) for (final s in b.spots) s.y]),
    ];
    for (final (chart, top, step, values) in tops) {
      expect(values.every((v) => v <= top + 1e-6), isTrue);
      final labels = find.descendant(of: chart, matching: find.textContaining(RegExp(r'^[\d.]+ (bps|Kbps|Mbps|Gbps|B|KB|MB|GB)$')));
      expect(labels, findsNWidgets((top / step).round() + 1), reason: 'the top line is labeled too');
      for (final e in labels.evaluate()) {
        expect((e.widget as Text).data, isNot(matches(r'\.\d*0 ')));
        final p = t.renderObject<RenderParagraph>(find.descendant(of: find.byWidget(e.widget), matching: find.byType(RichText)));
        expect(p.getMaxIntrinsicWidth(double.infinity), lessThanOrEqualTo(p.size.width + 0.5), reason: 'not cut');
      }
      // The labels' column is no wider than they are, and the first time label stays within the chart.
      final area = t.getRect(chart);
      expect(area.right - labels.evaluate().map((e) => t.getRect(find.byWidget(e.widget)).right).reduce(math.max), inInclusiveRange(0, 1.5));
      final times = find.descendant(of: chart, matching: find.textContaining(RegExp(r'^\d\d:\d\d$')));
      expect(times.evaluate().map((e) => t.getRect(find.byWidget(e.widget)).left).reduce(math.min), greaterThanOrEqualTo(area.left));
    }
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
    final share = (box.width - 68) / 24;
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
    await mouse.moveTo(Offset(speedBox.left + (speedBox.width - 68) * 5 / 23, speedBox.top + 60));
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    expect(dot(2, 5).radius, allOf(greaterThan(3), lessThan(4.5)), reason: 'on its way');
    expect(dot(2, 4).radius, 3, reason: 'it appears where the pointer is, and does not come from another slot');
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
      final plot = line.width - speed.titlesData.rightTitles.sideTitles.reservedSize;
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

  testWidgets('the three totals share a row while their titles fit, then the peak goes under the other two', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', 'theme': 'dark'})) as Harness;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.view.physicalSize = const Size(kCardRowMin + 148, 640);
    final now = DateTime.now();
    final day = [
      StatBucket(start: now.subtract(const Duration(hours: 1)), end: now, proxyDown: 883 << 20, directDown: 487 << 20, proxyUp: 579 << 20, directUp: 261 << 20, avgDown: 1000, peakDown: 5725000, avgUp: 500, peakUp: 5112500),
    ];
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides, statsRowsProvider.overrideWith((_, _) async => const []), statsProvider.overrideWith((_, _) => day)], child: const SplitrouteApp()));
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.statistics);
    await settle();
    double top(String s) => t.getTopLeft(find.text(s)).dy;
    expect([top('Total upload'), top('Peak speed')], everyElement(top('Total download')));
    expect(t.getSize(find.text('Total download')).width, greaterThanOrEqualTo(t.renderObject<RenderParagraph>(find.text('Total download')).getMaxIntrinsicWidth(double.infinity)), reason: 'not cut');
    expect(find.byWidgetPredicate((w) => w is SprFigure && w.value == '45.8 Mbps'), findsOneWidget);
    expect(t.takeException(), isNull);
    final dir = Platform.environment['SHOTS'];
    if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/stat_small.png')));
    t.view.physicalSize = const Size(kMediumMax, 640); // the smallest with the full sidebar
    await settle();
    expect(top('Total upload'), top('Total download'));
    t.view.physicalSize = const Size(kCompactMax, 640);
    await settle();
    // "Download" is the name of the peak's figure too.
    double first(String s) => t.getTopLeft(find.text(s).first).dy;
    expect(first('Upload'), first('Download'));
    expect(top('Peak speed'), greaterThan(first('Download')));
    for (final s in ['Download', 'Upload']) {
      expect(t.getSize(find.text(s).first).width, greaterThanOrEqualTo(t.renderObject<RenderParagraph>(find.text(s).first).getMaxIntrinsicWidth(double.infinity)), reason: 'not cut');
    }
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  for (final locale in ['en', 'fa']) {
    testWidgets('The mode and WARP stay beside the speeds down to a small window ($locale)', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': locale, 'theme': 'dark', 'selectedServer': 's1', 'vpnOn': true})) as Harness;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      t.view.physicalSize = const Size(kCardRowMin + 148, 640);
      await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
      Future<void> settle() async {
        for (var i = 0; i < 25; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      Rect tile(int i) => t.getRect(find.byType(NavTile).at(i));
      Rect speed() => t.getRect(find.byType(SpeedCard).last);
      expect(tile(0).left, tile(1).left);
      expect((tile(0).top, tile(1).bottom), (speed().top, speed().bottom));
      expect(t.takeException(), isNull);
      final dir = Platform.environment['SHOTS'];
      if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/home_small_$locale.png')));

      t.view.physicalSize = const Size(kCompactMax, 640);
      await settle();
      expect(tile(0).top, greaterThan(speed().bottom));
      expect(t.takeException(), isNull);
      if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/home_phone_$locale.png')));

      h.service.apiRev = killAlwaysRev;
      // The first tile changes the mode and shares; the second has the kill switch.
      t.view.physicalSize = const Size(1000, 900);
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      final prefs = c.read(prefsProvider.notifier);
      await t.runAsync(() async {
        await prefs.set(K.killSwitch, true);
        await prefs.set(K.killSwitchAlways, true);
      });
      await settle();
      final fa = locale == 'fa';
      await t.tap(find.widgetWithText(NavTile, fa ? 'همیشه' : 'Always'));
      await settle();
      if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/kill_$locale.png')));
      expect(h.service.applied!.killSwitchAlways, isTrue);
      final kill = find.descendant(of: find.byType(KillSwitchSection), matching: find.byType(SprSwitch)).first;
      await t.tap(kill);
      await settle();
      expect(c.read(prefsProvider).get(K.killSwitch), isTrue, reason: 'turning it off asks first');
      await t.tap(find.text(fa ? 'انصراف' : 'Cancel').last);
      await settle();
      await t.tap(find.text(fa ? 'بستن' : 'Close').last);
      await settle();
      await t.tap(find.byType(NavTile).first);
      await settle();
      if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/mode_tun_$locale.png')));
      final proxyTab = find.descendant(of: find.byType(ConnectionModeDialog), matching: find.text(fa ? 'حالت پروکسی' : 'Proxy mode'));
      await t.tap(proxyTab);
      await settle();
      expect(c.read(prefsProvider).get(D.proxyMode), isFalse, reason: 'the kill switch holds: asked first');
      await t.tap(find.text(fa ? 'تغییر' : 'Switch').last);
      await settle();
      expect(c.read(prefsProvider).get(D.proxyMode), isTrue);
      await t.tap(find.descendant(of: find.byType(ConnectionModeDialog), matching: find.byType(SprSwitch)).first);
      await settle();
      final p = h.service.applied!.proxy;
      expect(find.text('splitroute'), findsOneWidget);
      expect([p.port, p.httpPort, p.lan, p.tun, p.pass.isNotEmpty], [7890, 7891, true, false, true]);
      if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/mode_proxy_$locale.png')));
      // The password is shown on request, and one of the person's own reaches the service.
      expect(find.text(p.pass), findsNothing);
      await t.ensureVisible(find.byTooltip(fa ? 'نمایش گذرواژه' : 'Show password'));
      await t.tap(find.byTooltip(fa ? 'نمایش گذرواژه' : 'Show password'));
      await settle();
      expect(find.text(p.pass), findsOneWidget);
      if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/mode_password_$locale.png')));
      await t.tap(find.byTooltip(fa ? 'ویرایش' : 'Edit').last);
      await settle();
      await t.enterText(find.byType(EditableText).last, 'my-own-pass');
      await t.runAsync(() async {
        await t.tap(find.text(fa ? 'ذخیره' : 'Save').last);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await settle();
      expect(find.text('my-own-pass'), findsOneWidget);
      expect(h.service.applied!.proxy.pass, 'my-own-pass');
      await t.tap(find.text(fa ? 'بستن' : 'Close'));
      await settle();
      expect(find.widgetWithText(NavTile, fa ? 'اشتراکی' : 'Shared'), findsOneWidget);
      expect(t.takeException(), isNull);
      if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/home_shared_$locale.png')));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });
  }
}

Object? tester(WidgetTester t) => t.takeException();
