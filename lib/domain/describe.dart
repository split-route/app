import 'dart:convert';

/// The protocols that are a login session of their own: loaded only when used, and never a member of Auto.
const sessionProtocols = {'openvpn', 'openconnect', 'sstp', 'ikev2', 'ikev1'};

/// Whether a server signs in with a user name and a password, which are never in its [options] (OpenVPN's profile is checked by the
/// service instead). One that signs in with a certificate or a pre-shared key does not.
bool needsSignIn(String protocol, String options) {
  if (!sessionProtocols.contains(protocol) || protocol == 'openvpn') return false;
  try {
    final o = jsonDecode(options) as Map;
    final tls = o['tls'];
    return switch (protocol) {
      'openconnect' => !(tls is Map && tls['client_certificate'] != null),
      'ikev2' => !const ['pre_shared_key', 'client_certificate', 'eap_tls'].any(o.containsKey),
      'ikev1' => o['xauth'] != false,
      _ => !o.containsKey('eap_tls'),
    };
  } catch (_) {
    return true;
  }
}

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
    'masque': 'MASQUE',
    'naive': 'NaiveProxy',
    'openvpn': 'OpenVPN',
    'openconnect': 'OpenConnect',
    'sstp': 'SSTP',
    'ikev2': 'IKEv2',
    'ikev1': 'IKEv1',
    'warp': 'Cloudflare',
  };
  final name = names[protocol] ?? protocol;
  if (protocol == 'openvpn') return name;
  try {
    final o = jsonDecode(options);
    if (o is Map) {
      final tls = o['tls'];
      if (tls is Map && tls['reality'] is Map && (tls['reality'] as Map)['enabled'] == true) return '$name · Reality';
      if (protocol == 'naive') return o['quic'] == true ? '$name · QUIC' : name;
      if (o['realm'] is Map) return '$name · Realm';
      final t = o['transport'];
      if (protocol == 'ikev2') return t == 'tcp' ? '$name · TCP' : name;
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

/// Protocols that a newer one replaced: marked in the list, still there for old servers.
const deprecatedProtocols = {'ikev1', 'hysteria'};
