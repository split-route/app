import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/theme/colors.dart';
import 'package:splitroute/core/widgets/app_menu.dart';
import 'package:splitroute/l10n/app_localizations.dart';

void main() {
  testWidgets('a right click, Shift+F10 or the menu key opens a row\'s menu, and a choice runs and closes it', (t) async {
    t.view.physicalSize = const Size(900, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var edited = 0;
    await t.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [AppColors.dark]),
      localizationsDelegates: AppL10n.localizationsDelegates,
      supportedLocales: AppL10n.supportedLocales,
      home: Scaffold(
        body: SprContextMenu<void>(
          entries: [SprMenuOption<void>(null, 'Edit', onTap: () => edited++)],
          child: const Focus(autofocus: true, child: SizedBox(height: 60, width: double.infinity, child: Text('row'))),
        ),
      ),
    ));
    Future<void> pick() async {
      await t.pumpAndSettle();
      await t.tap(find.text('Edit'));
      await t.pumpAndSettle();
      expect(find.text('Edit'), findsNothing);
    }

    await t.tap(find.text('row'), buttons: kSecondaryButton);
    await pick();
    expect(edited, 1);

    await t.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await t.sendKeyEvent(LogicalKeyboardKey.f10);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await pick();
    expect(edited, 2);

    // The row has the focus back after the menu closed.
    await t.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await pick();
    expect(edited, 3);
  });
}
