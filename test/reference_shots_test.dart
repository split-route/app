// A tool, not a check: `SHOTS=/some/dir flutter test test/reference_shots_test.dart --update-goldens` writes Home and Statistics as they are
// with real data (connected, a day of traffic), at a phone's and a small window's size. Does nothing when SHOTS is not set.
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/domain/usage.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/store/database.dart';

import 'support/fonts.dart';
import 'support/harness.dart';

Future<void> _traffic(AppDatabase db) async {
  final now = DateTime.now();
  for (var i = 0; i < 280; i++) {
    final at = now.subtract(Duration(minutes: i * 5));
    final k = 0.15 + math.pow(math.sin(i / 23) * math.cos(i / 9), 2) * 6;
    await db.into(db.trafficBuckets).insertOnConflictUpdate(TrafficBucketsCompanion(
          bucket: Value(at.millisecondsSinceEpoch ~/ 300000),
          proxyDown: Value((k * 18000000).round()),
          directDown: Value((k * 4000000).round()),
          proxyUp: Value((k * 1500000).round()),
          directUp: Value((k * 600000).round()),
          peakDown: Value((k * 900000).round()),
          peakUp: Value((k * 150000).round()),
        ));
  }
  final slot = now.millisecondsSinceEpoch ~/ 1800000;
  for (final (app, site, server, down, up) in [
    ('/Applications/Safari.app', 'youtube.com', 's1', 1840000000, 42000000),
    ('/Applications/Slack.app', 'slack.com', 's1', 620000000, 118000000),
    ('/Applications/Xcode.app', 'apple.com', usageDirect, 410000000, 9000000),
    ('/Applications/Telegram.app', 'telegram.org', 's2', 96000000, 31000000),
    ('/usr/bin/curl', 'github.com', 's1', 12000000, 800000),
    ('', '', usageDirect, 5000000, 400000),
  ]) {
    await db.into(db.usageRows).insertOnConflictUpdate(UsageRowsCompanion.insert(slot: slot, app: app, site: site, server: server, up: up, down: down));
  }
}

void main() {
  final dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  setUpAll(loadAppFonts);

  for (final (theme, locale) in [('dark', 'en'), ('light', 'en'), ('dark', 'fa')]) {
    for (final size in [const Size(393, 852), const Size(950, 640)]) {
      testWidgets('$theme $locale ${size.width.toInt()}', (t) async {
        final onError = FlutterError.onError;
        FlutterError.onError = (d) {
          if (!'${d.exception}'.startsWith("Warning: This application's locale")) onError!(d);
        };
        addTearDown(() => FlutterError.onError = onError);
        final h = await t.runAsync(() => harness(prefsValues: {'theme': theme, 'locale': locale, 'selectedServer': 's1', 'vpnOn': true, 'killSwitch': true})) as Harness;
        await t.runAsync(() => _traffic(h.db));
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
        Future<void> settle([int n = 25]) async {
          for (var i = 0; i < n; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
            await t.pump(const Duration(milliseconds: 100));
          }
        }

        final name = '${theme}_${locale}_${size.width.toInt()}x${size.height.toInt()}';
        Future<void> shot(String page) => expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/ref_${name}_$page.png'));
        await settle();
        await shot('home_on');
        final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
        c.read(navProvider.notifier).go(Destination.statistics);
        await settle();
        await shot('statistics');
        // The whole page at once.
        t.view.physicalSize = Size(size.width, 1700);
        await settle(10);
        await shot('statistics_all');
        t.view.physicalSize = size;
        c.read(navProvider.notifier).go(Destination.home);
        c.read(connectionProvider.notifier).toggle();
        await settle();
        await shot('home_off');
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(minutes: 1));
      });
    }
  }
}
