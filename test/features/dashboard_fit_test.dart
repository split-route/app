// Home and Statistics at every size and text scale the app is used at: nothing overflows, no control is lost, and what is on Home stays
// where it is when the connection changes. `SHOTS=/some/dir` with `--update-goldens` also draws them.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/features/home/home_widgets.dart';
import 'package:splitroute/features/statistics/statistics_page.dart' show smoothLine;
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';

import '../support/fonts.dart';
import '../support/harness.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<ProviderContainer> open(WidgetTester t, String locale, Size size, {bool data = true}) async {
    final onError = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!'${d.exception}'.startsWith("Warning: This application's locale")) onError!(d);
    };
    addTearDown(() => FlutterError.onError = onError);
    final h = await t.runAsync(() => harness(prefsValues: {'theme': 'dark', 'locale': locale, 'selectedServer': 's1', 'vpnOn': true, 'killSwitch': true})) as Harness;
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final now = DateTime.now();
    final day = [
      for (var i = 0; i < 24; i++)
        StatBucket(start: now.subtract(Duration(hours: 24 - i)), end: now.subtract(Duration(hours: 23 - i)), proxyDown: i << 28, directDown: i << 26, proxyUp: i << 24, directUp: i << 23, avgDown: 1000, peakDown: 572500 * i, avgUp: 500, peakUp: 51125 * i),
    ];
    await t.pumpWidget(ProviderScope(
      overrides: [...h.overrides, statsRowsProvider.overrideWith((_, _) async => const []), statsProvider.overrideWith((_, _) => data ? day : const [])],
      child: const SplitrouteApp(),
    ));
    return ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
  }

  Future<void> settle(WidgetTester t, [int n = 12]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  }

  for (final locale in ['en', 'fa']) {
    testWidgets('they fit at every size ($locale)', (t) async {
      final c = await open(t, locale, const Size(393, 852));
      await settle(t);
      for (final page in [Destination.home, Destination.statistics]) {
        c.read(navProvider.notifier).go(page);
        for (final (size, scale) in [
          (const Size(360, 740), 1.0),
          (const Size(393, 852), 1.0),
          (const Size(393, 852), 1.3),
          (const Size(393, 852), 2.0),
          (const Size(852, 393), 1.0),
          (const Size(800, 1280), 1.0),
          (const Size(950, 640), 1.0),
          (const Size(950, 640), 1.3),
          (const Size(1280, 800), 1.0),
          (const Size(1600, 1000), 1.0),
        ]) {
          t.view.physicalSize = size;
          t.platformDispatcher.textScaleFactorTestValue = scale;
          await settle(t, 6);
          expect(t.takeException(), isNull, reason: '${page.name} $size at $scale');
          if (Platform.environment['SHOTS'] case final dir?) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/fit_${locale}_${page.name}_${size.width.toInt()}x${size.height.toInt()}_$scale.png'));
          if (page == Destination.home) {
            expect(find.byType(PowerButton), findsOneWidget);
            expect(find.byType(NavTile), findsNWidgets(2));
          }
        }
      }
      await end(t);
    });
  }

  for (final size in [const Size(393, 852), const Size(950, 640)]) {
    testWidgets('nothing on Home moves when the connection goes (${size.width.toInt()})', (t) async {
      final c = await open(t, 'en', size);
      await settle(t, 25);
      List<Rect> places() => [
            for (final f in [find.byType(PowerButton), find.byType(SpeedCard), find.byType(NavTile), find.byType(DetailRow)])
              for (final e in f.evaluate()) t.getRect(find.byWidget(e.widget)),
          ];
      expect(c.read(connectionProvider).phase, Phase.on);
      final on = places();
      c.read(connectionProvider.notifier).toggle();
      await settle(t, 25);
      expect(c.read(connectionProvider).phase, Phase.off);
      expect(places(), on);
      await end(t);
    });
  }

  test('a smooth line goes through every value and never past its neighbors', () {
    const ys = [40.0, 2.0, 1.0, 0.0, 60.0, 15.0, 15.0, 60.0];
    final points = [for (final (i, y) in ys.indexed) Offset(i * 10, y)];
    final metric = smoothLine(points).computeMetrics().single;
    final line = [for (var d = 0.0; d < metric.length; d += 0.05) metric.getTangentForOffset(d)!.position];
    for (final p in points) {
      expect(line.map((q) => (q - p).distance).reduce(math.min), lessThan(0.1), reason: '$p');
    }
    for (final q in line) {
      final i = (q.dx / 10).floor().clamp(0, ys.length - 2);
      expect(q.dy, inInclusiveRange(math.min(ys[i], ys[i + 1]) - 0.01, math.max(ys[i], ys[i + 1]) + 0.01), reason: '$q');
    }
  });

  testWidgets('Statistics with nothing recorded says so', (t) async {
    final c = await open(t, 'en', const Size(393, 852), data: false);
    await settle(t);
    c.read(navProvider.notifier).go(Destination.statistics);
    await settle(t);
    expect(find.byType(SprEmptyState), findsOneWidget);
    expect(t.takeException(), isNull);
    await end(t);
  });
}
