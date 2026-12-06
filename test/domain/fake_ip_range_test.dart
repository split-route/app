import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/fake_ip_range.dart';

void main() {
  test('the service accepts these ranges', () {
    for (final ok in ['198.18.0.0/15', '198.18.0.0/16', '100.64.0.0/16', '11.0.0.0/8']) {
      expect(canonicalFakeIpRange(ok), ok, reason: ok);
    }
  });

  test('and refuses these (the same vectors as core TestValidFakeIPRange)', () {
    for (final bad in [
      '198.18.0.0/24', '0.0.0.0/4', '198.18.1.0/15', '198.18.0.1/15', 'fd00::/16', '10.0.0.0/8', '192.168.0.0/16', '172.16.0.0/12', '127.0.0.0/8',
      '169.254.0.0/16', '224.0.0.0/8', '8.0.0.0/7', '172.19.0.0/16', 'banana', '198.18.0.0/015', '198.018.0.0/15', '198.18.0.0', '300.18.0.0/15',
    ]) {
      expect(canonicalFakeIpRange(bad), isNull, reason: bad);
    }
  });
}
