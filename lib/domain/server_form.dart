import 'dart:convert';

/// What the edit dialog shows for a server, by protocol: a port of the Swift app's `ServerForm`. The options are sing-box's own
/// JSON (the file the server was imported as); a field reads and writes one key by its path and nothing else, so what the dialog
/// doesn't show is kept exactly as it was, and the JSON tab shows and edits every key. Only what the engine runs is offered:
/// Xray-only transports (mKCP, XHTTP) and the keys the core refuses (`detour`, `*_path`...) are not here, and the service refuses
/// them in the JSON tab too. A field is only added after the real engine started with it (`TestNewProtocolsStart` in the core).
///
/// The titles and hints are sing-box's own names and short technical notes, in English in every language, like the rule builder's.
typedef Options = Map<String, dynamic>;

class Choice {
  const Choice(this.value, this.label);
  final String value, label;
}

enum Kind { text, secret, toggle, list, pem, map, int, choice, segmented, chips, stepper }

class Field {
  const Field(
    this.title,
    this.path,
    this.kind, {
    this.placeholder = '',
    this.hint,
    this.advanced = false,
    this.optional = false,
    this.ints = false,
    this.hostApart = false,
    this.choices = const [],
    this.chips = const [],
    this.range = (0, 0),
    this.start = 0,
    this.step = 1,
    this.visible = _always,
    this.read,
    this.apply,
  });
  final String title;
  final List<String> path;
  final Kind kind;
  final String placeholder;
  final String? hint;

  /// Shown under "Advanced", folded away until opened.
  final bool advanced;

  /// A secret that may stay empty (a SOCKS password, a pre-shared key).
  final bool optional;

  /// A list whose values are numbers (WireGuard's `reserved` is three bytes).
  final bool ints;

  /// A map of headers whose Host has a field of its own: the text leaves it out and a write keeps it.
  final bool hostApart;
  final List<Choice> choices;
  final List<String> chips;
  final (int, int) range;
  final int start, step;
  final bool Function(Options) visible;

  /// The value a choice shows when it isn't the key's own (the security is two keys).
  final String Function(Options)? read;

  /// How a chosen value is written when it isn't just the key (a transport starts again, so another type's keys go).
  final void Function(Options, String)? apply;
}

bool _always(Options _) => true;

enum Tab { connection, transport, security, json }

class Section {
  const Section(this.title, this.tab, this.fields);
  final String title;
  final Tab tab;
  final List<Field> fields;
}

// ───────────── reading and writing a path (a number in it is an index into a list: WireGuard's first peer is `peers`, `0`)

dynamic value(Options o, List<String> path) {
  dynamic cur = o;
  for (final k in path) {
    if (cur is Map) {
      cur = cur[k];
    } else if (cur is List) {
      final i = int.tryParse(k);
      if (i == null || i < 0 || i >= cur.length) return null;
      cur = cur[i];
    } else {
      return null;
    }
  }
  return cur;
}

String string(Options o, List<String> path) {
  final v = value(o, path);
  if (v is String) return v;
  if (v is num) return v.toString();
  return '';
}

/// On: true, or an object that is enabled (`udp_over_tcp` is either).
bool boolean(Options o, List<String> path) {
  final v = value(o, path);
  if (v is bool) return v;
  if (v is Map) return v['enabled'] == true;
  return false;
}

List<String> listOf(Options o, List<String> path) {
  final v = value(o, path);
  if (v is List) return [for (final x in v) if (x is String || x is num) '$x'];
  if (v is String) return [v];
  return const [];
}

String listText(Options o, List<String> path) => listOf(o, path).join(', ');
String pemText(Options o, List<String> path) => listOf(o, path).join('\n');

bool _isHost(String k) => k.toLowerCase() == 'host';

/// A map of headers as text, one "Name: value" a line; a header with several values is a line for each. [hostApart] leaves Host out.
String headersText(Options o, List<String> path, {bool hostApart = false}) {
  final m = value(o, path);
  if (m is! Map) return '';
  final lines = <String>[];
  m.forEach((k, v) {
    if (hostApart && _isHost('$k')) return;
    for (final x in v is List ? v : [v]) {
      lines.add('$k: $x');
    }
  });
  return lines.join('\n');
}

/// The text back into the map: a name repeated makes a list of values; a line with no colon is not a header yet and is kept out.
void setHeaders(Options o, List<String> path, String text, {bool hostApart = false}) {
  final out = <String, dynamic>{};
  final old = value(o, path);
  if (hostApart && old is Map) {
    old.forEach((k, v) {
      if (_isHost('$k')) out['$k'] = v;
    });
  }
  for (final line in text.split('\n')) {
    final i = line.indexOf(':');
    if (i <= 0) continue;
    final k = line.substring(0, i).trim();
    final v = line.substring(i + 1).trim();
    if (k.isEmpty || (hostApart && _isHost(k))) continue;
    final cur = out[k];
    out[k] = cur == null ? v : (cur is List ? [...cur, v] : [cur, v]);
  }
  set(o, path, out.isEmpty ? null : out);
}

/// Sets the value at [path], creating the objects and lists on the way; null removes it and what it leaves empty.
void set(Options o, List<String> path, dynamic v) {
  final out = _put(o, path, 0, v);
  o
    ..clear()
    ..addAll(out is Map ? Map<String, dynamic>.from(out) : <String, dynamic>{});
}

dynamic _put(dynamic node, List<String> path, int at, dynamic v) {
  if (at == path.length) return v;
  final k = path[at];
  final i = int.tryParse(k);
  if (i != null) {
    final a = node is List ? [...node] : <dynamic>[];
    final child = _put(i < a.length ? a[i] : null, path, at + 1, v);
    if (child != null) {
      while (a.length <= i) {
        a.add(<String, dynamic>{});
      }
      a[i] = child;
    } else if (i < a.length) {
      a.removeAt(i);
    }
    return a.isEmpty ? null : a;
  }
  final d = node is Map ? Map<String, dynamic>.from(node) : <String, dynamic>{};
  final child = _put(d[k], path, at + 1, v);
  if (child != null) {
    d[k] = child;
  } else {
    d.remove(k);
  }
  return d.isEmpty ? null : d;
}

