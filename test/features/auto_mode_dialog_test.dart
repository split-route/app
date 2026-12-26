import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/theme/theme.dart';
import 'package:splitroute/core/widgets/basics.dart' show SprRowHighlight;
import 'package:splitroute/core/widgets/flag_icon.dart';
import 'package:splitroute/features/servers/auto_select.dart';
import 'package:splitroute/features/servers/server_row.dart' show PingChip;
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

/// With SHOTS=/some/dir and --update-goldens, what is on screen is saved there as NAME.png, for a look at it.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

void main() {
  setUpAll(() async => (FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())))).load());

  late Harness h;
  late ProviderContainer c;

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester t) async {
    h = await t.runAsync(() => harness(prefsValues: {'selectedServer': 's1', 'vpnOn': true})) as Harness;
    c = ProviderContainer(overrides: [...h.overrides]);
    t.view.physicalSize = const Size(1000, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        localizationsDelegates: AppL10n.localizationsDelegates,
        home: Consumer(
          builder: (context, ref, _) {
            ref
              ..watch(serversProvider)
              ..watch(connectionProvider);
            return Center(child: TextButton(onPressed: () => showAutoModeDialog(context, groupId: 'nord'), child: const Text('open')));
          },
        ),
      ),
    ));
    await settle(t);
  }

  Future<void> choose(WidgetTester t, String from, String to) async {
    await t.tap(find.text(from));
    await settle(t);
    await t.tap(find.text(to).last);
    await settle(t);
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    c.dispose();
    await t.pump(const Duration(minutes: 1));
  }

  testWidgets('the servers to choose from have their flags, and the results of those that were tested', (t) async {
    await open(t);
    h.service.latency.addAll({'s1': 87, 's2': null});
    await t.runAsync(() => c.read(serversProvider.notifier).test(ids: ['s1', 's2'], connect: false));
    await t.tap(find.text('open'));
    await settle(t);
    await choose(t, 'The whole group', 'Only the servers I choose');
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional; // a test is a touch device, which has no hover
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(t.getCenter(find.text('Frankfurt 02')));
    await settle(t);
    await _shot('auto_chosen');
    expect(t.widgetList<SprRowHighlight>(find.byType(SprRowHighlight)).where((h) => h.on), hasLength(1));
    expect(find.byType(SprFlagIcon), findsNWidgets(8));
    expect(find.byType(PingChip), findsNWidgets(2));
    expect(find.text('87 ms'), findsOneWidget);
    await end(t);
  });

  testWidgets('a mode can use the servers of one country, of those the group has', (t) async {
    await open(t);
    await t.tap(find.text('open'));
    await settle(t);
    await t.enterText(find.byType(TextField).first, 'German');
    await choose(t, 'The whole group', 'By country');
    expect(find.text('Germany (2)'), findsOneWidget, reason: 'the country most are in');
    await _shot('auto_country');
    await choose(t, 'Germany (2)', 'Netherlands (1)');
    await t.tap(find.text('Save'));
    await settle(t);
    expect(find.text('Choose a country with at least two servers.'), findsOneWidget);
    await choose(t, 'Netherlands (1)', 'Germany (2)');
    await t.tap(find.text('Save'));
    await settle(t);
    final modes = await t.runAsync(() => c.read(repoProvider).autoModes());
    final mode = modes!.firstWhere((m) => m.mode.name == 'German').mode;
    expect((mode.country, mode.hasSubset, mode.chosen), ('DE', false, true));
    await end(t);
  });
}
