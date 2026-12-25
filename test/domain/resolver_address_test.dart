import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/resolver_address.dart';

// The same vectors as core's TestResolverAddressVectors and the Swift app's ResolverAddressTests: if one side's idea of canonical
// or acceptable changes, all of them fail.
void main() {
  _endpointTests();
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
      '', 'dns.example.com:853', 'DNS.example.com', 'dns', '1.1.1.1:53', '[::1]:53', '01.1.1.1', '1.1.1', '256.1.1.1', 'fe80::1%en0', 'fe80::1', '::ffff:1.2.3.4',
      '1.2.3.4/32', 'https://1.1.1.1', '0.0.0.0', '::', '::1', '127.0.0.1', '224.0.0.251', '255.255.255.255', '169.254.1.1', 'ff02::1',
    ]) {
      expect(canonicalResolver(bad), isNull, reason: bad);
    }
  });
}

void _endpointTests() {
  ResolverEndpoint? p(String s, [String type = 'udp']) => parseResolverEndpoint(s, type: type);

  test('a bare address keeps the protocol it is asked with', () {
    final e = p('1.1.1.1', 'tls')!;
    expect((e.type, e.host, e.port, e.path, e.text), ('tls', '1.1.1.1', 0, '', '1.1.1.1'));
  });

  test('a URL carries its protocol, name, port and path; defaults are dropped', () {
    final a = p('https://DNS.Example.com/query')!;
    expect((a.type, a.host, a.port, a.path, a.text), ('https', 'dns.example.com', 0, '/query', 'https://dns.example.com/query'));
    final b = p('tls://dns.example.com:8853')!;
    expect((b.type, b.host, b.port, b.text), ('tls', 'dns.example.com', 8853, 'tls://dns.example.com:8853'));
    final c = p('quic://dns.example.com:853')!;
    expect((c.port, c.text), (0, 'quic://dns.example.com'));
    final d = p('https://dns.example.com/dns-query')!;
    expect((d.path, d.text), ('', 'https://dns.example.com'));
    final h3 = p('h3://dns.example.com:443/q')!;
    expect((h3.type, h3.port, h3.path, h3.text), ('h3', 0, '/q', 'h3://dns.example.com/q'));
  });

  test('an address in a URL with the defaults is stored as the bare address, like a preset', () {
    final e = p('https://8.8.8.8/dns-query')!;
    expect((e.type, e.host, e.text), ('https', '8.8.8.8', '8.8.8.8'));
    final v6 = p('tls://[2606:4700:4700::1111]')!;
    expect((v6.host, v6.text), ('2606:4700:4700::1111', '2606:4700:4700::1111'));
    final port = p('tls://[2606:4700:4700::1111]:8853')!;
    expect(port.text, 'tls://[2606:4700:4700::1111]:8853');
  });

  test('what is no resolver is refused', () {
    for (final bad in const [
      '', 'dns.example.com', 'gopher://dns.example.com', 'https://', 'https://dns', 'https://1.1.1.256', 'tls://dns.example.com:0',
      'tls://dns.example.com:70000', 'tls://dns.example.com:80:80', 'tls://dns.example.com/path', 'https://dns.example.com/q?x=1',
      'https://dns.example.com/a b', 'https://user@dns.example.com', 'https://127.0.0.1', 'https://[::1]', 'https://[1.1.1.1]',
      'https://dns.example.com/#x', 'tls://dns.localhost',
    ]) {
      expect(p(bad), isNull, reason: bad);
    }
  });
}