void setString(Options o, List<String> p, String s) => set(o, p, s.isEmpty ? null : s);

/// Digits only; empty removes the key.
void setInt(Options o, List<String> p, String s) {
  final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
  set(o, p, digits.isEmpty ? null : int.parse(digits.length > 9 ? digits.substring(0, 9) : digits));
}

/// A false switch removes its key: for every key here, absent means off.
void setBool(Options o, List<String> p, bool on) => set(o, p, on ? true : null);

void setList(Options o, List<String> p, String s, {bool ints = false}) {
  final items = [for (final x in s.split(',')) if (x.trim().isNotEmpty) x.trim()];
  // A number that isn't one yet stays text, so typing "1, 2" doesn't lose its place; `problem` refuses it before saving.
  set(o, p, items.isEmpty ? null : (ints ? [for (final x in items) int.tryParse(x) ?? x] : items));
}

void setPem(Options o, List<String> p, String s) {
  final lines = [for (final x in s.split('\n')) if (x.trim().isNotEmpty) x.trim()];
  set(o, p, lines.isEmpty ? null : lines);
}

void toggleChip(Options o, List<String> p, String v) {
  final l = [...listOf(o, p)];
  l.contains(v) ? l.remove(v) : l.add(v);
  set(o, p, l.isEmpty ? null : l);
}

void stepBy(Options o, Field f, int d) {
  final cur = value(o, f.path);
  if (cur is! int) {
    if (d > 0) set(o, f.path, f.start);
    return;
  }
  final next = cur + d * f.step;
  set(o, f.path, next < f.range.$1 ? null : (next > f.range.$2 ? f.range.$2 : next));
}

/// What a choice shows now.
String current(Field f, Options o) => f.read?.call(o) ?? string(o, f.path);

/// What the choice at [f] offers: its own, plus the current value when the options hold one it doesn't list.
List<Choice> choicesOf(Field f, Options o) {
  final cur = current(f, o);
  return cur.isEmpty || f.choices.any((c) => c.value == cur) ? f.choices : [...f.choices, Choice(cur, cur)];
}

/// The ALPN values to offer: the table's, then any the options hold.
List<String> chipValues(Field f, Options o) {
  final held = listOf(o, f.path);
  return [...f.chips, for (final h in held) if (!f.chips.contains(h)) h];
}

void choose(Field f, String v, Options o) => f.apply != null ? f.apply!(o, v) : setString(o, f.path, v);

// ───────────── the fields

List<Choice> _c(List<(String, String)> p) => [for (final e in p) Choice(e.$1, e.$2)];
List<Choice> _same(List<String> v) => [for (final x in v) Choice(x, x)];
List<Choice> _withDefault(List<String> v, [String label = 'Default']) => [Choice('', label), for (final x in v) Choice(x, x)];

final _networks = _c([('', 'TCP'), ('ws', 'WebSocket'), ('http', 'HTTP/2'), ('grpc', 'gRPC'), ('httpupgrade', 'HTTPUpgrade'), ('quic', 'QUIC')]);

final _packetEncoding = Field('Packet encoding', ['packet_encoding'], Kind.choice, choices: _c([('', 'None'), ('xudp', 'xudp'), ('packetaddr', 'packetaddr')]), advanced: true);

/// Every protocol the dialog edits, in the order the Type menu lists them.
const order = ['vless', 'vmess', 'trojan', 'shadowsocks', 'hysteria2', 'tuic', 'anytls', 'hysteria', 'socks', 'http', 'ssh', 'snell', 'wireguard', 'openconnect'];
const _alwaysTls = {'hysteria2', 'tuic', 'anytls', 'hysteria'};
const _optionalTls = {'vless', 'vmess', 'trojan', 'http'};
const _tcpBased = {'vless', 'vmess', 'trojan', 'shadowsocks', 'socks', 'http', 'ssh', 'snell'};
const _multiplexed = {'vless', 'vmess', 'trojan', 'shadowsocks'};
const _withNetwork = {'vless', 'vmess', 'trojan', 'shadowsocks', 'socks', 'snell'};
const shadowTlsKinds = {'shadowsocks', 'vmess', 'trojan', 'vless'};
const maxPeers = 4;

bool tlsOn(String kind, Options o) => _alwaysTls.contains(kind) || (_optionalTls.contains(kind) && boolean(o, ['tls', 'enabled']));

List<Section> sections(String kind) {
  if (!order.contains(kind)) return const [];
  final List<Field> main;
  if (kind == 'wireguard') {
    main = _wireguard();
  } else if (kind == 'openconnect') {
    main = _openConnect();
  } else {
    main = [
      const Field('Address', ['server'], Kind.text, placeholder: 'example.com'),
      const Field('Port', ['server_port'], Kind.int, placeholder: '443'),
      ..._credentials(kind),
    ];
  }
  return [
    Section('Server', Tab.connection, main),
    if (_optionalTls.contains(kind) || _alwaysTls.contains(kind)) Section('Security', Tab.security, _tls(kind)),
    if (const {'vless', 'vmess', 'trojan'}.contains(kind)) Section('Transport', Tab.transport, _transport()),
    if (kind == 'wireguard')
      for (var i = 1; i < maxPeers; i++) Section('Peer ${i + 1}', Tab.connection, _wireguardPeer(i)),
    if (shadowTlsKinds.contains(kind)) Section('ShadowTLS', Tab.security, _shadowTls(kind)),
    if (_multiplexed.contains(kind)) Section('Multiplex', Tab.connection, _multiplex()),
    if (_dial(kind).isNotEmpty) Section('Advanced', Tab.connection, _dial(kind)),
  ];
}

Field _secret(String title, List<String> path, {bool optional = false, String? hint, bool advanced = false}) =>
    Field(title, path, Kind.secret, optional: optional, hint: hint, advanced: advanced);

