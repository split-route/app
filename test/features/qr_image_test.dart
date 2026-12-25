import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/features/servers/add_flow.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';
import 'ovpn_import_test.dart' show settle;

/// A Mac reads a QR code from an image: an empty clipboard's text with a screenshot on it imports what the code holds.
void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
    await inter.load();
  });

  testWidgets('Import from clipboard reads a QR code in a clipboard image when there is no text', skip: !canReadQrScreen, (t) async {
    // The test service's parser reads sing-box JSON (a share link needs the real one).
    final native = FakeNative()..qr = ['{"outbounds":[{"tag":"From QR","type":"vless","server":"qr.example.net","server_port":443}]}'];
    final h = await t.runAsync(() => harness(seeded: false, native: native)) as Harness;
    t.view.physicalSize = const Size(1100, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(() => t.view.resetPhysicalSize());
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
    await t.pump(const Duration(milliseconds: 500));
    final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
    c.read(navProvider.notifier).go(Destination.servers);
    await t.pump(const Duration(milliseconds: 500));
    // With nothing added both ways are side by side in the page, on a phone's width too, and none is in the header.
    final dir = Platform.environment['SHOTS'];
    for (final size in const [Size(393, 852), Size(1100, 900)]) {
      t.view.physicalSize = size;
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byTooltip('Scan QR code'), findsNothing);
      expect(find.byTooltip('Add servers'), findsNothing);
      final add = t.getCenter(find.widgetWithText(SprButton, 'Add servers')), scan = t.getCenter(find.widgetWithText(SprButton, 'Scan QR code'));
      expect((scan.dy, scan.dx > add.dx), (add.dy, true));
      if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/servers_empty_${size.width.toInt()}.png'));
    }
    await t.tap(find.widgetWithText(SprButton, 'Scan QR code'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('With the camera'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('With the camera'), findsNothing);
    // The empty page's button, then the toolbar's.
    Finder add() => find.text('Add servers').evaluate().isNotEmpty ? find.text('Add servers').first : find.byTooltip('Add servers').first;

    await t.tap(add());
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Import from clipboard'));
    await settle(t);
    expect(native.qrReads, [null], reason: 'the clipboard, read once its text was found empty');
    final rows = (await t.runAsync(() => c.read(repoProvider).servers()))!;
    expect(rows.map((r) => r.name), ['From QR']);
    expect(find.text('Import from clipboard'), findsNothing, reason: 'the sheet closed');

    native.qr = const [];
    await t.tap(add());
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Import from clipboard'));
    await settle(t);
    expect(find.text('No QR code was found in the image.'), findsOneWidget);
    expect(find.text('Import from clipboard'), findsOneWidget, reason: 'nothing imported: the sheet stays');

    await t.tap(find.text('Cancel'));
    await t.pump(const Duration(milliseconds: 400));

    // The QR ways have their own button, before Add, and their own dialog.
    final qr = find.byTooltip('Scan QR code');
    expect(t.getCenter(qr).dx, lessThan(t.getCenter(find.byTooltip('Add servers')).dx));
    await t.tap(qr);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Import from clipboard'), findsNothing);
    expect(find.text('With the camera'), findsOneWidget);
    expect(find.text('QR code from an image'), findsOneWidget);
    native.screenQr = ['{"outbounds":[{"tag":"From screen","type":"vless","server":"screen.example.net","server_port":443}]}'];
    await t.tap(find.text('QR code on the screen'));
    await settle(t);
    final after = (await t.runAsync(() => c.read(repoProvider).servers()))!;
    expect(after.map((r) => r.name), ['From QR', 'From screen']);

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
}
