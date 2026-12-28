import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/responsive.dart' show ControlSize;
import 'package:splitroute/core/theme/theme.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/controls.dart';
import 'package:splitroute/core/widgets/dialogs.dart';
import 'package:splitroute/core/widgets/page_scaffold.dart';
import 'package:splitroute/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
    await inter.load();
  });

  Widget app(Widget child) => MaterialApp(
        theme: buildTheme(Brightness.dark),
        locale: const Locale('en'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        home: Scaffold(body: Align(alignment: Alignment.topLeft, child: child)),
      );

  testWidgets('on a phone a dropdown opens a sheet that slides up from the bottom, and a choice closes it and reports', (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    String? picked;
    await t.pumpWidget(app(SprSelect<String>(options: const ['One', 'Two'], selected: 'One', label: (s) => s, onChanged: (s) => picked = s)));
    await t.tap(find.text('One'));
    await t.pump();
    // Just started: the choices are below the screen's bottom edge.
    expect(t.getTopLeft(find.text('Two')).dy, greaterThan(800));
    await t.pump(const Duration(milliseconds: 400));
    expect(t.getTopLeft(find.text('Two')).dy, lessThan(800));
    await t.tap(find.text('Two'));
    await t.pumpAndSettle();
    expect(picked, 'Two');
    expect(find.text('Two'), findsNothing);
  });

  testWidgets('with a compact icon the phone shows the icon, not the chosen name', (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(SprSelect<String>(compactIcon: LucideIcons.settings2, options: const ['One', 'Two'], selected: 'One', label: (s) => s, onChanged: (_) {})));
    expect(find.text('One'), findsNothing);
    expect(find.byIcon(LucideIcons.settings2), findsOneWidget);
    t.view.physicalSize = const Size(1000, 800);
    await t.pump();
    expect(find.text('One'), findsOneWidget);
  });

  testWidgets('the sheet has a title: the given one, or the settings row the dropdown sits in', (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(SprFormRow(title: 'DNS server', trailing: SprSelect<String>(options: const ['One'], selected: 'One', label: (s) => s, onChanged: (_) {}))));
    await t.tap(find.text('One'));
    await t.pumpAndSettle();
    expect(find.text('DNS server'), findsNWidgets(2), reason: 'the row and the sheet');
  });

  testWidgets('on a phone a row with help puts its control beside the title and the help behind an info icon', (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(SprToggleRow(title: 'Block QUIC', subtitle: 'Browsers fall back to TCP.', value: false, onChanged: (_) {})));
    expect(find.text('Browsers fall back to TCP.'), findsNothing);
    await t.tap(find.byIcon(LucideIcons.info));
    await t.pumpAndSettle();
    expect(find.text('Browsers fall back to TCP.'), findsOneWidget);
    t.view.physicalSize = const Size(1000, 800);
    await t.pumpAndSettle();
    expect(find.byIcon(LucideIcons.info), findsNothing);
  });

  testWidgets('a tap anywhere on a settings row opens its dropdown; a disabled one stays closed', (t) async {
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final size in const [Size(400, 800), Size(1000, 800)]) {
      t.view.physicalSize = size;
      for (final enabled in [true, false]) {
        await t.pumpWidget(app(SprFormRow(key: UniqueKey(), title: 'Unit', trailing: SprSelect<String>(options: const ['One', 'Two'], selected: 'One', enabled: enabled, label: (s) => s, onChanged: (_) {}))));
        await t.tap(find.text('Unit'));
        await t.pumpAndSettle();
        expect(find.text('Two'), enabled ? findsOneWidget : findsNothing, reason: '$size');
        if (enabled) await t.tap(find.text('Two'));
        await t.pumpAndSettle();
      }
    }
  });

  testWidgets('controls end on one line, with help or without', (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(Column(children: [
      SprToggleRow(title: 'A', subtitle: 'Help', value: false, onChanged: (_) {}),
      SprToggleRow(title: 'B', value: false, onChanged: (_) {}),
    ])));
    expect(t.getRect(find.byType(SprSwitch).first).right, t.getRect(find.byType(SprSwitch).last).right);
  });

  testWidgets('a text field, one with a button in it and a dropdown are the same height in a form', (t) async {
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final size in const [Size(400, 800), Size(1000, 800)]) {
      t.view.physicalSize = size;
      await t.pumpWidget(app(Column(children: [
        const SprTextField(hint: 'a'),
        const SprTextField(hint: 'a', mono: true, suffix: SizedBox(width: 40, height: 38)),
        SprSelect<String>(field: true, options: const ['One'], selected: 'One', label: (s) => s, onChanged: (_) {}),
      ])));
      await t.pumpAndSettle();
      final h = [t.getSize(find.byType(SprTextField).first).height, t.getSize(find.byType(SprTextField).last).height, t.getSize(find.byType(SprSelect<String>)).height];
      expect(h, everyElement(closeTo((size.width < 640 ? ControlSize.touch : ControlSize.pointer).large, 1.5)));
    }
  });

  testWidgets("a phone sheet's buttons share the width, and stack with the main one first when a name is long", (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget sheet(String main) => app(SprDialog(title: 'T', actions: [SprButton('Cancel', onPressed: () {}), SprButton(main, onPressed: () {})], child: const SizedBox()));
    Rect button(String s) => t.getRect(find.widgetWithText(SprButton, s));
    await t.pumpWidget(sheet('Save'));
    expect((button('Save').width, button('Save').top), (button('Cancel').width, button('Cancel').top));
    expect(button('Save').height, greaterThanOrEqualTo(44));
    await t.pumpWidget(sheet('Disconnect and forget this network'));
    expect(button('Disconnect and forget this network').bottom, lessThan(button('Cancel').top));
  });

  testWidgets('in Persian an address is typed left to right and a name follows the page', (t) async {
    await t.pumpWidget(app(const Directionality(textDirection: TextDirection.rtl, child: Column(children: [SprTextField(hint: 'name'), SprTextField(hint: '10.0.0.0/8', mono: true)]))));
    final dirs = [for (final e in t.widgetList<EditableText>(find.byType(EditableText))) e.textDirection ?? TextDirection.rtl];
    expect(dirs, [TextDirection.rtl, TextDirection.ltr]);
  });

  testWidgets('a phone sheet is pulled down by its top to close it, and goes back after a short pull', (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(Builder(builder: (context) => TextButton(onPressed: () => showAppDialog<void>(context, (_) => const SprDialog(title: 'Sheet', child: SizedBox(height: 300))), child: const Text('open')))));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    final top = t.getTopLeft(find.text('Sheet')).dy;
    await t.timedDrag(find.text('Sheet'), const Offset(0, 60), const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('Sheet')).dy, top);
    await t.timedDragFrom(t.getTopLeft(find.byType(SprSheetHandle)) + const Offset(200, 8), const Offset(0, 200), const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('Sheet'), findsNothing);
  });
}