List<Field> _credentials(String kind) {
  Field mbps(String title, String key) => Field(title, [key], Kind.stepper, range: (1, 100000), start: 100, step: 10);
  switch (kind) {
    case 'vless':
      return [
        _secret('UUID', ['uuid']),
        Field('Flow', ['flow'], Kind.choice, choices: _c([('', 'None'), ('xtls-rprx-vision', 'xtls-rprx-vision')]), hint: 'xtls-rprx-vision needs TCP + TLS or Reality.'),
        _packetEncoding,
      ];
    case 'vmess':
      return [
        _secret('UUID', ['uuid']),
        Field('Encryption', ['security'], Kind.choice, choices: _same(['auto', 'none', 'zero', 'aes-128-gcm', 'chacha20-poly1305'])),
        const Field('Alter ID', ['alter_id'], Kind.stepper, range: (0, 65535), start: 0),
        _packetEncoding,
        const Field('Global padding', ['global_padding'], Kind.toggle, advanced: true),
        const Field('Authenticated length', ['authenticated_length'], Kind.toggle, advanced: true),
      ];
    case 'trojan':
      return [_secret('Password', ['password'])];
    case 'shadowsocks':
      return [
        Field('Method', ['method'], Kind.choice,
            choices: _same(['aes-128-gcm', 'aes-192-gcm', 'aes-256-gcm', 'chacha20-ietf-poly1305', 'xchacha20-ietf-poly1305', '2022-blake3-aes-128-gcm', '2022-blake3-aes-256-gcm', '2022-blake3-chacha20-poly1305', 'none'])),
        _secret('Password', ['password']),
        Field('Plugin', ['plugin'], Kind.choice, choices: _c([('', 'None'), ('obfs-local', 'obfs-local'), ('v2ray-plugin', 'v2ray-plugin')])),
        Field('Plugin options', ['plugin_opts'], Kind.text, placeholder: 'obfs=tls;obfs-host=example.com', visible: (o) => string(o, ['plugin']).isNotEmpty),
        const Field('UDP over TCP', ['udp_over_tcp'], Kind.toggle, advanced: true),
      ];
    case 'hysteria2':
      return [
        _secret('Password', ['password']),
        mbps('Upload (Mbps)', 'up_mbps'),
        mbps('Download (Mbps)', 'down_mbps'),
        Field('Obfuscation', ['obfs', 'type'], Kind.choice, choices: _c([('', 'None'), ('salamander', 'Salamander'), ('gecko', 'Gecko')]), apply: (o, v) {
          final password = string(o, ['obfs', 'password']);
          set(o, ['obfs'], v.isEmpty ? null : {'type': v, 'password': password});
        }),
        Field('Obfuscation password', ['obfs', 'password'], Kind.secret, visible: (o) => const {'salamander', 'gecko'}.contains(string(o, ['obfs', 'type']))),
        Field('Gecko min packet size', ['obfs', 'min_packet_size'], Kind.int, advanced: true, visible: (o) => string(o, ['obfs', 'type']) == 'gecko'),
        Field('Gecko max packet size', ['obfs', 'max_packet_size'], Kind.int, advanced: true, visible: (o) => string(o, ['obfs', 'type']) == 'gecko'),
        const Field('Port hopping', ['server_ports'], Kind.list, placeholder: '20000:30000', advanced: true),
        const Field('Hop interval', ['hop_interval'], Kind.text, placeholder: '30s', advanced: true),
        const Field('Hop interval (max)', ['hop_interval_max'], Kind.text, placeholder: '60s', advanced: true),
        Field('BBR profile', ['bbr_profile'], Kind.choice, choices: _withDefault(['conservative', 'standard', 'aggressive']), advanced: true),
        const Field('Brutal debug', ['brutal_debug'], Kind.toggle, advanced: true),
        const Field('Disable Chrome parrot', ['disable_chrome_parrot'], Kind.toggle, advanced: true),
      ];
    case 'tuic':
      return [
        _secret('UUID', ['uuid']),
        _secret('Password', ['password']),
        Field('Congestion control', ['congestion_control'], Kind.choice, choices: _withDefault(['cubic', 'new_reno', 'bbr'])),
        Field('UDP relay mode', ['udp_relay_mode'], Kind.choice, choices: _withDefault(['native', 'quic'])),
        const Field('UDP over stream', ['udp_over_stream'], Kind.toggle, advanced: true),
        const Field('Zero-RTT handshake', ['zero_rtt_handshake'], Kind.toggle, advanced: true),
        const Field('Heartbeat', ['heartbeat'], Kind.text, placeholder: '10s', advanced: true),
      ];
    case 'anytls':
      return [
        _secret('Password', ['password']),
        const Field('Idle check interval', ['idle_session_check_interval'], Kind.text, placeholder: '30s', advanced: true),
        const Field('Idle timeout', ['idle_session_timeout'], Kind.text, placeholder: '30s', advanced: true),
        const Field('Minimum idle sessions', ['min_idle_session'], Kind.stepper, range: (0, 1000), start: 1, advanced: true),
        const Field('Client metadata', ['client_metadata'], Kind.text, advanced: true),
      ];
    case 'hysteria':
      return [
        _secret('Auth string', ['auth_str'], optional: true),
        mbps('Upload (Mbps)', 'up_mbps'),
        mbps('Download (Mbps)', 'down_mbps'),
        _secret('Obfuscation password', ['obfs'], optional: true),
        const Field('Port hopping', ['server_ports'], Kind.list, placeholder: '20000:30000', advanced: true),
        const Field('Hop interval', ['hop_interval'], Kind.text, placeholder: '30s', advanced: true),
        const Field('Receive window (connection)', ['recv_window_conn'], Kind.int, placeholder: 'Default', advanced: true),
        const Field('Receive window', ['recv_window'], Kind.int, placeholder: 'Default', advanced: true),
        const Field('Disable MTU discovery', ['disable_mtu_discovery'], Kind.toggle, advanced: true),
      ];
    case 'socks':
      return [
        Field('Version', ['version'], Kind.choice, choices: _c([('', '5'), ('4a', '4a'), ('4', '4')])),
        const Field('Username', ['username'], Kind.text, placeholder: 'Optional'),
        _secret('Password', ['password'], optional: true),
        const Field('UDP over TCP', ['udp_over_tcp'], Kind.toggle, advanced: true),
      ];
    case 'http':
      return [
        const Field('Username', ['username'], Kind.text, placeholder: 'Optional'),
        _secret('Password', ['password'], optional: true),
        const Field('Path', ['path'], Kind.text, placeholder: '/', advanced: true),
      ];
    case 'ssh':
      return [
        const Field('User', ['user'], Kind.text, placeholder: 'root'),
        _secret('Password', ['password'], optional: true, hint: 'Or a private key, in the JSON tab.'),
        _secret('Key passphrase', ['private_key_passphrase'], optional: true),
        const Field('Host keys', ['host_key'], Kind.list, placeholder: 'ssh-ed25519 AAAA…', advanced: true),
        const Field('Host key algorithms', ['host_key_algorithms'], Kind.list, placeholder: 'ssh-ed25519', advanced: true),
        const Field('Client version', ['client_version'], Kind.text, placeholder: 'SSH-2.0-OpenSSH_9.0', advanced: true),
        const Field('Ciphers', ['cipher'], Kind.list, advanced: true),
        const Field('MACs', ['mac'], Kind.list, advanced: true),
        const Field('Key exchange', ['kex_algorithm'], Kind.list, advanced: true),
      ];
    case 'snell':
      return [
        // The version is a number in the options and a string in the control.
        Field('Version', ['version'], Kind.choice, choices: _same(['4', '6']), apply: (o, v) => set(o, ['version'], int.tryParse(v))),
        _secret('Pre-shared key', ['psk']),
        Field('Obfuscation', ['obfs_mode'], Kind.choice, choices: _c([('', 'None'), ('http', 'HTTP'), ('tls', 'TLS')])),
        Field('Mode', ['mode'], Kind.choice, choices: _c([('', 'Default'), ('unshaped', 'Unshaped'), ('unsafe-raw', 'Unsafe raw')]), advanced: true, visible: (o) => value(o, ['version']) == 6),
        Field('Obfuscation host', ['obfs_host'], Kind.text, placeholder: 'example.com', visible: (o) => string(o, ['obfs_mode']).isNotEmpty),
        _secret('User key', ['userkey'], optional: true, advanced: true),
        const Field('Reuse connections', ['reuse'], Kind.toggle, advanced: true),
      ];
  }
  return const [];
}

