import 'package:flutter/services.dart' show LogicalKeyboardKey, PhysicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';
import '../domain/auto_connect.dart' show encodeTrusted, parseTrusted;
import '../domain/dns_hosts.dart';
import '../domain/dns_list.dart';
import '../domain/fake_ip_range.dart';
import '../domain/hotkey.dart';
import '../domain/other_vpn.dart';
import '../domain/proxy_credentials.dart';
import '../domain/resolver_address.dart' show parseResolverEndpoint;
import '../domain/tun_exclude.dart';
import '../domain/warp.dart';
import '../state/native_events.dart' show launchAtLoginProvider;
import '../state/prefs.dart';
import '../state/services.dart';
import '../state/statistics.dart' show trafficLogProvider;
import '../state/warp.dart' show warpProvider;
import 'action.dart';

/// One setting another program can read and change. [set] refuses, with [ControlError], what the settings pages would not take.
class ControlSetting {
  const ControlSetting(this.key, this.about, this.type, {required this.get, required this.check, required this.set, this.choices, this.asks, this.private = false, this.secret = false});
  final String key, about;

  /// The JSON type of the value: boolean, integer, string or array.
  final String type;
  final List<Object>? choices;
  final Object? Function(Ref ref) get;

  /// The value as it is kept; throws for one that can't be.
  final Object Function(Ref ref, Object value) check;
  final Future<void> Function(Ref ref, Object value) set;

  /// Whether going to a value takes protection away or moves traffic, so the person is asked. Null: never.
  final bool Function(Object value)? asks;

  /// Says where the person has been, or is never given back at all.
  final bool private, secret;
}

T _pref<T>(Ref ref, PrefKey<T> k) => ref.read(prefsProvider).get(k);
Future<void> _put<T>(Ref ref, PrefKey<T> k, T v) => ref.read(prefsProvider.notifier).set(k, v);

bool _always(Object _) => true;
bool _off(Object v) => v == false;
bool _on(Object v) => v == true;

Never _refuse(String key, String why) => throw ControlError('$key: $why');

ControlSetting _bool(String key, String about, PrefKey<bool> k, {bool Function(Object)? asks, Future<void> Function(Ref, bool)? set}) => ControlSetting(
  key, about, 'boolean',
  get: (ref) => _pref(ref, k),
  check: (_, v) => v is bool ? v : _refuse(key, 'true or false.'),
  set: (ref, v) => set == null ? _put(ref, k, v as bool) : set(ref, v as bool),
  asks: asks,
);

ControlSetting _choice<T extends Object>(String key, String about, PrefKey<T> k, List<T> choices, {bool Function(Object)? asks, Object Function(Ref)? get, Future<void> Function(Ref, T)? set}) => ControlSetting(
  key, about, T == int ? 'integer' : 'string',
  choices: choices,
  get: get ?? (ref) => _pref(ref, k),
  check: (_, v) => choices.contains(v) ? v : _refuse(key, 'one of ${choices.map((c) => c == '' ? '""' : c).join(', ')}.'),
  set: (ref, v) => set == null ? _put(ref, k, v as T) : set(ref, v as T),
  asks: asks,
);

ControlSetting _int(String key, String about, PrefKey<int> k, bool Function(int) ok, String rule, {bool Function(Object)? asks, int Function(Ref)? get}) => ControlSetting(
  key, about, 'integer',
  get: get ?? (ref) => _pref(ref, k),
  check: (_, v) => v is int && ok(v) ? v : _refuse(key, rule),
  set: (ref, v) => _put(ref, k, v as int),
  asks: asks,
);

/// [clean] gives the text as it is kept, or null for one that can't be.
ControlSetting _text(String key, String about, PrefKey<String> k, String? Function(String) clean, String rule, {bool Function(Object)? asks}) => ControlSetting(
  key, about, 'string',
  get: (ref) => _pref(ref, k),
  check: (_, v) => v is String ? clean(v) ?? _refuse(key, rule) : _refuse(key, rule),
  set: (ref, v) => _put(ref, k, v as String),
  asks: asks,
);

