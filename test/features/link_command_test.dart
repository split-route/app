import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/theme/theme.dart';
import 'package:splitroute/domain/deep_link.dart';
import 'package:splitroute/features/settings/links_section.dart';
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/deep_links.dart';

import '../support/harness.dart';

void main() {
  testWidgets('a link connects at once, and disconnects only when the person agrees', (t) async {
    final native = FakeNative();
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', 'selectedServer': 's1'}, native: native)) as Harness;
    t.view.physicalSize = const Size(1000, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    Future<void> settle() async {
      for (var i = 0; i < 30; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    void open(String link) => c.read(linkCommandProvider.notifier).set(parseCommandLink(link)!);

    await settle();
    open('splitroute://connect');
    await settle();
    expect(c.read(connectionProvider).phase, Phase.on);
    expect(native.windowShown, 0, reason: 'nothing to ask');

    open('splitroute://disconnect');
    open('splitroute://disconnect');
    await settle();
    expect(find.text('Turn the connection off?'), findsOneWidget, reason: 'one question, however many links');
    expect(native.windowShown, 1);
    await t.tap(find.text('Cancel'));
    await settle();
    expect(c.read(connectionProvider).phase, Phase.on);

    open('splitroute://disconnect');
    await settle();
    await t.tap(find.text('Disconnect').last);
    await settle();
    expect(c.read(connectionProvider).phase, Phase.off);
    final shown = native.windowShown;
    open('splitroute://open');
    await settle();
    expect(native.windowShown, shown + 1);
    expect(c.read(connectionProvider).phase, Phase.off, reason: 'it only shows the app');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });

  testWidgets('the list of links fits a phone, and every command in it is one the app knows', (t) async {
    t.view.physicalSize = const Size(393, 852);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final copied = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
      return null;
    });
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.dark),
      localizationsDelegates: AppL10n.localizationsDelegates,
      supportedLocales: AppL10n.supportedLocales,
      home: const Scaffold(body: LinksSection()),
    ));
    await t.tap(find.text('Show'));
    await t.pumpAndSettle();
    final links = t.widgetList<Text>(find.textContaining('splitroute://')).map((w) => w.data!).toList();
    expect(links, hasLength(AppAction.values.length + 1));
    for (final link in links.where((x) => !x.contains('servers/import'))) {
      expect(parseCommandLink(link.replaceAll('{name}', 'x')), isNotNull, reason: link);
    }
    await t.tap(find.text('Copy').first);
    await t.pump();
    expect(copied, ['splitroute://open']);
    expect(t.takeException(), isNull);
    await t.pump(const Duration(seconds: 10)); // the toast goes
    await t.pumpAndSettle();
  });
}