List<Field> _wireguard() => [
      Field('Local addresses', ['address'], Kind.list, placeholder: '10.0.0.2/32, fd00::2/128'),
      Field('Private key', ['private_key'], Kind.secret),
      Field('Peer address', ['peers', '0', 'address'], Kind.text, placeholder: 'example.com'),
      Field('Peer port', ['peers', '0', 'port'], Kind.int, placeholder: '51820'),
      Field('Peer public key', ['peers', '0', 'public_key'], Kind.text),
      Field('Pre-shared key', ['peers', '0', 'pre_shared_key'], Kind.secret, optional: true),
      Field('Allowed IPs', ['peers', '0', 'allowed_ips'], Kind.list, placeholder: '0.0.0.0/0, ::/0'),
      Field('Reserved bytes', ['peers', '0', 'reserved'], Kind.list, placeholder: '1, 2, 3', hint: 'Three numbers some services (Cloudflare WARP) ask for.', advanced: true, ints: true),
      Field('Keepalive (s)', ['peers', '0', 'persistent_keepalive_interval'], Kind.stepper, range: (1, 65535), start: 25, advanced: true),
      Field('MTU', ['mtu'], Kind.stepper, range: (576, 65535), start: 1408, advanced: true),
      Field('Listen port', ['listen_port'], Kind.int, placeholder: 'Random', advanced: true),
      Field('Name', ['name'], Kind.text, advanced: true),
      Field('UDP timeout', ['udp_timeout'], Kind.text, placeholder: '5m', advanced: true),
      Field('Workers', ['workers'], Kind.stepper, range: (1, 64), start: 2, advanced: true),
      Field('UDP mapping', ['udp_mapping'], Kind.choice, choices: _withDefault(['endpoint_independent', 'address_dependent', 'address_and_port_dependent']), advanced: true),
      Field('UDP filtering', ['udp_filtering'], Kind.choice, choices: _withDefault(['endpoint_independent', 'address_dependent', 'address_and_port_dependent']), advanced: true),
      Field('UDP NAT limit', ['udp_nat_max'], Kind.int, placeholder: 'Default', advanced: true),
    ];

List<Field> _wireguardPeer(int i) {
  final p = '$i';
  bool shown(Options o) => i == 1 || string(o, ['peers', '${i - 1}', 'address']).trim().isNotEmpty;
  Field f(String title, String key, Kind kind, {String placeholder = '', bool optional = false, bool ints = false, (int, int) range = (0, 0), int start = 0}) =>
      Field(title, ['peers', p, key], kind, placeholder: placeholder, optional: optional, ints: ints, range: range, start: start, visible: shown);
  return [
    f('Peer address', 'address', Kind.text, placeholder: "Another peer's address", optional: true),
    f('Peer port', 'port', Kind.int, placeholder: '51820'),
    f('Peer public key', 'public_key', Kind.text),
    f('Pre-shared key', 'pre_shared_key', Kind.secret, optional: true),
    f('Allowed IPs', 'allowed_ips', Kind.list, placeholder: '10.1.0.0/24'),
    f('Keepalive (s)', 'persistent_keepalive_interval', Kind.stepper, range: (1, 65535), start: 25),
    f('Reserved bytes', 'reserved', Kind.list, placeholder: '1, 2, 3', ints: true),
  ];
}

