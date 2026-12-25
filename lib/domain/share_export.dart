import 'dart:convert';

import 'server_form.dart' show endpointKinds, kindOf;

/// A server's sing-box options written out the way other apps import them: a share link, a wg-quick file, a sing-box JSON.
///
/// A link is the inverse of the core's parser (`importers/links`) and carries only what that parser reads, so a link made here
/// imports here again. Like the parser it fails closed: when a setting that keeps the connection private (Reality, ECH, ShadowTLS)
/// or a transport has no place in the link, there is no link, instead of one for a weaker server. Settings a link has no word for
/// and that only tune the connection (multiplex, bandwidth, TCP Fast Open) are left out.
typedef Json = Map<String, dynamic>;

/// A sing-box "listable" value (one string, or a list of them) as a list.
List<String> _strs(Object? v) => v is List ? [for (final x in v) '$x'] : (v is String && v.isNotEmpty ? [v] : const []);

/// The protocols that have a share link.
const linkProtocols = {'vless', 'vmess', 'trojan', 'shadowsocks', 'hysteria2', 'tuic', 'anytls', 'naive'};

/// The share link of a server named [name] with options [o], or null when [o] can't be said as one.
String? shareLink(String name, Json o) {
  final host = o['server'], port = o['server_port'];
  if (host is! String || host.isEmpty || port is! int || o['shadowtls'] != null) return null;
  final hp = '${host.contains(':') ? '[$host]' : host}:$port';
  String link(String scheme, String user, Map<String, String> q, {String sep = ''}) {
    q.removeWhere((_, v) => v.isEmpty);
    final query = q.isEmpty ? '' : '$sep?${Uri(queryParameters: q).query}';
    return '$scheme://$user@$hp$query#${Uri.encodeComponent(name)}';
  }

  String s(Object? v) => v is String ? v : (v is num ? '$v' : '');
  final enc = Uri.encodeComponent;
  switch (o['type']) {
    case 'vless':
      final tls = _tls(o, 'allowInsecure', reality: true, ech: true), tr = _transport(o['transport']);
      if (tls == null || tr == null || s(o['uuid']).isEmpty) return null;
      return link('vless', enc(s(o['uuid'])), {'encryption': 'none', 'flow': s(o['flow']), ...tls, ...tr});
    case 'trojan':
      final tls = _tls(o, 'allowInsecure', reality: true, ech: true), tr = _transport(o['transport']);
      if (tls == null || tr == null || s(o['password']).isEmpty) return null;
      return link('trojan', enc(s(o['password'])), {...tls, ...tr});
    case 'vmess':
      // v2rayN's form: base64 of a JSON object. Its TLS has no Reality and no ECH.
      final tls = _tls(o, 'allowInsecure'), tr = _transport(o['transport']);
      if (tls == null || tr == null || s(o['uuid']).isEmpty) return null;
      final j = {
        'v': '2',
        'ps': name,
        'add': host,
        'port': '$port',
        'id': s(o['uuid']),
        'aid': '${o['alter_id'] ?? 0}',
        'scy': s(o['security']).isEmpty ? 'auto' : s(o['security']),
        'net': tr['type'] == 'http' ? 'h2' : tr['type']!,
        'type': 'none',
        'host': tr['host'] ?? '',
        'path': tr['type'] == 'grpc' ? tr['serviceName']! : (tr['path'] ?? ''),
        'tls': tls['security'] == 'none' ? '' : 'tls',
        'sni': tls['sni'] ?? '',
        'alpn': tls['alpn'] ?? '',
        'fp': tls['fp'] ?? '',
        if (tls['allowInsecure'] != null) 'allowInsecure': '1',
      };
      return 'vmess://${base64Encode(utf8.encode(jsonEncode(j)))}';
    case 'shadowsocks':
      final method = s(o['method']), pw = s(o['password']);
      if (method.isEmpty) return null;
      // SIP002: base64url of method:password, but percent-encoded for the 2022 ciphers (their keys are base64 already).
      final user = method.startsWith('2022-') ? '${enc(method)}:${enc(pw)}' : base64Url.encode(utf8.encode('$method:$pw')).replaceAll('=', '');
      final plugin = s(o['plugin']);
      if (plugin.isNotEmpty && plugin != 'obfs-local' && plugin != 'v2ray-plugin') return null;
      final opts = s(o['plugin_opts']);
      return link('ss', user, {'plugin': plugin.isEmpty ? '' : (opts.isEmpty ? plugin : '$plugin;$opts')}, sep: '/');
    case 'hysteria2':
      final tls = _tls(o, 'insecure', fingerprint: false);
      if (tls == null) return null;
      final obfs = o['obfs'];
      if (obfs is Map && obfs['type'] != 'salamander') return null;
      final ports = [for (final p in _strs(o['server_ports'])) p.replaceAll(':', '-')];
      return link('hysteria2', enc(s(o['password'])), {
        ...tls..remove('security'),
        if (obfs is Map) 'obfs': 'salamander',
        if (obfs is Map) 'obfs-password': s(obfs['password']),
        'mport': ports.join(','),
      }, sep: '/');
    case 'tuic':
      final tls = _tls(o, 'allow_insecure', fingerprint: false);
      if (tls == null || s(o['uuid']).isEmpty) return null;
      return link('tuic', '${enc(s(o['uuid']))}:${enc(s(o['password']))}', {
        'congestion_control': s(o['congestion_control']),
        'udp_relay_mode': s(o['udp_relay_mode']),
        ...tls..remove('security'),
      });
    case 'anytls':
      final tls = _tls(o, 'insecure');
      if (tls == null || s(o['password']).isEmpty) return null;
      return link('anytls', enc(s(o['password'])), {...tls..remove('security')});
    case 'naive':
      final t = o['tls'], h = o['extra_headers'];
      if (t is! Map || t['certificate'] != null || t['ech'] != null) return null;
      return link(o['quic'] == true ? 'naive+quic' : 'naive+https', '${enc(s(o['username']))}:${enc(s(o['password']))}', {
        'sni': s(t['server_name']),
        if (h is Map) 'extra-headers': [for (final e in h.entries) for (final v in _strs(e.value)) '${e.key}: $v'].join('\r\n'),
      });
  }
  return null;
}

