import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/theme/theme.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/window_drag_zone.dart';

void main() {
  testWidgets('a press on a button or a field is not the window\'s; one on empty space is', (t) async {
    t.view.physicalSize = const Size(1000, 400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    late BuildContext ctx;
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: Scaffold(
        body: Builder(builder: (context) {
          ctx = context;
          return Stack(children: [
            Row(children: [
              const SizedBox(width: 300),
              SprButton('Go', onPressed: () {}),
              const SizedBox(width: 20),
              const SizedBox(width: 200, child: TextField()),
            ]),
            const Positioned(top: 0, left: 0, right: 0, height: 60, child: SprWindowDragZone()),
          ]);
        }),
      ),
    ));
    expect(SprWindowDragZone.interactiveAt(ctx, t.getCenter(find.text('Go'))), isTrue);
    expect(SprWindowDragZone.interactiveAt(ctx, t.getCenter(find.byType(TextField))), isTrue);
    expect(SprWindowDragZone.interactiveAt(ctx, const Offset(100, 30)), isFalse);
  });

  testWidgets('a double click in a field under the zone still selects a word', (t) async {
    t.view.physicalSize = const Size(1000, 400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final ctl = TextEditingController(text: 'hello world');
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: Scaffold(
        body: Stack(children: [
          Padding(padding: const EdgeInsets.only(top: 10), child: SizedBox(width: 300, child: TextField(controller: ctl))),
          const Positioned(top: 0, left: 0, right: 0, height: 60, child: SprWindowDragZone()),
        ]),
      ),
    ));
    final at = t.getTopLeft(find.byType(TextField)) + const Offset(20, 20);
    await t.tapAt(at);
    await t.pump(const Duration(milliseconds: 50));
    await t.tapAt(at);
    await t.pumpAndSettle();
    expect(ctl.selection.isCollapsed, isFalse);
  });
}
