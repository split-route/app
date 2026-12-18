import 'dart:async';
// A tool, not a check: `SHOTS=/tmp/shots flutter test test/shots_test.dart --update-goldens` writes a PNG of the main screens (connected
// Home, the pages, and a few dialogs) for a look at the app without a window. Does nothing when SHOTS is not set.
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/features/routing/routing_page.dart';
import 'package:splitroute/features/routing/rule_dialogs.dart';
import 'package:splitroute/features/servers/server_dialogs.dart';
import 'package:splitroute/features/servers/server_editor.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/store/database.dart';

import 'support/harness.dart';

void main() {
  final dir = Platform.environment['SHOTS'];
  if (dir == null) return;

  setUpAll(() async {
    final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
    await inter.load();
  });

  for (final theme in ['dark', 'light']) {
    testWidgets('shots $theme', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'theme': theme, 'locale': 'en', 'selectedServer': 's1', 'vpnOn': true, 'killSwitch': true})) as Harness;
      final now = DateTime.now();
      await t.runAsync(() async {
        // A day of traffic for Statistics.
        for (var i = 0; i < 280; i++) {
          final at = now.subtract(Duration(minutes: i * 5));
          final k = (i % 40 < 20 ? 1 : 0) * (1 + (i % 7));
          await h.db.into(h.db.trafficBuckets).insertOnConflictUpdate(TrafficBucketsCompanion(
                bucket: Value(at.millisecondsSinceEpoch ~/ 300000),
                proxyDown: Value(k * 18000000),
                directDown: Value(k * 4000000),
                proxyUp: Value(k * 1500000),
                directUp: Value(k * 600000),
                peakDown: Value(k * 900000),
                peakUp: Value(k * 150000),
              ));
        }
      });
      t.view.physicalSize = const Size(1000, 680);
      t.view.devicePixelRatio = 1;
      await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
      Future<void> settle([int n = 4]) async {
        for (var i = 0; i < n; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
          await t.pump(const Duration(milliseconds: 400));
        }
      }

      Future<void> shot(String name) => expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/${theme}_$name.png'));
      await settle(8);
      final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
      await shot('home');
      for (final d in [Destination.servers, Destination.routing, Destination.statistics, Destination.general, Destination.advanced, Destination.about]) {
        c.read(navProvider.notifier).go(d);
        await settle();
        await shot(d.name);
      }
      Future<void> dialog(String name, Future<void> Function(BuildContext) open) async {
        c.read(navProvider.notifier).go(Destination.servers);
        await settle(2);
        unawaited(open(t.element(find.byType(Shell))));
        await settle(3);
        await shot(name);
        Navigator.of(t.element(find.byType(Shell)), rootNavigator: true).pop();
        await settle(2);
      }

      // A dropdown, open: the default route's server menu (headers, flags, a search field).
      c.read(navProvider.notifier).go(Destination.routing);
      await settle();
      await t.ensureVisible(find.byType(RuleActionMenu).last);
      await settle(1);
      await t.tap(find.byType(RuleActionMenu).last);
      await settle(2);
      await shot('menu');
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(2);

      await dialog('add_server', showAddManually);
      await dialog('add_rule', showAddRule);
      await dialog('edit_server', (ctx) => showEditServer(ctx, c.read(serversProvider).servers.first));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(milliseconds: 10));
    });
  }
}
