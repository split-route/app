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

/// The flag of a two-letter country code. `XC` (behind a CDN: the edge isn't the server) and unknown are empty.
String flagOf(String country) {
  if (country == 'XC') return '';
  if (country.length != 2 || !RegExp(r'^[A-Za-z]{2}$').hasMatch(country)) return '';
  final up = country.toUpperCase();
  return String.fromCharCodes([for (final c in up.codeUnits) 0x1F1E6 + c - 0x41]);
}

/// The country code a flag emoji spells (two regional indicator letters), or null for anything else.
String? flagEmojiCode(String emoji) {
  final r = emoji.runes.toList();
  if (r.length != 2 || !r.every((c) => c >= 0x1F1E6 && c <= 0x1F1FF)) {
    return null;
  }
  return String.fromCharCodes([for (final c in r) 0x41 + c - 0x1F1E6]);
}

/// A name that starts with a flag emoji names its own country: a country flag (two regional indicator letters) or a regional one
/// (England, Scotland, Wales: a black flag, tag letters and a cancel tag). Gives the flag as it is and the name without it and the space
/// after it. Null when the name has no leading flag, or is only a flag (it keeps its name).
({String flag, String name})? leadingFlag(String name) {
  final r = name.trimLeft().runes.toList();
  var n = 0;
  if (r.length >= 2 && r.take(2).every((c) => c >= 0x1F1E6 && c <= 0x1F1FF)) {
    n = 2;
  } else if (r.isNotEmpty && r[0] == 0x1F3F4) {
    // Tag letters (U+E0020..U+E007E) up to the cancel tag U+E007F.
    var i = 1;
    while (i < r.length && r[i] >= 0xE0020 && r[i] <= 0xE007E) {
      i++;
    }
    if (i > 1 && i < r.length && r[i] == 0xE007F) n = i + 1;
  }
  if (n == 0) return null;
  final rest = String.fromCharCodes(r.skip(n)).trim();
  return rest.isEmpty ? null : (flag: String.fromCharCodes(r.take(n)), name: rest);
}
