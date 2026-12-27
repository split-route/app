import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/features/servers/ovpn_import.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

/// Lets real file and database work finish: each of its awaits needs a turn of the real event loop, then a frame.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
    await inter.load();
  });

  testWidgets('an OpenVPN file is shown before it is imported, and imports without a sign-in (asked for when it connects)', (t) async {
    final h = await t.runAsync(() => harness(seeded: false)) as Harness;
    final dir = (await t.runAsync(() => Directory.systemTemp.createTemp('ovpn')))!;
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/office.ovpn')..writeAsStringSync('client\nremote vpn.example.net 8120\nauth-user-pass\n');
    t.view.physicalSize = const Size(1100, 900);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
    await t.pump(const Duration(milliseconds: 500));
    final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
    unawaited(showOpenVpnImport(t.element(find.byType(Shell)), file.path));
    await settle(t);
    expect(find.text('office.ovpn'), findsOneWidget);
    expect(find.text('Server: vpn.example.net:8120'), findsOneWidget);
    expect(find.text('User name'), findsOneWidget, reason: 'the sign-in fields are there, and optional');
    Finder importButton() => find.widgetWithText(SprButton, 'Import');
    expect(t.widget<SprButton>(importButton()).onPressed, isNotNull, reason: 'empty: nothing is saved, it is asked for when it connects');
    await t.enterText(find.byType(EditableText).at(1), 'u');
    await t.pump();
    expect(t.widget<SprButton>(importButton()).onPressed, isNull, reason: 'begun: saving needs the whole sign-in');
    await t.enterText(find.byType(EditableText).at(2), 'p');
    await t.pump();
    expect(t.widget<SprButton>(importButton()).onPressed, isNotNull);
    await t.enterText(find.byType(EditableText).at(1), '');
    await t.enterText(find.byType(EditableText).at(2), ''); // emptied again: nothing is saved
    await t.pump();
    expect(await t.runAsync(() => c.read(repoProvider).servers()), isEmpty, reason: 'nothing is saved before Import');

    await t.tap(find.text('Import'));
    await settle(t);
    final rows = (await t.runAsync(() => c.read(repoProvider).servers()))!;
    expect(rows.map((r) => r.name), ['office']);
    expect(c.read(secretsProvider).serverSecret(rows.single.id), isNull, reason: 'no sign-in given: none saved');
    expect(find.text('Import an OpenVPN profile'), findsNothing);
    // The test that follows an import waits for the service to have the server.
    await t.pump(const Duration(seconds: 40));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
  });

  testWidgets('the sign-in in the file is filled in and saved; cleared, it is not', (t) async {
    final h = await t.runAsync(() => harness(seeded: false)) as Harness;
    final dir = (await t.runAsync(() => Directory.systemTemp.createTemp('ovpn')))!;
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/office.ovpn')..writeAsStringSync('client\nremote vpn.example.net 8120\n<auth-user-pass>\nu\np\n</auth-user-pass>\n');
    t.view.physicalSize = const Size(1100, 900);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
    await t.pump(const Duration(milliseconds: 500));
    final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
    for (final clear in [false, true]) {
      unawaited(showOpenVpnImport(t.element(find.byType(Shell)), file.path));
      await settle(t);
      String field(int i) => t.widget<EditableText>(find.byType(EditableText).at(i)).controller.text;
      expect((field(1), field(2)), ('u', 'p'));
      if (clear) {
        await t.enterText(find.byType(EditableText).at(1), '');
        await t.enterText(find.byType(EditableText).at(2), '');
        await t.pump();
      }
      await t.tap(find.text('Import'));
      // Writing takes as long as the computer needs: the dialog closes once it is done.
      for (var i = 0; i < 20 && find.text('Import an OpenVPN profile').evaluate().isNotEmpty; i++) {
        await settle(t);
      }
      final rows = (await t.runAsync(() => c.read(repoProvider).servers()))!;
      expect(rows, hasLength(clear ? 2 : 1));
      final row = rows.last;
      final secrets = c.read(secretsProvider), saved = secrets.serverSecret(row.id);
      expect((saved?.username, saved?.password), clear ? (null, null) : ('u', 'p'));
      expect(row.needsAuth, isTrue);
      expect(secrets.withCredentials(row.id, 'openvpn', row.options), 'client\nremote vpn.example.net 8120\nauth-user-pass\n', reason: 'the password is kept in one place');
    }
    await t.pump(const Duration(seconds: 40));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
  });
}