List<Field> _openConnect() => [
      const Field('Server', ['server'], Kind.text, placeholder: 'vpn.example.com', hint: "An https address; add :port when it isn't 443."),
      Field('VPN family', ['flavor'], Kind.choice,
          choices: _c([('', 'Cisco AnyConnect'), ('gp', 'GlobalProtect'), ('fortinet', 'Fortinet'), ('f5', 'F5'), ('pulse', 'Pulse / Ivanti'), ('nc', 'Juniper Network Connect')])),
      const Field('Group', ['auth_group'], Kind.text, placeholder: 'Optional', optional: true),
      const Field('Allow insecure certificate', ['tls', 'insecure'], Kind.toggle, hint: 'Skips the certificate check. Anyone on the path can read the traffic.', advanced: true),
      const Field('Without UDP', ['no_udp'], Kind.toggle, hint: 'Carries traffic over the TCP connection only.', advanced: true),
      const Field('MTU', ['mtu'], Kind.stepper, range: (576, 9000), start: 1400, advanced: true),
      const Field('Dead peer detection', ['dpd_interval'], Kind.text, placeholder: '30s', advanced: true),
      const Field('Reconnect for', ['reconnect_timeout'], Kind.text, placeholder: '1m', advanced: true),
      const Field('User agent', ['user_agent'], Kind.text, placeholder: 'Default', advanced: true),
      Field('Reported OS', ['reported_os'], Kind.choice, choices: _withDefault(['linux', 'linux-64', 'win', 'mac-intel', 'android', 'apple-ios']), advanced: true),
    ];

List<Field> _shadowTls(String kind) {
  bool on(Options o) => value(o, ['shadowtls']) is Map;
  int versionOf(Options o) => (value(o, ['shadowtls', 'version']) as num?)?.toInt() ?? 1;
  return [
    Field('ShadowTLS', ['shadowtls', 'version'], Kind.choice,
        choices: _c([('', 'Off'), ('1', 'Version 1'), ('2', 'Version 2'), ('3', 'Version 3')]),
        hint: 'Hides the connection inside a TLS handshake with another site. The server must run ShadowTLS too.',
        read: (o) => on(o) ? '${versionOf(o)}' : '',
        apply: (o, v) {
          final n = int.tryParse(v);
          if (n == null) {
            set(o, ['shadowtls'], null);
            return;
          }
          final st = value(o, ['shadowtls']) is Map ? Map<String, dynamic>.from(value(o, ['shadowtls']) as Map) : <String, dynamic>{};
          st['version'] = n;
          o['shadowtls'] = st;
          if (kind == 'shadowsocks') set(o, ['udp_over_tcp'], true);
        }),
    Field('ShadowTLS password', ['shadowtls', 'password'], Kind.secret, visible: (o) => on(o) && versionOf(o) >= 2),
    Field('ShadowTLS server name', ['shadowtls', 'server_name'], Kind.text,
        placeholder: 'www.example.com', hint: 'The site the handshake asks for: one the ShadowTLS server relays to.', visible: on),
  ];
}

List<Field> _tls(String kind) {
  final hasReality = const {'vless', 'vmess', 'trojan'}.contains(kind);
  final quic = const {'hysteria', 'hysteria2', 'tuic'}.contains(kind);
  bool isReality(Options o) => boolean(o, ['tls', 'reality', 'enabled']);
  bool on(Options o) => tlsOn(kind, o);
  Field adv(String title, List<String> path, Kind k, {String placeholder = '', List<Choice> choices = const []}) =>
      Field(title, ['tls', ...path], k, placeholder: placeholder, advanced: true, choices: choices, visible: (o) => on(o) && !isReality(o));
  return [
    if (_optionalTls.contains(kind))
      Field('Security', ['tls', 'enabled'], Kind.segmented,
          choices: [const Choice('none', 'None'), const Choice('tls', 'TLS'), if (hasReality) const Choice('reality', 'Reality')],
          read: (o) => isReality(o) ? 'reality' : (boolean(o, ['tls', 'enabled']) ? 'tls' : 'none'),
          apply: (o, v) {
            set(o, ['tls', 'reality'], null);
            set(o, ['tls', 'enabled'], v == 'none' ? null : true);
            if (v == 'reality') set(o, ['tls', 'reality', 'enabled'], true);
          }),
    Field('SNI', ['tls', 'server_name'], Kind.text, placeholder: 'Same as the address', visible: on),
    if (hasReality) ...[
      Field('Public key', ['tls', 'reality', 'public_key'], Kind.text, placeholder: 'Reality public key', visible: (o) => on(o) && isReality(o)),
      Field('Short ID', ['tls', 'reality', 'short_id'], Kind.text, placeholder: 'hex, up to 16 characters', visible: (o) => on(o) && isReality(o)),
    ],
    if (!quic)
      Field('Fingerprint', ['tls', 'utls', 'fingerprint'], Kind.choice,
          choices: _withDefault(['chrome', 'firefox', 'edge', 'safari', 'ios', 'android', '360', 'qq', 'random', 'randomized', 'chrome_psk', 'chrome_psk_shuffle', 'chrome_padding_psk_shuffle', 'chrome_pq', 'chrome_pq_psk'], 'None'),
          visible: on),
    Field('ALPN', ['tls', 'alpn'], Kind.chips, chips: quic ? ['h3'] : ['h2', 'http/1.1'], visible: (o) => on(o) && !isReality(o)),
    Field('Allow insecure certificate', ['tls', 'insecure'], Kind.toggle, hint: 'Skips the certificate check. Anyone on the path can read the traffic.', visible: (o) => on(o) && !isReality(o)),
    adv('Minimum TLS version', ['min_version'], Kind.choice, choices: _withDefault(['1.0', '1.1', '1.2', '1.3'])),
    adv('Maximum TLS version', ['max_version'], Kind.choice, choices: _withDefault(['1.0', '1.1', '1.2', '1.3'])),
    adv('Cipher suites', ['cipher_suites'], Kind.list),
    adv('Curve preferences', ['curve_preferences'], Kind.list, placeholder: 'X25519, P256'),
    adv('Pin certificate (SHA-256, base64)', ['certificate_public_key_sha256'], Kind.list),
    adv('Disable SNI', ['disable_sni'], Kind.toggle),
    adv('Fragment', ['fragment'], Kind.toggle),
    adv('Fragment fallback delay', ['fragment_fallback_delay'], Kind.text, placeholder: '500ms'),
    adv('Record fragment', ['record_fragment'], Kind.toggle),
    adv('Handshake timeout', ['handshake_timeout'], Kind.text, placeholder: '15s'),
    adv('ECH', ['ech', 'enabled'], Kind.toggle),
    adv('ECH query name', ['ech', 'query_server_name'], Kind.text),
    adv('CA certificate (PEM)', ['certificate'], Kind.pem, placeholder: '-----BEGIN CERTIFICATE-----'),
    adv('Client certificate (PEM)', ['client_certificate'], Kind.pem, placeholder: '-----BEGIN CERTIFICATE-----'),
    adv('Client key (PEM)', ['client_key'], Kind.pem, placeholder: '-----BEGIN PRIVATE KEY-----'),
    adv('ECH config (base64)', ['ech', 'config'], Kind.list),
    adv('ECH: no record size padding', ['ech', 'dynamic_record_sizing_disabled'], Kind.toggle),
    adv('ECH: post-quantum signatures', ['ech', 'pq_signature_schemes_enabled'], Kind.toggle),
    adv('TLS engine', ['engine'], Kind.choice, choices: _withDefault(['go', 'apple', 'windows'])),
    adv('Spoof', ['spoof'], Kind.text),
    adv('Spoof method', ['spoof_method'], Kind.choice, choices: _withDefault(['wrong-sequence', 'wrong-checksum', 'wrong-ack', 'wrong-md5', 'wrong-timestamp'])),
  ];
}

