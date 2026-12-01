import 'dart:convert';

/// The protocol's own name (`VLESS`, `Hysteria2`), for a menu of types.
String protocolName(String protocol) => describeProtocol(protocol, 'null').split(' · ').first;

/// What the server row shows under the name: `VLESS · Reality`, `Hysteria2`, `WireGuard`.
String describeProtocol(String protocol, String options) {
  const names = {
    'vless': 'VLESS',
    'vmess': 'VMess',
    'trojan': 'Trojan',
    'shadowsocks': 'Shadowsocks',
    'hysteria2': 'Hysteria2',
    'hysteria': 'Hysteria',
    'tuic': 'TUIC',
    'anytls': 'AnyTLS',
    'socks': 'SOCKS',
    'http': 'HTTP',
    'ssh': 'SSH',
    'snell': 'Snell',
    'wireguard': 'WireGuard',
    'openvpn': 'OpenVPN',
    'openconnect': 'OpenConnect',
  };
  final name = names[protocol] ?? protocol;
  if (protocol == 'openvpn') return name;
  try {
    final o = jsonDecode(options);
    if (o is Map) {
      final tls = o['tls'];
      if (tls is Map && tls['reality'] is Map && (tls['reality'] as Map)['enabled'] == true) return '$name · Reality';
      final t = o['transport'];
      if (t is Map && t['type'] is String) {
        final type = t['type'] as String;
        return '$name · ${const {'ws': 'WS', 'grpc': 'gRPC', 'http': 'HTTP', 'httpupgrade': 'HTTPUpgrade', 'quic': 'QUIC'}[type] ?? type}';
      }
      if (const {'vless', 'vmess', 'trojan'}.contains(protocol)) return '$name · TCP';
    }
  } catch (_) {}
  return name;
}

/// The flag of a two-letter country code. `XC` (behind a CDN: the edge isn't the server) is a cloud, and unknown is empty.
String flagOf(String country) {
  if (country == 'XC') return '☁️';
  if (country.length != 2 || !RegExp(r'^[A-Za-z]{2}$').hasMatch(country)) return '';
  final up = country.toUpperCase();
  return String.fromCharCodes([for (final c in up.codeUnits) 0x1F1E6 + c - 0x41]);
}