/// The link's TLS parameters (`security=none` without TLS), or null when [o]'s TLS has something the link can't hold.
Map<String, String>? _tls(Json o, String insecureKey, {bool reality = false, bool ech = false, bool fingerprint = true}) {
  final t = o['tls'];
  if (t is! Map || t['enabled'] != true) return {'security': 'none'};
  final r = t['reality'], e = t['ech'], u = t['utls'];
  final hasReality = r is Map && r['enabled'] == true, hasEch = e is Map && e['enabled'] == true;
  if ((hasReality && !reality) || (hasEch && !ech)) return null;
  final q = <String, String>{
    'security': hasReality ? 'reality' : 'tls',
    'sni': '${t['server_name'] ?? ''}',
    'alpn': _strs(t['alpn']).join(','),
    if (t['insecure'] == true) insecureKey: '1',
    if (fingerprint && u is Map && u['enabled'] == true) 'fp': '${u['fingerprint'] ?? ''}',
    if (hasReality) 'pbk': '${r['public_key'] ?? ''}',
    if (hasReality) 'sid': '${r['short_id'] ?? ''}',
  };
  if (hasEch) {
    final pem = _strs(e['config']).join('\n');
    if (pem.isNotEmpty) {
      // The PEM's base64 body (the parser makes the PEM again).
      q['ech'] = pem.split('\n').map((l) => l.trim()).where((l) => !l.startsWith('-----')).join();
    } else {
      // The engine looks the keys up itself; the resolver in the link is only the form other apps expect.
      q['ech'] = '${e['query_server_name'] ?? ''}+https://cloudflare-dns.com/dns-query';
    }
  }
  q.removeWhere((_, v) => v.isEmpty);
  return q;
}

/// The link's transport parameters, or null for one a link can't name (QUIC) or a WebSocket early data the parser can't read back.
Map<String, String>? _transport(Object? t) {
  if (t == null) return {'type': 'tcp'};
  if (t is! Map) return null;
  String first(Object? v) => v is List ? (v.isEmpty ? '' : '${v.first}') : '${v ?? ''}';
  final out = switch (t['type']) {
    'ws' => () {
      var path = '${t['path'] ?? ''}';
      final ed = t['max_early_data'];
      if (ed is int && ed > 0) {
        if (t['early_data_header_name'] != 'Sec-WebSocket-Protocol') return null;
        path += '${path.contains('?') ? '&' : '?'}ed=$ed';
      }
      final headers = t['headers'];
      return {'type': 'ws', 'path': path, 'host': headers is Map ? first(headers['Host']) : ''};
    }(),
    'grpc' => {'type': 'grpc', 'serviceName': '${t['service_name'] ?? ''}'},
    'http' => {'type': 'http', 'host': _strs(t['host']).join(','), 'path': '${t['path'] ?? ''}'},
    'httpupgrade' => {'type': 'httpupgrade', 'host': '${t['host'] ?? ''}', 'path': '${t['path'] ?? ''}'},
    _ => null,
  };
  return out?..removeWhere((k, v) => v.isEmpty && k != 'serviceName');
}

/// A wg-quick configuration of a WireGuard server, or null when [o] isn't one. `reserved` has no wg-quick key and is left out.
String? wireGuardConf(Json o) {
  final peers = o['peers'];
  if (o['type'] != 'wireguard' || peers is! List || peers.isEmpty) return null;
  String list(Object? v) => _strs(v).join(', ');
  final b = StringBuffer('[Interface]\nPrivateKey = ${o['private_key'] ?? ''}\nAddress = ${list(o['address'])}\n');
  if (o['listen_port'] != null) b.writeln('ListenPort = ${o['listen_port']}');
  if (o['mtu'] != null) b.writeln('MTU = ${o['mtu']}');
  for (final p in peers.whereType<Map<String, dynamic>>()) {
    final host = '${p['address'] ?? ''}';
    b
      ..writeln()
      ..writeln('[Peer]')
      ..writeln('PublicKey = ${p['public_key'] ?? ''}');
    if ('${p['pre_shared_key'] ?? ''}'.isNotEmpty) b.writeln('PresharedKey = ${p['pre_shared_key']}');
    // sing-box routes everything through a peer without allowed IPs; wg-quick needs them said.
    final allowed = list(p['allowed_ips']);
    b
      ..writeln('AllowedIPs = ${allowed.isEmpty ? '0.0.0.0/0, ::/0' : allowed}')
      ..writeln('Endpoint = ${host.contains(':') ? '[$host]' : host}:${p['port']}');
    if (p['persistent_keepalive_interval'] != null) b.writeln('PersistentKeepalive = ${p['persistent_keepalive_interval']}');
  }
  return b.toString();
}

/// A sing-box configuration holding only this server, tagged with its name: what the app's own import reads back.
String singBoxJson(String name, Json o) {
  final endpoint = endpointKinds.contains(kindOf('${o['type']}'));
  return const JsonEncoder.withIndent('  ').convert({
    endpoint ? 'endpoints' : 'outbounds': [
      {'tag': name, ...o},
    ],
  });
}

/// [name] as a file name on every platform.
String fileNameOf(String name, String ext) {
  final base = name.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_').trim();
  return '${base.isEmpty ? 'server' : base}.$ext';
}
