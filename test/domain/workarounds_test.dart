import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/workarounds.dart';

void main() {
  String server(Map<String, Object>? tls) => jsonEncode({'type': 'vless', 'server': 'example.com', 'tls': ?tls});
  final plain = server({'enabled': true, 'server_name': 'example.com'});
  Set<TlsWay> ways(String options, {String protocol = 'vless', bool fragment = false, bool record = false, String fingerprint = ''}) =>
      tlsWays(protocol, options, fragment: fragment, record: record, fingerprint: fingerprint).keys.toSet();

  test('only what the settings could bring about is offered', () {
    expect(ways(plain), {TlsWay.fragment, TlsWay.record, TlsWay.chrome});
    expect(ways(plain, fragment: true), {TlsWay.record, TlsWay.whole, TlsWay.chrome});
    expect(ways(plain, record: true, fingerprint: 'chrome'), {TlsWay.fragment, TlsWay.whole});
    expect(ways(server({'enabled': true, 'fragment': false})), {TlsWay.chrome});
    expect(ways(server({'enabled': true, 'utls': {'enabled': true}})), {TlsWay.fragment, TlsWay.record});
    for (final none in [server(null), server({'enabled': false}), server({'enabled': true, 'reality': {'enabled': true}}), 'not json', '[]']) {
      expect(ways(none), isEmpty, reason: none);
    }
    expect(ways(plain, protocol: 'hysteria2'), isEmpty);
  });

  test('a way changes one thing and keeps the rest', () {
    final o = jsonDecode(tlsWays('vless', plain)[TlsWay.record]!) as Map<String, dynamic>;
    expect(o, {'type': 'vless', 'server': 'example.com', 'tls': {'enabled': true, 'server_name': 'example.com', 'record_fragment': true}});
  });
}
