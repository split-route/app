import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/share_export.dart';

// The expected links were checked once against the core's parser (`importers/links`): each one parses back to exactly these options.
void main() {
  test('a NaiveProxy link, and none when the server needs its own certificate', () {
    final o = {'type': 'naive', 'server': 'a.example.com', 'server_port': 443, 'username': 'us@er', 'password': 'p:w', 'extra_headers': {'X-A': 'b'}, 'tls': {'enabled': true, 'server_name': 's.com'}};
    expect(shareLink('n', o), 'naive+https://us%40er:p%3Aw@a.example.com:443?sni=s.com&extra-headers=X-A%3A+b#n');
    expect(shareLink('n', {...o, 'quic': true, 'tls': {'enabled': true}, 'extra_headers': null}), 'naive+quic://us%40er:p%3Aw@a.example.com:443#n');
    expect(shareLink('n', {...o, 'tls': {'enabled': true, 'certificate': ['x']}}), isNull);
  });

  test('links carry what the core parser reads back', () {
    expect(
      shareLink('r g', {
        'type': 'vless', 'server': '1.2.3.4', 'server_port': 443, 'uuid': 'u-1', 'flow': 'xtls-rprx-vision',
        'tls': {'enabled': true, 'server_name': 'a.com', 'utls': {'enabled': true, 'fingerprint': 'chrome'}, 'reality': {'enabled': true, 'public_key': 'PBK', 'short_id': 'ab'}},
        'transport': {'type': 'grpc', 'service_name': 'svc'},
      }),
      'vless://u-1@1.2.3.4:443?encryption=none&flow=xtls-rprx-vision&security=reality&sni=a.com&fp=chrome&pbk=PBK&sid=ab&type=grpc&serviceName=svc#r%20g',
    );
    expect(
      shareLink('w', {
        'type': 'vless', 'server': '2001:db8::1', 'server_port': 8443, 'uuid': 'u-2',
        'tls': {'enabled': true, 'server_name': 'b.com', 'alpn': ['h2', 'http/1.1'], 'insecure': true},
        'transport': {'type': 'ws', 'path': '/p', 'headers': {'Host': 'h.com'}, 'max_early_data': 2048, 'early_data_header_name': 'Sec-WebSocket-Protocol'},
      }),
      'vless://u-2@[2001:db8::1]:8443?encryption=none&security=tls&sni=b.com&alpn=h2%2Chttp%2F1.1&allowInsecure=1&type=ws&path=%2Fp%3Fed%3D2048&host=h.com#w',
    );
    expect(
      shareLink('trojan', {'type': 'trojan', 'server': 't.com', 'server_port': 443, 'password': 'p@ss:w/rd %+', 'tls': {'enabled': true, 'server_name': 't.com'}}),
      'trojan://p%40ss%3Aw%2Frd%20%25%2B@t.com:443?security=tls&sni=t.com&type=tcp#trojan',
    );
    expect(
      shareLink('ss', {'type': 'shadowsocks', 'server': 's.com', 'server_port': 8388, 'method': '2022-blake3-aes-128-gcm', 'password': 'AbC+/dEf=='}),
      'ss://2022-blake3-aes-128-gcm:AbC%2B%2FdEf%3D%3D@s.com:8388#ss',
    );
    expect(
      shareLink('hy2', {
        'type': 'hysteria2', 'server': 'h.com', 'server_port': 443, 'password': 'a:b',
        'tls': {'enabled': true, 'server_name': 'h.com', 'insecure': true, 'alpn': ['h3']},
        'obfs': {'type': 'salamander', 'password': 'ob'}, 'server_ports': ['20000:30000', '40000'],
      }),
      'hysteria2://a%3Ab@h.com:443/?sni=h.com&alpn=h3&insecure=1&obfs=salamander&obfs-password=ob&mport=20000-30000%2C40000#hy2',
    );
  });

  test('no link where it would lose a protection or a transport', () {
    const tls = {'enabled': true, 'server_name': 'v.com', 'reality': {'enabled': true, 'public_key': 'K'}};
    expect(shareLink('x', {'type': 'vmess', 'server': 'v.com', 'server_port': 443, 'uuid': 'u', 'tls': tls}), isNull);
    expect(shareLink('x', {'type': 'vless', 'server': 'v.com', 'server_port': 443, 'uuid': 'u', 'transport': {'type': 'quic'}}), isNull);
    expect(shareLink('x', {'type': 'trojan', 'server': 'v.com', 'server_port': 443, 'password': 'p', 'shadowtls': {'version': 3}}), isNull);
    expect(shareLink('x', {'type': 'socks', 'server': 'v.com', 'server_port': 1080}), isNull);
  });

  test('a WireGuard server as wg-quick', () {
    expect(
      wireGuardConf({
        'type': 'wireguard', 'private_key': 'PRIV=', 'address': ['10.0.0.2/32'],
        'peers': [{'address': '2001:db8::9', 'port': 51820, 'public_key': 'PUB=', 'persistent_keepalive_interval': 25}],
      }),
      '[Interface]\nPrivateKey = PRIV=\nAddress = 10.0.0.2/32\n\n[Peer]\nPublicKey = PUB=\nAllowedIPs = 0.0.0.0/0, ::/0\n'
      'Endpoint = [2001:db8::9]:51820\nPersistentKeepalive = 25\n',
    );
  });
}
