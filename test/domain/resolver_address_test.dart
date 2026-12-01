import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/resolver_address.dart';

// The same vectors as core's TestResolverAddressVectors and the Swift app's ResolverAddressTests: if one side's idea of canonical
// or acceptable changes, all of them fail.
void main() {
  test('what the service prints back is what the app stores', () {
    for (final v in const [
      ['1.1.1.1', '1.1.1.1'],
      ['8.8.8.8', '8.8.8.8'],
      ['10.0.0.53', '10.0.0.53'],
      ['192.168.1.1', '192.168.1.1'],
      ['2606:4700:4700::1111', '2606:4700:4700::1111'],
      ['2606:4700:4700:0:0:0:0:1111', '2606:4700:4700::1111'],
      ['2606:4700:4700::ABCD', '2606:4700:4700::abcd'],
      ['2001:db8:0:0:1:0:0:1', '2001:db8::1:0:0:1'],
      ['2001:0db8:0:1:0:0:0:1', '2001:db8:0:1::1'],
      ['1:0:2:0:3:0:4:0', '1:0:2:0:3:0:4:0'],
      ['fd00::53', 'fd00::53'],
      [' 1.1.1.1 ', '1.1.1.1'],
    ]) {
      expect(canonicalResolver(v[0]), v[1], reason: v[0]);
    }
  });

  test('what is no resolver, or prints differently, is refused', () {
    for (final bad in const [
      '', 'dns.example.com', '1.1.1.1:53', '[::1]:53', '01.1.1.1', '1.1.1', '256.1.1.1', 'fe80::1%en0', 'fe80::1', '::ffff:1.2.3.4',
      '1.2.3.4/32', 'https://1.1.1.1', '0.0.0.0', '::', '::1', '127.0.0.1', '224.0.0.251', '255.255.255.255', '169.254.1.1', 'ff02::1',
    ]) {
      expect(canonicalResolver(bad), isNull, reason: bad);
    }
  });
}