List<Field> _transport() {
  bool isT(String t, Options o) => string(o, ['transport', 'type']) == t;
  Field tp(String title, String key, Kind kind, String t, {String placeholder = '', bool advanced = false, (int, int) range = (0, 0), int start = 0, int step = 1}) =>
      Field(title, ['transport', key], kind, placeholder: placeholder, advanced: advanced, range: range, start: start, step: step, visible: (o) => isT(t, o));
  return [
    Field('Network', ['transport', 'type'], Kind.segmented, choices: _networks, apply: (o, v) {
      // Path and headers mean the same to WebSocket, HTTP and HTTP upgrade: they stay when the person moves between them.
      const shared = {'ws', 'http', 'httpupgrade'};
      final from = string(o, ['transport', 'type']);
      final keep = <String, dynamic>{};
      if (shared.contains(from) && shared.contains(v)) {
        for (final k in ['path', 'headers']) {
          final x = value(o, ['transport', k]);
          if (x != null) keep[k] = x;
        }
      }
      set(o, ['transport'], v.isEmpty ? null : {'type': v, ...keep});
    }),
    tp('Path', 'path', Kind.text, 'ws', placeholder: '/'),
    Field('Host header', ['transport', 'headers', 'Host'], Kind.text, placeholder: 'Same as the address', visible: (o) => isT('ws', o)),
    Field('Headers', ['transport', 'headers'], Kind.map, hostApart: true, placeholder: 'User-Agent: Mozilla/5.0', advanced: true, visible: (o) => isT('ws', o)),
    tp('Early data size', 'max_early_data', Kind.stepper, 'ws', advanced: true, range: (0, 65536), start: 2048, step: 256),
    tp('Early data header', 'early_data_header_name', Kind.text, 'ws', placeholder: 'Sec-WebSocket-Protocol', advanced: true),
    tp('Host', 'host', Kind.list, 'http', placeholder: 'example.com'),
    tp('Path', 'path', Kind.text, 'http', placeholder: '/'),
    tp('Method', 'method', Kind.text, 'http', placeholder: 'GET', advanced: true),
    Field('Headers', ['transport', 'headers'], Kind.map, placeholder: 'User-Agent: Mozilla/5.0', advanced: true, visible: (o) => isT('http', o)),
    tp('Idle timeout', 'idle_timeout', Kind.text, 'http', placeholder: '15s', advanced: true),
    tp('Ping timeout', 'ping_timeout', Kind.text, 'http', placeholder: '15s', advanced: true),
    tp('Host', 'host', Kind.text, 'httpupgrade', placeholder: 'Same as the address'),
    tp('Path', 'path', Kind.text, 'httpupgrade', placeholder: '/'),
    Field('Headers', ['transport', 'headers'], Kind.map, placeholder: 'User-Agent: Mozilla/5.0', advanced: true, visible: (o) => isT('httpupgrade', o)),
    tp('Service name', 'service_name', Kind.text, 'grpc'),
    tp('Idle timeout', 'idle_timeout', Kind.text, 'grpc', placeholder: '15s', advanced: true),
    tp('Ping timeout', 'ping_timeout', Kind.text, 'grpc', placeholder: '15s', advanced: true),
    tp('Permit without stream', 'permit_without_stream', Kind.toggle, 'grpc', advanced: true),
  ];
}

List<Field> _multiplex() {
  bool mux(Options o) => boolean(o, ['multiplex', 'enabled']);
  bool brutal(Options o) => mux(o) && boolean(o, ['multiplex', 'brutal', 'enabled']);
  Field st(String title, List<String> path, (int, int) range, int start, bool Function(Options) vis, {int step = 1}) =>
      Field(title, path, Kind.stepper, range: range, start: start, step: step, visible: vis);
  return [
    const Field('Multiplex', ['multiplex', 'enabled'], Kind.toggle, hint: 'Share one connection between many streams'),
    Field('Protocol', ['multiplex', 'protocol'], Kind.choice, choices: _withDefault(['smux', 'yamux', 'h2mux']), visible: mux),
    st('Max connections', ['multiplex', 'max_connections'], (1, 64), 4, mux),
    st('Min streams', ['multiplex', 'min_streams'], (1, 256), 4, mux),
    st('Max streams', ['multiplex', 'max_streams'], (1, 256), 8, mux),
    Field('Padding', ['multiplex', 'padding'], Kind.toggle, visible: mux),
    Field('Brutal', ['multiplex', 'brutal', 'enabled'], Kind.toggle, hint: "A fixed sending rate; needs the server's Brutal module", visible: mux),
    st('Brutal upload (Mbps)', ['multiplex', 'brutal', 'up_mbps'], (1, 100000), 100, brutal, step: 10),
    st('Brutal download (Mbps)', ['multiplex', 'brutal', 'down_mbps'], (1, 100000), 100, brutal, step: 10),
  ];
}

