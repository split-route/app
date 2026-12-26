import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/features/home/home_widgets.dart' show HomeAlert;
import 'package:splitroute/models/models.dart' show Phase;
import 'package:splitroute/state/connection.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 25; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// With SHOTS=/some/dir and --update-goldens, what is on screen is saved there as NAME.png, for a look at it.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

void main() {
  setUpAll(() async => (FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())))).load());

  for (final (name, size) in [('desktop', const Size(1100, 800)), ('phone', const Size(390, 844))]) {
    testWidgets('a lost connection says why under the card, and the words go when it is back ($name)', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'selectedServer': 's1', 'vpnOn': true})) as Harness;
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
      await _settle(t);
      final c = ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
      final sync = c.read(syncProvider.notifier).sync;
      Phase phase() => c.read(connectionProvider).phase;
      Future<void> now(void Function() change) async {
        change();
        await t.runAsync(sync.poll);
        await _settle(t);
      }

      expect(phase(), Phase.on);
      expect(find.byType(HomeAlert), findsNothing);

      await now(() => h.service.trouble = ('reconnecting', 'no_answer'));
      expect(phase(), Phase.connecting);
      expect(find.text("The server isn't responding. Trying again."), findsOneWidget);
      expect(find.text('Go to Servers'), findsOneWidget);
      final withButton = t.getSize(find.byType(HomeAlert)).height;
      await _shot('alert_no_answer_$name');

      await now(() => h.service.trouble = ('reconnecting', 'no_internet'));
      expect(find.text('No internet. It connects again when the internet is back.'), findsOneWidget);
      expect(find.text('Go to Servers'), findsNothing);
      if (name == 'desktop') expect(withButton, moreOrLessEquals(t.getSize(find.byType(HomeAlert)).height, epsilon: 2));
      await _shot('alert_no_internet_$name');

      await now(() => h.service.trouble = null);
      expect(phase(), Phase.on);
      expect(find.byType(HomeAlert), findsNothing);

      await now(() => h.service.trouble = ('failed', 'no such host'));
      expect(find.text("Couldn't connect to the server."), findsOneWidget);
      await _shot('alert_failed_$name');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });
  }
}
