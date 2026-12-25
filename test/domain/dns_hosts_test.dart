import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/dns_hosts.dart';

void main() {
  test('a hosts file is read by name, in the form the service accepts', () {
    final h = parseDnsHosts('# home\n192.168.1.5  NAS.home nas # the box\n\nFD00::5 nas.home.\n192.168.1.5 nas');
    expect(h.bad, isNull);
    expect(h.hosts, {
      'nas.home': ['192.168.1.5', 'fd00::5'],
      'nas': ['192.168.1.5'],
    });
    expect(h.text, '192.168.1.5 nas.home\nfd00::5 nas.home\n192.168.1.5 nas');
    expect(parseDnsHosts(h.text).hosts, h.hosts);
  });

  test('a line the service would refuse is named, and the others still count', () {
    for (final bad in ['nas 192.168.1.5', '192.168.1.5', '1.2.3.4 -x', '1.2.3.4 a..b', 'fe80::1%en0 a', '::ffff:1.2.3.4 a', '1.2.3.4 5.6.7.8', '1.2.3.4 *.a.b']) {
      final h = parseDnsHosts('$bad\n10.0.0.1 ok');
      expect(h.bad, bad);
      expect(h.hosts.keys, ['ok']);
    }
  });
}
