import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/other_vpn.dart';

void main() {
  test('addresses are kept once each, however they are separated', () {
    final r = parseOtherVpn(' 100.92.0.7, 10.8.0.2\n100.92.0.7 ');
    expect(r.addresses, ['100.92.0.7', '10.8.0.2']);
    expect(r.bad, isNull);
    expect(parseOtherVpn('').addresses, isEmpty);
  });

  // The same vectors as core's TestValidOtherVPN.
  test('what the service would refuse is left out and named', () {
    for (final (text, why) in const [
      ('100.64.0.0/10', OtherVpnProblem.invalid),
      ('fd00::5', OtherVpnProblem.invalid),
      ('::ffff:100.92.0.7', OtherVpnProblem.invalid),
      ('any', OtherVpnProblem.invalid),
      ('0.0.0.0', OtherVpnProblem.invalid),
      ('127.0.0.1', OtherVpnProblem.invalid),
      ('169.254.1.1', OtherVpnProblem.invalid),
      ('224.0.0.1', OtherVpnProblem.invalid),
      ('255.255.255.255', OtherVpnProblem.invalid),
      ('172.19.0.1', OtherVpnProblem.own),
      ('198.18.0.5', OtherVpnProblem.own),
      ('192.168.1.45', OtherVpnProblem.network),
    ]) {
      final r = parseOtherVpn('$text 10.8.0.2', network: {'192.168.1.45'});
      expect(r.addresses, ['10.8.0.2'], reason: text);
      expect(r.bad, (text, why));
    }
    expect(parseOtherVpn('100.92.0.7', fakeIpRange: '100.64.0.0/10').bad!.$2, OtherVpnProblem.own);
    final many = parseOtherVpn('10.8.0.1 10.8.0.2 10.8.0.3 10.8.0.4 10.8.0.5');
    expect(many.addresses.length, maxOtherVpn);
    expect(many.bad!.$2, OtherVpnProblem.tooMany);
  });
}
