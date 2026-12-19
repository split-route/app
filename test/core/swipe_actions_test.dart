import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/theme/colors.dart';
import 'package:splitroute/core/widgets/swipe_actions.dart';

void main() {
  testWidgets('a swipe toward the start shows the actions, and a tap on one runs it and closes the row', (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var deleted = 0, other = 0;
    await t.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [AppColors.dark]),
      home: Scaffold(
        body: Column(children: [
          SprSwipeActions(
            actions: [SprSwipeAction(Icons.delete, 'Delete', Colors.red, () => deleted++)],
            child: const SizedBox(height: 60, width: double.infinity, child: Text('row')),
          ),
          GestureDetector(onTap: () => other++, child: const SizedBox(height: 60, width: double.infinity, child: Text('other'))),
        ]),
      ),
    ));
    expect(find.text('Delete'), findsNothing);

    await t.drag(find.text('row'), const Offset(-200, 0));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(deleted, 1);
    expect(find.text('Delete'), findsNothing);

    // A tap anywhere else closes the open row, and only closes it.
    await t.drag(find.text('row'), const Offset(-200, 0));
    await t.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    await t.tap(find.text('other'));
    await t.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
    expect(other, 0);
    await t.tap(find.text('other'));
    expect(other, 1);
  });
}
