import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/features/servers/server_group_panel.dart';
import 'package:splitroute/net/http.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

class _Provider extends OfflineFetcher {
  var up = false;

  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) async =>
      up ? FetchResult(200, utf8.encode('{"outbounds":[{"type":"vless","tag":"New","server":"a.example.com","server_port":443,"uuid":"u"}]}'), const {}) : FetchResult(500, Uint8List(0), const {});
}

void main() {
  testWidgets('a subscription that was updated shows a check for a moment, one that failed does not', (t) async {
    final provider = _Provider();
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'}, fetcher: provider)) as Harness;
    t.view.physicalSize = const Size(1000, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    // Little of the app's own time passes, less than the check stays.
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 30));
      }
    }

    // As many rounds as the update takes: a fixed number was too few on a slow machine.
    Future<void> updated() async {
      for (var i = 0; i < 300 && c.read(serversProvider).updating.contains('nord'); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 30));
      }
      expect(c.read(serversProvider).updating, isEmpty);
      await t.pump();
      await t.pump(const Duration(milliseconds: 30));
    }

    await t.runAsync(() => c.read(secretsProvider).saveSubscriptionUrl('nord', 'https://sub.example/x'));
    c.read(navProvider.notifier).go(Destination.servers);
    await settle();
    final group = find.byWidgetPredicate((w) => w is ServerGroupPanel && w.sub?.id == 'nord');
    final update = find.descendant(of: group, matching: find.byIcon(LucideIcons.refreshCw));
    final check = find.descendant(of: group, matching: find.byIcon(LucideIcons.check));

    await t.tap(update);
    await updated();
    expect((check.evaluate().length, update.evaluate().length), (0, 1));

    provider.up = true;
    await t.tap(update);
    await updated();
    expect((check.evaluate().length, update.evaluate().length), (1, 0));
    await t.pump(const Duration(milliseconds: 1500));
    await t.pump(const Duration(milliseconds: 500));
    expect((check.evaluate().length, update.evaluate().length), (0, 1));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });
}
