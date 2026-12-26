import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:text_roller/text_roller.dart';

void main() {
  testWidgets('Persian letters are never placed one by one; numbers and Latin roll', (t) async {
    for (final (text, rolls) in [('Paused', true), ('14:59', true), ('۱۴:۵۹', true), ('مکث شده', false), ('در حال اتصال…', false)]) {
      await t.pumpWidget(Directionality(textDirection: TextDirection.rtl, child: SprRollText(text, style: const TextStyle(fontSize: 10))));
      await t.pump(const Duration(seconds: 1));
      expect((find.byType(TextRoller).evaluate().length, find.text(text).evaluate().length), rolls ? (1, 0) : (0, 1), reason: text);
    }
    await t.pumpWidget(const SizedBox());
  });
}
