import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/theme/colors.dart';
import 'package:splitroute/core/widgets/controls.dart';

void main() {
  testWidgets('the tabs are as wide whichever is chosen, though its name is bolder', (t) async {
    // The tests' own font is as wide in every weight.
    await t.runAsync(() => (FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())))).load());
    const names = ['Apps', 'Sites', 'Servers'];
    final widths = <double>{};
    for (final chosen in names) {
      await t.pumpWidget(MaterialApp(
        theme: ThemeData(extensions: const [AppColors.dark]),
        home: Scaffold(body: Center(child: SprSegmentTabs<String>(options: names, selected: chosen, label: (s) => s, onChanged: (_) {}))),
      ));
      await t.pumpAndSettle();
      widths.add(t.getSize(find.byType(SprSegmentTabs<String>)).width);
      expect(find.text(chosen), findsOneWidget);
    }
    expect(widths, hasLength(1));
  });
}
