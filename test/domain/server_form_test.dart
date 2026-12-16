import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/server_form.dart' as f;

void main() {
  forcedTests();
  test('headers are one Name: value a line, a repeated name is a list, and Host kept apart stays', () {
    final o = <String, dynamic>{
      'transport': {
        'type': 'ws',
        'headers': {'Host': 'h.example', 'User-Agent': 'UA', 'Accept': ['a', 'b']},
      },
    };
    final p = ['transport', 'headers'];
    expect(f.headersText(o, p), 'Host: h.example\nUser-Agent: UA\nAccept: a\nAccept: b');
    expect(f.headersText(o, p, hostApart: true), 'User-Agent: UA\nAccept: a\nAccept: b');
    f.setHeaders(o, p, 'Referer: https://x/\nX: 1\nX: 2\nno colon here\nhost: ignored', hostApart: true);
    expect((o['transport'] as Map<String, Object?>)['headers'], {'Host': 'h.example', 'Referer': 'https://x/', 'X': ['1', '2']});
    f.setHeaders(o, p, '', hostApart: true);
    expect((o['transport'] as Map<String, Object?>)['headers'], {'Host': 'h.example'});
    f.setHeaders(o, p, '');
    expect((o['transport'] as Map).containsKey('headers'), isFalse);
  });

  test('moving between WebSocket, HTTP upgrade and HTTP keeps the path and headers', () {
    final o = <String, dynamic>{'type': 'vless', 'transport': {'type': 'ws', 'path': '/p', 'headers': {'X': '1'}, 'max_early_data': 2048}};
    final net = f.sections('vless').firstWhere((x) => x.title == 'Transport').fields.firstWhere((x) => x.title == 'Network');
    f.choose(net, 'httpupgrade', o);
    expect(o['transport'], {'type': 'httpupgrade', 'path': '/p', 'headers': {'X': '1'}});
    f.choose(net, 'grpc', o);
    expect(o['transport'], {'type': 'grpc'});
  });

  test('a path sets nested keys, indexes lists, and removes what it leaves empty', () {
    final o = <String, dynamic>{};
    f.set(o, ['tls', 'reality', 'public_key'], 'abc');
    f.set(o, ['peers', '0', 'port'], 51820);
    expect(o, {
      'tls': {'reality': {'public_key': 'abc'}},
      'peers': [
        {'port': 51820}
      ],
    });
    f.set(o, ['tls', 'reality', 'public_key'], null);
    expect(o.containsKey('tls'), isFalse, reason: 'an empty object leaves with its last key');
    f.set(o, ['peers', '0', 'port'], null);
    expect(o.containsKey('peers'), isFalse);
  });

  test('a field reads and writes its own key and keeps the rest', () {
    final o = <String, dynamic>{'type': 'vless', 'server': 'a.example', 'server_port': 443, 'uuid': 'u', 'detour_like_unknown': {'keep': true}};
    f.setString(o, ['server'], 'b.example');
    f.setInt(o, ['server_port'], '8 4 4 3x');
    f.setBool(o, ['tcp_fast_open'], true);
    f.setBool(o, ['tcp_fast_open'], false);
    expect(o['server'], 'b.example');
    expect(o['server_port'], 8443);
    expect(o.containsKey('tcp_fast_open'), isFalse, reason: 'off is no key');
    expect(o['detour_like_unknown'], {'keep': true}, reason: 'keys the form does not show survive');
  });

  test('security: none, TLS and Reality write the keys the engine reads', () {
    final field = f.sections('vless').expand((s) => s.fields).firstWhere((x) => x.title == 'Security');
    final o = f.blank('vless');
    expect(f.current(field, o), 'none');
    f.choose(field, 'tls', o);
    expect(f.boolean(o, ['tls', 'enabled']), isTrue);
    expect(f.current(field, o), 'tls');
    f.choose(field, 'reality', o);
    expect(f.current(field, o), 'reality');
    expect(f.boolean(o, ['tls', 'reality', 'enabled']), isTrue);
    f.choose(field, 'none', o);
    expect(o.containsKey('tls'), isFalse);
  });

  test('a transport starts again: another type\'s keys go', () {
    final field = f.sections('vless').expand((s) => s.fields).firstWhere((x) => x.title == 'Network');
    final o = <String, dynamic>{'transport': {'type': 'ws', 'path': '/x', 'headers': {'Host': 'h'}}};
    f.choose(field, 'grpc', o);
    expect(o['transport'], {'type': 'grpc'});
    f.choose(field, '', o);
    expect(o.containsKey('transport'), isFalse);
  });

  test('fields appear only when they matter', () {
    final fields = f.sections('vless').expand((s) => s.fields);
    final sni = fields.firstWhere((x) => x.title == 'SNI');
    final o = f.blank('vless');
    expect(sni.visible(o), isFalse);
    f.set(o, ['tls', 'enabled'], true);
    expect(sni.visible(o), isTrue);
    final wsPath = fields.firstWhere((x) => x.title == 'Path');
    expect(wsPath.visible(o), isFalse);
    f.set(o, ['transport', 'type'], 'ws');
    expect(wsPath.visible(o), isTrue);
  });

  test('changing the protocol keeps the address, the port and the keys both have', () {
    final vless = <String, dynamic>{'type': 'vless', 'server': 'a.example', 'server_port': 443, 'uuid': 'u', 'flow': 'xtls-rprx-vision', 'tls': {'enabled': true, 'server_name': 's', 'reality': {'enabled': true}}};
    final vmess = f.converted(vless, 'vmess');
    expect([vmess['type'], vmess['server'], vmess['server_port'], vmess['uuid']], ['vmess', 'a.example', 443, 'u']);
    expect(vmess.containsKey('flow'), isFalse, reason: 'a key the protocol does not have is refused by the engine');
    final hy = f.converted(vless, 'hysteria2');
    expect(f.boolean(hy, ['tls', 'enabled']), isTrue, reason: 'hysteria2 has TLS built in');
    final wg = f.converted(vless, 'wireguard');
    expect(f.string(wg, ['peers', '0', 'address']), 'a.example');
    expect(wg.containsKey('server'), isFalse);
    final back = f.converted(wg, 'trojan');
    expect([back['server'], back['server_port']], ['a.example', 443]);
  });

  test('what is wrong is said before the engine sees it', () {
    final o = f.blank('vless');
    expect(f.problem('vless', o), 'The address is empty.');
    f.setString(o, ['server'], 'a.example');
    expect(f.problem('vless', o), 'UUID is empty.');
    f.setString(o, ['uuid'], 'u');
    expect(f.problem('vless', o), isNull);
    f.set(o, ['tls', 'enabled'], true);
    f.set(o, ['tls', 'reality', 'enabled'], true);
    expect(f.problem('vless', o), 'Reality needs a public key.');
    final ss = {'type': 'shadowsocks', 'server': 'a', 'server_port': 1, 'method': 'aes-128-gcm', 'password': 'p', 'shadowtls': {'version': 3, 'server_name': 'www.example.com', 'password': 'x'}};
    expect(f.problem('shadowsocks', ss), contains('UDP over TCP'));
    final wg = f.blank('wireguard');
    expect(f.problem('wireguard', wg), 'Local addresses is empty.');
  });

  test('normalizing turns uTLS on for a fingerprint and for Reality, and drops an empty peer', () {
    final o = <String, dynamic>{'type': 'vless', 'tls': {'enabled': true, 'utls': {'fingerprint': 'firefox'}}};
    expect(f.value(f.normalized(o), ['tls', 'utls', 'enabled']), true);
    final r = <String, dynamic>{'type': 'vless', 'tls': {'enabled': true, 'reality': {'enabled': true}}};
    expect(f.value(f.normalized(r), ['tls', 'utls', 'fingerprint']), 'chrome');
    final plain = <String, dynamic>{'type': 'vless', 'tls': {'enabled': true, 'utls': {'enabled': true}}};
    expect(f.normalized(plain)['tls'], {'enabled': true}, reason: 'uTLS without a fingerprint is removed');
    final wg = <String, dynamic>{'type': 'wireguard', 'peers': [{'address': 'a', 'port': 1}, <String, dynamic>{}]};
    f.set(wg, ['peers', '1', 'port'], 5);
    f.set(wg, ['peers', '1', 'port'], null);
    expect((f.normalized(wg)['peers'] as List).length, 1);
  });

  test('wireguard and openconnect are checked as endpoints, the rest as outbounds', () {
    expect(f.wrapped({'type': 'wireguard'}), contains('"endpoints"'));
    expect(f.wrapped({'type': 'openconnect'}), contains('"endpoints"'));
    expect(f.wrapped({'type': 'vless'}), contains('"outbounds"'));
    expect(f.wrapped({'type': 'vless'}), contains('"tag":"edit"'));
  });

  test('every protocol has a blank form with sections and no field without a title or a path', () {
    for (final k in f.order) {
      final secs = f.sections(k);
      expect(secs, isNotEmpty, reason: k);
      for (final s in secs) {
        for (final fl in s.fields) {
          expect(fl.title, isNotEmpty);
          expect(fl.path, isNotEmpty);
        }
      }
      expect(f.blank(k)['type'], k);
    }
  });
}

