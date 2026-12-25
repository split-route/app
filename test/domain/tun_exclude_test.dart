import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/tun_exclude.dart';

void main() {
  test('networks are written the one way the service accepts, whatever way they were typed', () {
    final r = parseTunExclude(' 192.168.50.7/24, 203.0.113.7\n2001:DB8::1/32  fd00::5\n192.168.50.0/24 ');
    expect(r.networks, ['192.168.50.0/24', '203.0.113.7/32', '2001:db8::/32', 'fd00::5/128']);
    expect(r.bad, isNull);
    expect(parseTunExclude('').networks, isEmpty);
  });

  test('what the service would refuse is left out and named', () {
    for (final (text, why) in const [
      ('example.com', TunExcludeProblem.invalid),
      ('10.0.0.0/33', TunExcludeProblem.invalid),
      ('10.0.0.0/', TunExcludeProblem.invalid),
      ('fe80::1%en0', TunExcludeProblem.invalid),
      ('::ffff:203.0.113.1', TunExcludeProblem.invalid),
      ('0.0.0.0/0', TunExcludeProblem.tooWide),
      ('2000::/3', TunExcludeProblem.tooWide),
      ('172.16.0.0/12', TunExcludeProblem.own),
      ('198.18.4.0/24', TunExcludeProblem.own),
      ('fdfe:dcba:9876::1', TunExcludeProblem.own),
    ]) {
      final r = parseTunExclude('$text 10.0.0.0/8');
      expect(r.bad, (text, why), reason: text);
      expect(r.networks, ['10.0.0.0/8'], reason: text);
    }
    expect(parseTunExclude('198.18.4.0/24', fakeIpRange: '100.64.0.0/10').bad, isNull, reason: 'another fake range is in use');
    final many = [for (var i = 0; i < maxTunExclude + 1; i++) '10.0.$i.0/24'].join(',');
    expect(parseTunExclude(many).networks.length, maxTunExclude);
    expect(parseTunExclude(many).bad!.$2, TunExcludeProblem.tooMany);
  });
}