List<String> _lines(String key, Object v) => v is List && v.every((x) => x is String && !x.contains('\n')) ? v.cast<String>() : _refuse(key, 'a list of texts, one line each.');

ControlSetting _dns(String key, String about, PrefKey<String> k, List<DnsEntry> Function(Ref) now, {required bool allowSystem}) => ControlSetting(
  key, about, 'array',
  get: (ref) => [for (final e in now(ref)) e.isNetwork ? e.type : e.encoded],
  check: (_, v) {
    final out = <DnsEntry>[];
    for (final s in _lines(key, v)) {
      final t = s.trim(), i = t.indexOf('|');
      final DnsEntry? e;
      if (t == DnsEntry.systemType || t == DnsEntry.dhcpType) {
        e = allowSystem ? DnsEntry(t, '') : null;
      } else {
        const types = {'udp', 'tcp', 'tls', 'https', 'h3', 'quic'};
        final ep = i > 0 && !types.contains(t.substring(0, i)) ? null : i > 0 ? parseResolverEndpoint(t.substring(i + 1), type: t.substring(0, i)) : parseResolverEndpoint(t);
        e = ep == null ? null : DnsEntry(ep.type, ep.text);
      }
      if (e == null) _refuse(key, '"$s" is not a resolver it can use.');
      if (!out.contains(e)) out.add(e);
    }
    if (out.length > maxDnsResolvers) _refuse(key, 'at most $maxDnsResolvers resolvers.');
    return [for (final e in out) e.isNetwork ? '${e.type}|' : e.encoded];
  },
  set: (ref, v) => _put(ref, k, (v as List).join('\n')),
  asks: _always,
);

ControlSetting _hotkey(String key, String action, String about) => ControlSetting(
  key, about, 'string',
  get: (ref) => Hotkey.parse(_pref(ref, K.hotkeys))[action]?.label ?? '',
  check: (ref, v) {
    if (v is! String) _refuse(key, 'keys such as "cmd+opt+k", or "" for none.');
    if (v.isEmpty) return v;
    final h = parseHotkey(v);
    if (h == null) _refuse(key, 'keys such as "cmd+opt+k" (a letter or digit needs cmd, opt or ctrl).');
    final other = Hotkey.parse(_pref(ref, K.hotkeys)).entries.where((e) => e.key != action && e.value.same(h)).firstOrNull;
    if (other != null) _refuse(key, 'another action has this shortcut.');
    return v;
  },
  set: (ref, v) {
    final keys = {...Hotkey.parse(_pref(ref, K.hotkeys))};
    v == '' ? keys.remove(action) : keys[action] = parseHotkey(v as String)!;
    return _put(ref, K.hotkeys, Hotkey.encode(keys));
  },
);

/// `cmd+opt+k` as a shortcut; null when it can't be one.
Hotkey? parseHotkey(String text) {
  final parts = text.toLowerCase().split('+').map((p) => p.trim()).toList();
  final held = <LogicalKeyboardKey>{};
  for (final m in parts.take(parts.length - 1)) {
    switch (m) {
      case 'cmd' || 'command': held.add(LogicalKeyboardKey.metaLeft);
      case 'opt' || 'option' || 'alt': held.add(LogicalKeyboardKey.altLeft);
      case 'ctrl' || 'control': held.add(LogicalKeyboardKey.controlLeft);
      case 'shift': held.add(LogicalKeyboardKey.shiftLeft);
      default: return null;
    }
  }
  final k = parts.last;
  final f = RegExp(r'^f(\d{1,2})$').firstMatch(k);
  // The keys' USB numbers, as Hotkey names them.
  final int? usage = f != null && int.parse(f[1]!) >= 1 && int.parse(f[1]!) <= 12
      ? 0x70039 + int.parse(f[1]!)
      : k.length == 1 && RegExp('[a-z]').hasMatch(k)
      ? 0x70004 + k.codeUnitAt(0) - 0x61
      : k.length == 1 && RegExp('[0-9]').hasMatch(k)
      ? (k == '0' ? 0x70027 : 0x7001d + int.parse(k))
      : const {'space': 0x7002c, 'right': 0x7004f, 'left': 0x70050, 'down': 0x70051, 'up': 0x70052}[k];
  return usage == null ? null : Hotkey.of(PhysicalKeyboardKey(usage), held);
}

