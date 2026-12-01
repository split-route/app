import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/theme/theme.dart';
import 'package:splitroute/core/widgets/app_menu.dart';
import 'package:splitroute/core/widgets/controls.dart';
import 'package:splitroute/core/widgets/drag_area.dart';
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
        home: Scaffold(body: Align(alignment: Alignment.topLeft, child: Padding(padding: const EdgeInsets.all(20), child: child))),
      );

  testWidgets('a short menu has headers and no search; a long one is searchable, and a choice closes it and reports', (t) async {
    t.view.physicalSize = const Size(800, 700);
    t.view.devicePixelRatio = 1;
    String? picked;
    final names = ['Alpha 1', 'Alpha 2', 'Beta 1', 'Beta 2', 'Beta 3', 'Gamma 1', 'Gamma 2', 'Gamma 3', 'Delta 1', 'Delta 2'];
    await t.pumpWidget(app(SelectMenu<String>(
      options: names,
      selected: 'Beta 1',
      label: (s) => s,
      groupOf: (s) => s.split(' ').first,
      onChanged: (s) => picked = s,
    )));
    await t.tap(find.text('Beta 1'));
    await t.pump(const Duration(milliseconds: 200));
    // Each run of one group has its title; with 10 choices there is a search field.
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Gamma'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    await t.enterText(find.byType(TextField), 'gam');
    await t.pump();
    expect(find.text('Gamma 2'), findsOneWidget);
    expect(find.text('Alpha 1'), findsNothing);
    expect(find.text('Alpha'), findsNothing, reason: 'a group without a match loses its title');
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pump();
    expect(find.text('Nothing found'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'delta 2');
    await t.pump();
    await t.tap(find.text('Delta 2'));
    await t.pump(const Duration(milliseconds: 200));
    expect(picked, 'Delta 2');
    expect(find.byType(TextField), findsNothing, reason: 'the menu is closed');
  });

  testWidgets('Escape and a tap outside close the menu without a choice', (t) async {
    t.view.physicalSize = const Size(800, 700);
    t.view.devicePixelRatio = 1;
    var picked = 0;
    await t.pumpWidget(app(SelectMenu<int>(options: const [1, 2, 3], selected: 1, label: (i) => 'Item $i', onChanged: (_) => picked++)));
    await t.tap(find.text('Item 1'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('Item 3'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('Item 3'), findsNothing);
    await t.tap(find.text('Item 1'));
    await t.pump(const Duration(milliseconds: 200));
    await t.tapAt(const Offset(600, 500));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('Item 3'), findsNothing);
    expect(picked, 0);
    // An action entry runs its own callback instead of reporting a value.
    var action = 0;
    await t.pumpWidget(app(SelectMenu<int>(options: const [1], selected: 1, label: (i) => 'Item $i', onChanged: (_) => picked++, footer: [MenuOption<int>(null, 'Do it', onTap: () => action++)])));
    await t.tap(find.text('Item 1'));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.text('Do it'));
    await t.pump(const Duration(milliseconds: 200));
    expect((action, picked), (1, 0));
  });

  testWidgets('an open menu blocks window dragging, so a press on the top strip reaches the menu\'s backdrop', (t) async {
    t.view.physicalSize = const Size(800, 700);
    t.view.devicePixelRatio = 1;
    expect(DragGate.blockers, 0);
    await t.pumpWidget(app(SelectMenu<int>(options: const [1, 2], selected: 1, label: (i) => 'Item $i', onChanged: (_) {})));
    await t.tap(find.text('Item 1'));
    await t.pump(const Duration(milliseconds: 200));
    expect(DragGate.blockers, 1);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump(const Duration(milliseconds: 200));
    expect(DragGate.blockers, 0);
    // Leaving the page with the menu open lets go too.
    await t.tap(find.text('Item 1'));
    await t.pump(const Duration(milliseconds: 200));
    expect(DragGate.blockers, 1);
    await t.pumpWidget(const SizedBox());
    expect(DragGate.blockers, 0);
  });
}
