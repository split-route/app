import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/domain/snapshot_builder.dart' show killAlwaysRev;
import 'package:splitroute/features/home/home_widgets.dart' show PowerButton;
import 'package:splitroute/features/shared/actions.dart' show StopDialog;
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/pause.dart';
import 'package:splitroute/state/prefs.dart' show D, K, prefsProvider;

import '../support/harness.dart';

Future<ProviderContainer> _connected(WidgetTester t, Map<String, Object> prefs) async {
  final h = await t.runAsync(() => harness(prefsValues: {'selectedServer': 's1', ...prefs})) as Harness;
  h.service.apiRev = killAlwaysRev;
  t.view.physicalSize = const Size(950, 640);
  t.view.devicePixelRatio = 1;
  addTearDown(() => t.view.resetPhysicalSize());
  await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
  await t.pump(const Duration(milliseconds: 400));
  final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
  c.read(connectionProvider.notifier).toggle();
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(seconds: 1));
  }
  expect(c.read(connectionProvider).phase, Phase.on);
  return c;
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
  await inter.load();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('a stop always asks; the kill switch is named only when it blocks afterwards too, and Home says so', (t) async {
    final c = await _connected(t, {'killSwitch': true, 'askOnStop': false});
    await t.tap(find.byType(PowerButton));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('kill switch blocks'), findsNothing);
    await t.tap(find.text('Cancel'));
    await t.pump(const Duration(milliseconds: 400));
    expect(c.read(connectionProvider).phase, Phase.on, reason: 'cancel keeps the connection');

    unawaited(c.read(prefsProvider.notifier).set(K.killSwitchAlways, true));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.byType(PowerButton));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('kill switch blocks'), findsOneWidget);
    await t.tap(find.descendant(of: find.byType(StopDialog), matching: find.text('Disconnect')));
    await t.pump(const Duration(seconds: 2));
    await t.pump(const Duration(seconds: 2));
    expect(c.read(connectionProvider).phase, Phase.off);
    expect(find.text('Internet blocked'), findsOneWidget);
    final shots = Platform.environment['SHOTS'];
    if (shots != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$shots/blocked.png')));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  testWidgets('a pause: off for its time with what is left shown, then back; it can be ended either way', (t) async {
    final c = await _connected(t, {});
    c.listen(pauseProvider, (_, _) {});
    int until() => c.read(prefsProvider).get(D.pausedUntil);
    bool on() => c.read(prefsProvider).get(D.vpnOn);
    Future<void> pause() async {
      await t.tap(find.byType(PowerButton));
      await t.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 3));
      final shots = Platform.environment['SHOTS'];
      if (shots != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$shots/stop.png')));
      await t.tap(find.text('Pause for 15 min'));
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      if (shots != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$shots/paused.png')));
      expect((on(), until() > 0, c.read(connectionProvider).phase), (false, true, Phase.off));
      expect(find.textContaining(RegExp(r'^14:5\d$')), findsOneWidget);
    }

    await pause();
    await t.tap(find.text('Stay disconnected'));
    await t.pump(const Duration(seconds: 1));
    expect((on(), until()), (false, 0));

    c.read(connectionProvider.notifier).toggle();
    await t.pump(const Duration(seconds: 8));
    await pause();
    await t.tap(find.byType(PowerButton)); // connects now
    await t.pump(const Duration(seconds: 8));
    expect((on(), until()), (true, 0));

    await pause();
    // The real clock is what counts: the time is moved to now.
    unawaited(c.read(prefsProvider.notifier).set(D.pausedUntil, DateTime.now().millisecondsSinceEpoch));
    await t.pump(const Duration(seconds: 8));
    expect((on(), until()), (true, 0));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });
}