List<Field> _dial(String kind) => [
      const Field('Connect timeout', ['connect_timeout'], Kind.text, placeholder: '5s', advanced: true),
      const Field('Reuse address', ['reuse_addr'], Kind.toggle, advanced: true),
      const Field('UDP fragment', ['udp_fragment'], Kind.toggle, hint: 'Lets the system split large UDP packets.', advanced: true),
      if (const {'hysteria', 'hysteria2', 'tuic'}.contains(kind)) ...[
        const Field('Idle timeout', ['idle_timeout'], Kind.text, placeholder: '30s', advanced: true),
        const Field('Keep-alive period', ['keep_alive_period'], Kind.text, placeholder: '10s', advanced: true),
        const Field('Stream receive window', ['stream_receive_window'], Kind.text, placeholder: '8 MB', advanced: true),
        const Field('Connection receive window', ['connection_receive_window'], Kind.text, placeholder: '20 MB', advanced: true),
        const Field('Max concurrent streams', ['max_concurrent_streams'], Kind.int, placeholder: 'Default', advanced: true),
        const Field('Initial packet size', ['initial_packet_size'], Kind.int, placeholder: '1252', advanced: true),
        const Field('Disable path MTU discovery', ['disable_path_mtu_discovery'], Kind.toggle, advanced: true),
      ],
      if (_withNetwork.contains(kind)) Field('UDP relay', ['network'], Kind.choice, choices: _c([('', 'On'), ('tcp', 'Off')]), advanced: true),
      if (_tcpBased.contains(kind)) ...const [
        // Not AnyTLS (the engine refuses `tcp_fast_open` there: checked by starting it); the QUIC protocols have no TCP.
        Field('TCP Fast Open', ['tcp_fast_open'], Kind.toggle, hint: 'Faster handshakes; some networks drop it', advanced: true),
        Field('Multipath TCP', ['tcp_multi_path'], Kind.toggle, advanced: true),
        Field('Disable TCP keep-alive', ['disable_tcp_keep_alive'], Kind.toggle, advanced: true),
        Field('TCP keep-alive', ['tcp_keep_alive'], Kind.text, placeholder: '5m', advanced: true),
        Field('TCP keep-alive interval', ['tcp_keep_alive_interval'], Kind.text, placeholder: '75s', advanced: true),
      ],
    ];

/// The options of another protocol, made from these: the address, the port and every key the new protocol also has (a UUID goes
/// from VLESS to VMess, a password from Trojan to Shadowsocks) stay; the rest goes, because the engine refuses a key the protocol
/// doesn't have. The protocols with TLS built in get it on. The person fills in what is missing.
Options converted(Options o, String kind) {
  final src = Map<String, dynamic>.from(o);
  if (kind == 'openconnect') src.remove('server_port'); // the port is part of its address
  if (kind == 'wireguard' && value(src, ['server']) is String && src['peers'] == null) {
    set(src, ['peers', '0', 'address'], src['server']);
    if (value(src, ['server_port']) is int) set(src, ['peers', '0', 'port'], src['server_port']);
  } else if (kind != 'wireguard' && src['server'] == null && value(src, ['peers', '0', 'address']) is String) {
    src['server'] = value(src, ['peers', '0', 'address']);
    if (value(src, ['peers', '0', 'port']) is int) src['server_port'] = value(src, ['peers', '0', 'port']);
  }
  final fields = [for (final s in sections(kind)) ...s.fields];
  final top = <String>{for (final f in fields) f.path.first, 'type'};
  if (kind != 'wireguard') top.add('server');
  if (kind != 'wireguard' && kind != 'openconnect') top.add('server_port');
  final tlsKeys = {for (final f in fields) if (f.path.first == 'tls' && f.path.length > 1) f.path[1]};
  final out = <String, dynamic>{for (final e in src.entries) if (top.contains(e.key)) e.key: e.value};
  out['type'] = kind;
  if (out['tls'] is Map) {
    final tls = <String, dynamic>{for (final e in (out['tls'] as Map).entries) if (tlsKeys.contains(e.key)) '${e.key}': e.value};
    if (const {'hysteria', 'hysteria2', 'tuic'}.contains(kind)) tls.remove('utls');
    out['tls'] = tls;
  }
  if (_alwaysTls.contains(kind)) set(out, ['tls', 'enabled'], true);
  return out;
}

/// The options of a server made by hand, before anything is typed: its type, the usual port, and TLS where the protocol can't go
/// without it.
Options blank(String kind) {
  final o = <String, dynamic>{'type': kind};
  if (kind == 'wireguard') {
    set(o, ['peers', '0', 'port'], 51820);
    return o;
  }
  if (kind == 'openconnect') return o; // no port: it is in the address
  o['server_port'] = const {'socks': 1080, 'http': 8080, 'ssh': 22}[kind] ?? 443;
  if (_alwaysTls.contains(kind)) set(o, ['tls', 'enabled'], true);
  return o;
}

