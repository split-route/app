import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/server_risk.dart';

void main() {
  List<ServerRisk> of(String protocol, Map<String, Object?> o) => serverRisks(protocol, jsonEncode({'type': protocol, 'server': 'a.example', ...o}));
  const tls = {'enabled': true}, insecure = {'enabled': true, 'insecure': true};

  test('a certificate that is not checked, unless the key is', () {
    expect(of('vless', {'tls': insecure}), [ServerRisk.identity]);
    expect(of('hysteria2', {'tls': {'insecure': true}}), [ServerRisk.identity], reason: 'it always has TLS');
    expect(of('ikev2', {'eap_tls': {'insecure': true}}), [ServerRisk.identity]);
    expect(of('trojan', {'tls': tls}), isEmpty);
    expect(of('vless', {'tls': {...insecure, 'reality': {'enabled': true}}}), isEmpty);
    expect(of('trojan', {'tls': {...insecure, 'certificate_public_key_sha256': ['abc']}}), isEmpty);
  });

  test('an SSH server whose key is not known', () {
    expect(of('ssh', {}), [ServerRisk.identity]);
    expect(of('ssh', {'host_key': ['ssh-ed25519 AAAA']}), isEmpty);
  });

  test('no encryption', () {
    for (final p in ['vless', 'trojan', 'http', 'socks']) {
      expect(of(p, {}), [ServerRisk.plain], reason: p);
    }
    expect(of('vless', {'tls': {'enabled': false, 'insecure': true}}), [ServerRisk.plain], reason: 'no certificate to check');
    expect(of('vmess', {'security': 'auto'}), isEmpty);
    expect(of('vmess', {'security': 'zero'}), [ServerRisk.plain]);
    expect(of('vmess', {'security': 'none', 'tls': tls}), isEmpty);
    expect(of('shadowsocks', {'method': 'none'}), [ServerRisk.plain]);
    expect(of('shadowsocks', {'method': 'none', 'plugin': 'v2ray-plugin', 'plugin_opts': 'tls;host=a.example'}), isEmpty);
  });

  test('ciphers from before AEAD', () {
    for (final m in ['rc4-md5', 'aes-256-cfb', 'aes-128-ctr', 'chacha20-ietf']) {
      expect(of('shadowsocks', {'method': m}), [ServerRisk.weak], reason: m);
    }
    for (final m in ['aes-128-gcm', 'chacha20-ietf-poly1305', '2022-blake3-aes-128-gcm']) {
      expect(of('shadowsocks', {'method': m}), isEmpty, reason: m);
    }
  });

  test('nobody is between this device and itself; what is not JSON is left to the service', () {
    expect(of('socks', {'server': '127.0.0.1'}), isEmpty);
    expect(of('socks', {'server': 'localhost'}), isEmpty);
    expect(of('socks', {'server': '192.168.1.5'}), [ServerRisk.plain]);
    expect(serverRisks('openvpn', 'client\nremote a.example 443 tcp\n'), isEmpty);
    expect(of('wireguard', {}), isEmpty);
  });

  test('a subscription address that is not encrypted', () {
    expect(plainAddress('http://a.example/sub'), isTrue);
    expect(plainAddress('HTTP://a.example/sub'), isTrue);
    expect(plainAddress('https://a.example/sub'), isFalse);
    expect(plainAddress('http://127.0.0.1:8080/sub'), isFalse);
    expect(plainAddress(''), isFalse);
  });
}
