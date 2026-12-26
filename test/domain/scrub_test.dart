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

  test('what the engine logs of a person is taken out, and its own words stay', () {
    for (final (line, secret, kept) in const [
      ('router: found process path: /Applications/Google Chrome.app/Contents/MacOS/Google Chrome, user: ali', 'Chrome', 'found process path: '),
      ('router: found process path: /Applications/Google Chrome.app/Contents/MacOS/Google Chrome, user: ali', 'ali', 'router: '),
      ('router: found package name: org.telegram.messenger', 'telegram', 'found package name: '),
      ('router: found user: ali', 'ali', 'found user: '),
      ('network: WIFI state changed: SSID=Home Sweet Home, BSSID=aa:bb:cc:dd:ee:ff', 'Sweet', 'WIFI state changed'),
      ('network: BSSID=aa:bb:cc:dd:ee:ff', 'dd:ee', 'BSSID='),
      ('inbound/tun[tun-in]: inbound connection to nas:80', 'nas', 'inbound connection to '),
      ('inbound/tun[tun-in]: inbound packet connection from 192.168.1.5:5353', '192', 'inbound packet connection from '),
      ('dns: exchanged A nas. 60 IN A 192.168.1.9', 'nas', 'dns: exchanged A '),
      ('dns: exchange failed for nas. IN A: timeout', 'nas', ': timeout'),
      ('dns: lookup failed for nas: no such host', 'nas', 'lookup failed for '),
      ('dns: lookup succeed for nas: 10.0.0.9', 'nas', 'lookup succeed for '),
      ('dial tcp: lookup nas: no such host', 'nas', 'no such host'),
      ('dial tcp nas:443: connection refused', 'nas', ': connection refused'),
      ("PathNotFoundException: Cannot open file, path = '/Users/ali/Library/Application Support/x.json'", 'ali', 'Cannot open file'),
      ('open /Users/ali/x.json: no such file', 'ali', ': no such file'),
      (r'open C:\Users\ali\x.json: no such file', 'ali', 'no such file'),
    ]) {
      expect(scrub(line), isNot(contains(secret)), reason: line);
      expect(scrub(line), contains(kept), reason: line);
    }
    for (final line in const ['auto: the network changed: testing every server', 'response truncated, retrying with TCP', 'outbound/vless[s1]: up 15s']) {
      expect(scrub(line), line);
    }
  });
}