void forcedTests() {
  test('a subscription forces its settings where the protocol has them, and nowhere else', () {
    final vless = <String, dynamic>{'type': 'vless', 'server': 'a', 'server_port': 1, 'uuid': 'u', 'tls': {'enabled': true}};
    final out = f.applyForced(vless, udpRelay: 'off', allowInsecure: 'on', tcpFastOpen: 'on');
    expect(out['network'], 'tcp');
    expect(f.boolean(out, ['tls', 'insecure']), isTrue);
    expect(out['tcp_fast_open'], true);
    expect(f.applyForced(out, udpRelay: 'on', allowInsecure: 'off', tcpFastOpen: 'off').keys, isNot(containsAll(['network', 'tcp_fast_open'])));
    // Hysteria2 is QUIC: no TCP Fast Open, no UDP relay switch.
    final hy = f.applyForced({'type': 'hysteria2', 'server': 'a', 'server_port': 1, 'password': 'p', 'tls': {'enabled': true}}, udpRelay: 'off', tcpFastOpen: 'on');
    expect(hy.containsKey('network'), isFalse);
    expect(hy.containsKey('tcp_fast_open'), isFalse);
    // Reality has no certificate to skip checking.
    final reality = f.applyForced({'type': 'vless', 'tls': {'enabled': true, 'reality': {'enabled': true}}}, allowInsecure: 'on');
    expect(f.boolean(reality, ['tls', 'insecure']), isFalse);
    // Nothing asked: nothing changed (the hash of an unchanged answer stays the same).
    expect(f.applyForced(vless), vless);
  });
}
