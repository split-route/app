import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/theme/theme.dart';
import 'package:splitroute/core/widgets/controls.dart';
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
}