String? _httpUrl(String v) {
  final t = v.trim(), u = Uri.tryParse(t);
  return u != null && (u.scheme == 'http' || u.scheme == 'https') && u.host.isNotEmpty && u.userInfo.isEmpty && t.length <= 2048 ? t : null;
}

/// Before the proxy can start: the snapshot must never carry a login with no password.
Future<void> _proxyPassword(Ref ref) async {
  final s = ref.read(secretsProvider);
  if (s.proxyPassword.isEmpty) await s.setProxyPassword(newProxyPassword());
}

/// Opening the proxy to the network starts with the login, as the page does; turning that off is a choice of its own.
Future<void> _openProxy(Ref ref, PrefKey<bool> k, bool on) async {
  if (on) {
    await _proxyPassword(ref);
    await _put(ref, D.proxyAuth, true);
  }
  await _put(ref, k, on);
}

const _hours = [1, 3, 6, 12, 24, 48, 168];
const _nat = ['', 'address_dependent', 'address_and_port_dependent'];
bool _port(int p) => validProxyPort('$p');

/// Every setting, in the order the pages have them. In a call that changes several, this is the order they are set in: `proxy_auth`
/// after what turns the login on.
/// Left out: the switches of this feature itself ([K.control], [K.controlPrivate]), which only the person at the screen can turn.
final controlSettings = <ControlSetting>[
  _choice('theme', 'Appearance', K.theme, const ['system', 'light', 'dark']),
  _choice('language', 'Language of the app', K.locale, const ['en', 'fa'], get: (ref) => languageOf(_pref(ref, K.locale))),
  _choice('speed_unit', 'Unit of speeds', K.speedUnit, const ['bits', 'bytes']),
  _bool('hide_disabled_rules', 'Routing hides rules that are off', K.hideDisabledRules),

  _bool('kill_switch', 'Block traffic outside the tunnel when the VPN drops', K.killSwitch, asks: _off),
  _bool('kill_switch_always', 'The kill switch also blocks while the VPN is off', K.killSwitchAlways, asks: _always),
  _bool('kill_switch_lan', 'The kill switch leaves the local network reachable', K.killSwitchLan, asks: _on),
  _bool('always_on', 'Connect when the app opens and when the computer wakes', K.alwaysOn),
  _bool('auto_connect', 'Connect by network: on for unknown networks, off on trusted ones', K.autoConnect, asks: _always),
  ControlSetting(
    'trusted_networks', 'Networks auto_connect keeps the VPN off on; each {"name", "keys"} (keys: router addresses)', 'array',
    get: (ref) => [for (final n in parseTrusted(_pref(ref, K.trustedNetworks))) {'name': n.name, 'keys': n.keys}],
    check: (_, v) => v is List && v.every((n) => n is Map && n['name'] is String && n['keys'] is List && (n['keys'] as List).every((k) => k is String))
        ? encodeTrusted([for (final n in v.cast<Map<Object?, Object?>>()) (name: n['name']! as String, keys: [for (final k in n['keys']! as List) (k as String).toLowerCase()])])
        : _refuse('trusted_networks', 'a list of {"name": text, "keys": [texts]}.'),
    set: (ref, v) => _put(ref, K.trustedNetworks, v as String),
    asks: _always,
    private: true,
  ),
  _bool('disconnect_on_sleep', 'Disconnect while the computer sleeps', K.disconnectOnSleep, asks: _on),
  _bool('show_disconnect_message', 'Say so when it disconnects for sleep', K.showDisconnectMessage),
  if (isMacOS || isAndroid) _bool('server_down_notification', 'Say so when the chosen server stops answering: a notification, or a dialog in the app', K.serverDownNotice),
  if (isMacOS || isAndroid) _bool('leak_checks', 'Test for leaks after connecting, when the server changes and every hour, and say so when something leaks', K.leakWatch, asks: _off),
  if (isMacOS || isAndroid) _bool('unsafe_server_notification', 'Say so when the server in use turns out not to be safe: a notification, or a dialog in the app', K.riskNotice, asks: _off),
  if (isMacOS || isAndroid) _bool('threat_notification', 'Notify when a program other than a browser tries to reach a known threat: a notification, or a dialog in the app', K.threatNotice, asks: _off),
  _text('test_url', 'Address server tests ask for (http or https)', K.testUrl, _httpUrl, 'an http or https address.'),
  if (isDesktop)
    ControlSetting(
      'launch_at_login', 'Open the app at login', 'boolean',
      get: (ref) => ref.read(launchAtLoginProvider).value ?? false,
      check: (_, v) => v is bool ? v : _refuse('launch_at_login', 'true or false.'),
      set: (ref, v) async {
        final why = await ref.read(launchAtLoginProvider.notifier).set(v as bool);
        if (why != null) _refuse('launch_at_login', why);
      },
    ),
  _bool('subscription_auto_update', 'Update subscriptions by themselves', K.subAutoUpdate),
  _choice('subscription_interval_hours', 'Hours between subscription updates', K.subInterval, _hours),
  _bool('subscription_update_on_open', 'Update subscriptions when the app opens', K.subOnOpen),
  _bool('rule_auto_update', 'Update downloaded rules by themselves', K.ruleAutoUpdate),
  _choice('rule_interval_hours', 'Hours between rule updates', K.ruleInterval, _hours.sublist(2)),
  _bool('rule_update_on_open', 'Update downloaded rules when the app opens', K.ruleOnOpen),
  _bool('app_update_check', 'Look for new versions of the app', K.autoUpdateCheck, asks: _off),
  _bool('app_update_download', 'Download new versions of the app by themselves', K.autoUpdateDownload, asks: _off),
  if (isMacOS) ...[
    _hotkey('shortcut_toggle', 'toggle', 'System-wide shortcut to connect or disconnect, such as "cmd+opt+k"; "" for none'),
    _hotkey('shortcut_open', 'open', 'System-wide shortcut to open the app'),
    _hotkey('shortcut_next_profile', 'nextProfile', 'System-wide shortcut to use the next routing profile'),
    _bool('menu_bar_speed', 'Speeds beside the menu bar icon', D.traySpeed),
    _bool('menu_bar_time', 'Time connected beside the menu bar icon', D.trayTime),
  ],

  _bool('block_stun', 'Block STUN, which can show the real address to websites (WebRTC)', K.blockStun, asks: _off),
  _bool('block_dns_bypass', 'Block DNS over TLS, QUIC and well-known HTTPS resolvers that apps ask by themselves, around the rules (VPN mode only). Does nothing yet: it waits for a newer service', K.blockDnsBypass, asks: _off),
  _bool('block_quic', 'Block QUIC (HTTP/3)', K.blockQuic, asks: _off),
  _choice('tls_fingerprint', 'Browser whose TLS handshake is imitated; "" is automatic', K.tlsFingerprint, const ['', 'chrome', 'firefox', 'safari', 'edge', 'ios', 'android', 'random']),
  _bool('tls_fragment', 'Split the TLS handshake into pieces', K.tlsFragment),
  _bool('tls_record_fragment', 'Split the TLS handshake into records', K.tlsRecordFragment),

  _dns('dns_servers', 'Resolvers of the tunnels in order, such as "https|1.1.1.1", "tls|1.1.1.1", "8.8.8.8"; [] is the default', K.dnsList,
      (ref) => tunnelDnsEntries(_pref(ref, K.dnsList), legacyType: _pref(ref, K.dnsType), legacyServer: _pref(ref, K.dnsServer)), allowSystem: false),
  _dns('dns_direct', 'Resolvers of direct names, in the same form, also "system" and "dhcp"; [] is the default', K.dnsDirect, (ref) => directDnsEntries(_pref(ref, K.dnsDirect)), allowSystem: true),
  _bool('dns_prefer_server', 'Ask the resolvers an OpenVPN server names', K.preferServerDns, asks: _on),
  _bool('fake_ip', 'Answer tunneled names with fake addresses', K.fakeIp),
  _text('fake_ip_range', 'Range of the fake addresses (IPv4, /8 to /16); "" is the default', K.fakeIpRange,
      (v) => v.trim().isEmpty ? '' : switch (canonicalFakeIpRange(v)) { null => null, defaultFakeIpRange => '', final r => r }, 'an IPv4 range from /8 to /16 that overlaps no local one.'),
  ControlSetting(
    'dns_hosts', 'Names with fixed addresses, each "address name"', 'array',
    get: (ref) => [for (final l in _pref(ref, K.dnsHosts).split('\n')) if (l.isNotEmpty) l],
    check: (_, v) {
      final h = parseDnsHosts(_lines('dns_hosts', v).join('\n'));
      if (h.bad != null) _refuse('dns_hosts', '"${h.bad}" is not "address name".');
      return h.text;
    },
    set: (ref, v) => _put(ref, K.dnsHosts, v as String),
    asks: _always,
  ),
  _bool('mdns', 'Ask the local network for .local names', K.mdns),
  _bool('dns_cache', 'Keep DNS answers', K.dnsCache),
  _choice('dns_cache_size', 'Names kept; 0 is the default', K.dnsCacheSize, const [0, 4096, 16384, 65536]),
  _bool('dns_stale', 'Answer from an expired entry while it is asked again', K.dnsStale),

  _choice('tun_stack', 'Network stack of the tunnel; "" is the default', K.tunStack, const ['', 'gvisor']),
  _int('tun_mtu', 'MTU of the tunnel, 1280 to 9000; 0 is the default', K.tunMtu, (n) => n == 0 || n >= 1280 && n <= 9000, '0, or 1280 to 9000.'),
  ControlSetting(
    'tun_exclude', 'Networks the tunnel leaves out, such as "192.168.50.0/24"', 'array',
    get: (ref) => parseTunExclude(_pref(ref, K.tunExclude), fakeIpRange: _pref(ref, K.fakeIpRange)).networks,
    check: (ref, v) {
      final n = parseTunExclude(_lines('tun_exclude', v).join('\n'), fakeIpRange: _pref(ref, K.fakeIpRange));
      if (n.bad case (final e, final why)?) _refuse('tun_exclude', '"$e" can not be left out (${why.name}).');
      return n.networks.join('\n');
    },
    set: (ref, v) => _put(ref, K.tunExclude, v as String),
    asks: _always,
  ),
  ControlSetting(
    'other_vpn_addresses', 'This Mac\'s own addresses in other VPNs, such as "100.92.0.7": the kill switch lets their traffic pass', 'array',
    get: (ref) => parseOtherVpn(_pref(ref, K.otherVpn), fakeIpRange: _pref(ref, K.fakeIpRange)).addresses,
    check: (ref, v) {
      final n = parseOtherVpn(_lines('other_vpn_addresses', v).join('\n'), fakeIpRange: _pref(ref, K.fakeIpRange));
      if (n.bad case (final e, final why)?) _refuse('other_vpn_addresses', '"$e" can not be used (${why.name}).');
      return n.addresses.join('\n');
    },
    set: (ref, v) => _put(ref, K.otherVpn, v as String),
    asks: _always,
  ),
  _choice('udp_timeout_seconds', 'Seconds an idle UDP flow is kept; 0 is the default', K.udpTimeout, const [0, 30, 60, 900, 1800, 3600]),
  _choice('udp_mapping', 'NAT mapping of UDP; "" is by none', K.udpMapping, _nat),
  _choice('udp_filtering', 'NAT filtering of UDP; "" is none', K.udpFiltering, _nat),
  _choice('udp_nat_max', 'Most UDP flows; 0 is the default', K.udpNatMax, const [0, 1024, 4096, 65536]),

  _choice('warp_position', 'Cloudflare WARP: "" off, "after" or "before" the server (needs set_up_warp first)', K.warp, warpPositions, asks: _always),
  _choice('warp_protocol', 'WARP over MASQUE (h2, h3) or WireGuard', K.warpProtocol, warpProtocols, set: (ref, v) async {
    final failed = await ref.read(warpProvider.notifier).setProtocol(v);
    if (failed != null) _refuse('warp_protocol', '${failed.$1.name}: ${failed.$2}');
  }),
  _int('warp_mtu', 'MTU of WARP, 1280 to 1420; 0 is the default', K.warpMtu, (n) => n == 0 || n >= 1280 && n <= 1420, '0, or 1280 to 1420.'),
  _text('warp_server', 'Address of WARP before the server; "" is Cloudflare\'s own', K.warpServer, canonicalWarpServer, 'an address or a host name.', asks: _always),
  _int('warp_port', 'Port of WARP before the server; 0 is the default', K.warpPort, (n) => n == 0 || {...warpPorts('h2'), ...warpPorts('wireguard')}.contains(n), 'a port Cloudflare has: ${{...warpPorts('h2'), ...warpPorts('wireguard')}.join(', ')}, or 0.'),
  _text('warp_name', 'Server name WARP shows; "" is Cloudflare\'s own', K.warpName, canonicalWarpName, 'a host name.'),

  _bool('proxy_mode', 'A local SOCKS and HTTP proxy in place of the VPN', D.proxyMode, asks: _always, set: (ref, on) async {
    if (on) await _proxyPassword(ref);
    await _put(ref, D.proxyMode, on);
  }),
  _int('proxy_port', 'SOCKS port', D.proxyPort, _port, 'a port from 1024 to 65535 that is not the HTTP one.'),
  _int('proxy_http_port', 'HTTP port', D.proxyHttpPort, _port, 'a port from 1024 to 65535 that is not the SOCKS one.', get: (ref) => httpPortBeside(_pref(ref, D.proxyPort), _pref(ref, D.proxyHttpPort))),
  _bool('proxy_lan', 'In proxy mode, other devices of the network can use the proxy', D.proxyLan, asks: _on, set: (ref, on) => _openProxy(ref, D.proxyLan, on)),
  _bool('proxy_share', 'Beside the VPN, other devices of the network can use it through a proxy', D.proxyShare, asks: _on, set: (ref, on) => _openProxy(ref, D.proxyShare, on)),
  _bool('proxy_auth', 'The proxy asks for a login', D.proxyAuth, asks: _off, set: (ref, on) async {
    if (on) await _proxyPassword(ref);
    await _put(ref, D.proxyAuth, on);
  }),
  _text('proxy_user', 'User name of the proxy', D.proxyUser, (v) => validProxyUser(v) ? v : null, '1 to 64 characters, no spaces or : @ /'),
  ControlSetting(
    'proxy_password', 'Password of the proxy; it can be set, never read', 'string',
    get: (_) => null,
    check: (_, v) => v is String && validProxyPassword(v) ? v : _refuse('proxy_password', '8 to 64 English letters, digits or symbols, except : @ /'),
    set: (ref, v) => ref.read(secretsProvider).setProxyPassword(v as String),
    asks: _always,
    secret: true,
  ),

  _bool('statistics', 'Keep how much went through', K.statistics, set: (ref, on) => ref.read(trafficLogProvider.notifier).setRecording(K.statistics, on)),
  _bool('usage_by_app_and_site', 'Also keep which app, site and server it was', K.usage, asks: _on, set: (ref, on) => ref.read(trafficLogProvider.notifier).setRecording(K.usage, on)),
];

ControlSetting controlSetting(String key) => controlSettings.where((s) => s.key == key).firstOrNull ?? (throw ControlError('There is no setting "$key"; list_settings has them all.'));
