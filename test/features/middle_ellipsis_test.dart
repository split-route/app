import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/features/routing/rule_dialogs.dart' show MiddleEllipsis;

void main() {
  const url = 'https://raw.githubusercontent.com/split-route/routing-rules/release/sing-box/ip/geoip-ir.srs';

  Future<String> shown(WidgetTester t, double width, [String text = url]) async {
    await t.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox(width: width, child: MiddleEllipsis(text, style: const TextStyle(fontSize: 12)))),
    ));
    return t.widget<Text>(find.byType(Text)).data!;
  }

  testWidgets('a line too long keeps its start and its end and fits; one that fits is left whole', (t) async {
    final cut = await shown(t, 200);
    expect(cut, contains('…'));
    expect(url.startsWith(cut.split('…').first), isTrue);
    expect(url.endsWith(cut.split('…').last), isTrue);
    expect(cut, endsWith('.srs'));
    expect(t.getSize(find.byType(Text)).width, lessThanOrEqualTo(200));
    expect(await shown(t, 200, '10.0.0.0/8'), '10.0.0.0/8');
  });
}
