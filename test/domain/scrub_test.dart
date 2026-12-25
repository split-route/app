import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/scrub.dart';

void main() {
  test('nothing that names a person, a place or a key is left', () {
    const secrets = ['203.0.113.7', '2001:db8::1', 'fe80::1%en0', 'vpn.example.com', 'سرور.ایران', 'ali@example.org', 'b831381d-6324-4d53-ad4f-8cda48b30811', 'Zm9vYmFyYmF6cXV4cXV1eA==', 'My Server', 'https://a.example/x?token=abc'];
    for (final s in secrets) {
      final out = scrub('dial tcp $s failed: "hunter two" refused', known: const ['My Server']);
      expect(out, isNot(contains(s)), reason: s);
      expect(out, startsWith('dial tcp ['));
      expect(out, endsWith(' refused'));
    }
    expect(scrub('[2001:db8::1]:443: i/o timeout'), isNot(contains('db8')));
    expect(scrub('context deadline exceeded (15s)'), 'context deadline exceeded (15s)');
  });
}