/// What is wrong with the options before the engine sees them, or null. The service checks the rest (it refuses unknown or unsafe
/// keys) when the options are saved.
String? problem(String kind, Options o) {
  if (kind == 'wireguard') {
    if (listOf(o, ['address']).isEmpty) return 'Local addresses is empty.';
    if (string(o, ['peers', '0', 'address']).trim().isEmpty) return "The peer's address is empty.";
    final port = value(o, ['peers', '0', 'port']);
    if (port is! int || port < 1 || port > 65535) return "The peer's port must be a number from 1 to 65535.";
    if (string(o, ['peers', '0', 'public_key']).isEmpty) return "The peer's public key is empty.";
    for (var i = 0; i < maxPeers; i++) {
      final p = '$i', n = i + 1;
      final why = _reservedProblem(o, ['peers', p, 'reserved']);
      if (why != null) return 'Peer $n: $why';
      if (i == 0) continue;
      final blank = string(o, ['peers', p, 'address']).trim().isEmpty;
      if (blank && string(o, ['peers', p, 'public_key']).isEmpty) continue; // an empty extra peer is dropped on save
      if (blank) return 'Peer $n: the address is empty.';
      final pp = value(o, ['peers', p, 'port']);
      if (pp is! int || pp < 1 || pp > 65535) return 'Peer $n: the port must be a number from 1 to 65535.';
      if (string(o, ['peers', p, 'public_key']).isEmpty) return 'Peer $n: the public key is empty.';
    }
  } else if (kind == 'openconnect') {
    final server = string(o, ['server']).trim();
    if (server.isEmpty) return 'The address is empty.';
    if (server.toLowerCase().startsWith('http://')) return 'The address must be https.';
  } else {
    if (string(o, ['server']).trim().isEmpty) return 'The address is empty.';
    final port = value(o, ['server_port']);
    if (port is! int || port < 1 || port > 65535) return 'The port must be a number from 1 to 65535.';
  }
  final st = value(o, ['shadowtls']);
  if (st is Map) {
    final version = (st['version'] as num?)?.toInt() ?? 1;
    final name = string(o, ['shadowtls', 'server_name']).trim();
    if (name.isEmpty || name.contains('/') || name.contains(' ')) return 'ShadowTLS needs the server name its handshake asks for (a host name, like www.example.com).';
    if (version >= 2 && string(o, ['shadowtls', 'password']).isEmpty) return 'ShadowTLS version $version needs a password.';
    if (kind == 'shadowsocks' && !boolean(o, ['udp_over_tcp'])) return 'Shadowsocks behind ShadowTLS needs UDP over TCP (under Advanced).';
  }
  if (listOf(o, ['tls', 'client_certificate']).isEmpty != listOf(o, ['tls', 'client_key']).isEmpty) return 'A client certificate needs its key, and the key its certificate.';
  for (final s in sections(kind)) {
    for (final f in s.fields) {
      if (f.visible(o) && !f.optional && f.kind == Kind.secret && string(o, f.path).isEmpty) return '${f.title} is empty.';
    }
  }
  if (boolean(o, ['tls', 'reality', 'enabled'])) {
    if (string(o, ['tls', 'reality', 'public_key']).isEmpty) return 'Reality needs a public key.';
    if (string(o, ['tls', 'server_name']).isEmpty) return 'Reality needs a server name (SNI).';
  }
  return null;
}

String? _reservedProblem(Options o, List<String> path) {
  final a = value(o, path);
  if (a is! List || a.isEmpty) return null;
  final bytes = [for (final x in a) if (x is int) x];
  return bytes.length == 3 && a.length == 3 && bytes.every((b) => b >= 0 && b <= 255) ? null : 'reserved bytes are three numbers from 0 to 255.';
}

/// The keys that follow from others: a fingerprint turns uTLS on, Reality needs one (Chrome, as the importer does), and a server
/// name nobody typed is no key at all.
Options normalized(Options o) {
  final out = Map<String, dynamic>.from(jsonDecode(jsonEncode(o)) as Map);
  if (out['server'] != null) setString(out, ['server'], string(out, ['server']).trim());
  // An extra WireGuard peer nobody filled in is not a peer.
  if (out['peers'] != null) {
    for (var i = maxPeers - 1; i >= 1; i--) {
      if (string(out, ['peers', '$i', 'address']).trim().isEmpty && string(out, ['peers', '$i', 'public_key']).isEmpty) set(out, ['peers', '$i'], null);
    }
  }
  if (out['tls'] != null) {
    if (string(out, ['tls', 'utls', 'fingerprint']).isNotEmpty) {
      set(out, ['tls', 'utls', 'enabled'], true);
    } else if (boolean(out, ['tls', 'reality', 'enabled'])) {
      set(out, ['tls', 'utls'], {'enabled': true, 'fingerprint': 'chrome'});
    } else {
      set(out, ['tls', 'utls'], null);
    }
  }
  return out;
}

/// The service's parser reads sing-box configurations, so a server is checked as the one outbound of one (WireGuard and OpenConnect,
/// endpoints in sing-box, as the one endpoint).
String wrapped(Options o, {String tag = 'edit'}) {
  final item = Map<String, dynamic>.from(o)..['tag'] = tag;
  final key = const {'wireguard', 'openconnect'}.contains(o['type']) ? 'endpoints' : 'outbounds';
  return jsonEncode({
    key: [item]
  });
}

/// Every key as text, for the JSON tab.
String prettyJson(Options o) => const JsonEncoder.withIndent('  ').convert(o);

/// What a subscription forces on every server at each update, where the server's protocol has the setting: `''` leaves what the
/// provider sent, `on` and `off` set it. Applied before the hash, as the Swift app does, so an unchanged answer is no change.
Options applyForced(Options o, {String udpRelay = '', String allowInsecure = '', String tcpFastOpen = ''}) {
  final kind = (o['type'] as String?) ?? '';
  final has = {for (final s in sections(kind)) for (final f in s.fields) f.path.join('.'): f};
  final out = Map<String, dynamic>.from(jsonDecode(jsonEncode(o)) as Map);
  if (udpRelay.isNotEmpty && has.containsKey('network')) {
    setString(out, ['network'], udpRelay == 'off' ? 'tcp' : '');
  }
  if (allowInsecure.isNotEmpty && has.containsKey('tls.insecure') && has['tls.insecure']!.visible(out) && !boolean(out, ['tls', 'reality', 'enabled'])) {
    setBool(out, ['tls', 'insecure'], allowInsecure == 'on');
  }
  if (tcpFastOpen.isNotEmpty && has.containsKey('tcp_fast_open')) {
    setBool(out, ['tcp_fast_open'], tcpFastOpen == 'on');
  }
  return out;
}
