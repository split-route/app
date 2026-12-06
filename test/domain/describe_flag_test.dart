import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/describe.dart';

void main() {
  test('a leading flag emoji is the flag and leaves the name', () {
    expect(leadingFlag('🇩🇪 Hamburg 01'), (flag: '🇩🇪', name: 'Hamburg 01'));
    expect(leadingFlag('  🇺🇸Dallas'), (flag: '🇺🇸', name: 'Dallas'));
    expect(leadingFlag('🏴\u{E0067}\u{E0062}\u{E0065}\u{E006E}\u{E0067}\u{E007F} London'), (flag: '🏴\u{E0067}\u{E0062}\u{E0065}\u{E006E}\u{E0067}\u{E007F}', name: 'London'));
    expect(leadingFlag('🏴\u{E0067}\u{E0062}\u{E0073}\u{E0063}\u{E0074}\u{E007F}Glasgow')?.name, 'Glasgow');
    expect(leadingFlag('Hamburg 🇩🇪'), isNull);
    expect(leadingFlag('🇩🇪'), isNull);
    expect(leadingFlag('🏴 Pirate'), isNull); // a plain black flag is no country
    expect(leadingFlag('🏴\u{E0067}\u{E0062} Cut'), isNull); // tag letters without the cancel tag
    expect(leadingFlag('Plain'), isNull);
  });
}
