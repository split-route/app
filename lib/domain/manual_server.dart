import 'dart:convert';

/// The one outbound a hand-typed server becomes, as a sing-box JSON the core's importer reads and checks (the same path as an
/// import: its checks and refusals apply). Only the protocols with a simple address and secret form are built here; the rest
/// come from share links or a configuration.
String manualOutbound(String type, String name, String address, int port, String secret) {
  final tag = name.isEmpty ? address : name;
  final tls = {'enabled': true, 'server_name': address};
  final base = {'tag': tag, 'server': address, 'server_port': port};
  final Map<String, dynamic> o = switch (type) {
    'VLESS' => {...base, 'type': 'vless', 'uuid': secret, 'tls': tls},
    'VMess' => {...base, 'type': 'vmess', 'uuid': secret, 'security': 'auto', 'tls': tls},
    'Trojan' => {...base, 'type': 'trojan', 'password': secret, 'tls': tls},
    'Shadowsocks' => {...base, 'type': 'shadowsocks', 'method': 'chacha20-ietf-poly1305', 'password': secret},
    'Hysteria2' => {...base, 'type': 'hysteria2', 'password': secret, 'tls': tls},
    'SOCKS' => {...base, 'type': 'socks', if (secret.isNotEmpty) 'password': secret},
    'HTTP' => {...base, 'type': 'http', if (secret.isNotEmpty) 'password': secret},
    _ => {...base, 'type': type.toLowerCase()},
  };
  return jsonEncode({
    'outbounds': [o]
  });
}
