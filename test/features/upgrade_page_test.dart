import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/features/settings/advanced_page.dart' show AdvancedPage;
import 'package:splitroute/features/upgrade/upgrade_page.dart';
import 'package:splitroute/features/upgrade/wait_page.dart';
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/service_install.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

void main() {
  setUpAll(() async {
    for (final (family, file) in [('Inter', 'Inter'), ('Vazirmatn', 'Vazirmatn-NL')]) {
      final f = File('assets/fonts/$file.ttf');
      if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  });

  testWidgets('the page can not be left while it runs; a failure offers another try, which finishes it', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = Completer<void>(), second = Completer<void>();
    var done = 0;
    final running = <bool>[];
    await t.pumpWidget(UpgradeApp(prefs: prefs, first: first.future, retry: () => second.future, onDone: () => done++, onRunningChanged: running.add));
    await t.pump();
    expect(find.text('Updating Split Route…'), findsOneWidget);
    expect(t.widget<WaitMark>(find.byType(WaitMark)).stage, WaitStage.running);
    expect(find.byWidgetPredicate((w) => w is PopScope && !w.canPop), findsOneWidget);

    first.completeError(StateError('disk full'));
    await t.pump();
    expect(find.text('The update could not finish'), findsOneWidget);
    expect(t.widget<WaitMark>(find.byType(WaitMark)).stage, WaitStage.failed);
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Try again'));
    await t.pump();
    expect(find.text('Updating Split Route…'), findsOneWidget);
    expect(running, [false, true], reason: 'the window may be closed while the failure shows, not while a run goes on');

    second.complete();
    await t.pump();
    expect(done, 1);
  });

  for (final (loc, size) in [('en', const Size(1000, 760)), ('fa', const Size(393, 852))]) {
    testWidgets('updating the service covers the app until the VPN is back ($loc)', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': loc, 'theme': 'dark', 'selectedServer': 's1', 'vpnOn': true})) as Harness;
      h.service.version = 'older';
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Future<void> settle([int n = 10]) async {
        for (var i = 0; i < n; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      final c = ProviderContainer(overrides: h.overrides);
      addTearDown(c.dispose);
      final installer = c.read(installerProvider) as FakeInstaller..prompt = Completer();
      await t.pumpWidget(UncontrolledProviderScope(container: c, child: const SplitrouteApp()));
      await settle();
      final l = AppL10n.of(t.element(find.byType(Scaffold).first));
      // It starts by itself as the app opens. The password refused, the app goes on, and does not ask again until it is next opened.
      expect((installer.installs, find.text(l.serviceUpdatePassword).evaluate().length), (1, 1));
      installer.prompt!.complete('canceled');
      await settle(20);
      expect((installer.installs, find.byType(WaitPage).evaluate().length), (1, 0));
      c.read(navProvider.notifier).go(Destination.advanced);
      await settle();
      // A phone has it in the settings' tabs.
      final page = size.width < 600 ? find.byType(Scrollable) : find.descendant(of: find.byType(AdvancedPage), matching: find.byType(Scrollable));
      await t.scrollUntilVisible(find.widgetWithText(SprButton, l.serviceUpdate), 300, scrollable: page.first);
      await settle(2);
      final update = find.widgetWithText(SprButton, l.serviceUpdate);

      // The password refused: back to where they were.
      installer.prompt = Completer();
      await t.tap(update);
      await settle();
      expect(find.text(l.serviceUpdating), findsOneWidget);
      expect(find.text(l.serviceUpdatePassword), findsOneWidget);
      await _shot('service_ask_$loc');
      installer.prompt!.complete('canceled');
      await settle();
      expect(find.byType(WaitPage), findsNothing);

      // Something failed: it says so and can be closed.
      installer.prompt = Completer()..complete('disk full');
      await t.tap(update);
      await settle();
      expect(find.textContaining('disk full'), findsOneWidget);
      await _shot('service_failed_$loc');
      await t.tap(find.text(l.close));
      await settle();
      expect(find.byType(WaitPage), findsNothing);

      installer
        ..prompt = null
        ..starting = Completer();
      await t.tap(update);
      await settle();
      expect(find.text(Platform.isMacOS ? l.serviceBlocking : l.serviceStarting), findsOneWidget);
      expect(c.read(connectionProvider).phase, Phase.connecting, reason: 'the old service stopping is no failure');
      await _shot('service_start_$loc');
      installer.starting!.complete();
      var done = false;
      for (var i = 0; i < 40 && !done; i++) {
        await settle(1);
        done = c.read(serviceInstallProvider)?.step == ServiceStep.done;
      }
      expect(done, isTrue);
      expect(c.read(connectionProvider).phase, Phase.on);
      await settle(6);
      await _shot('service_done_$loc');
      await settle(20);
      expect(find.byType(WaitPage), findsNothing);
      expect(update, findsNothing, reason: 'the one that runs is the one shipped');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });
  }
}

/// With SHOTS set and --update-goldens.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/$name.png')));
}
