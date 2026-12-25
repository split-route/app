import 'dart:io';

/// The IP address of a DNS resolver, in the one text the settings keep. The service accepts an address when it parses, has no zone
/// and prints back as it was written (Go's `netip`), so the app stores only that text: what is stored is always accepted. Hostnames,
/// zones, ports, spaces, IPv4-mapped IPv6 and addresses of no resolver (loopback, unspecified, link-local, multicast, reserved) are
/// refused here exactly as the service refuses them. Ported from the Swift app's `ResolverAddress`; the same vectors test both.
String? canonicalResolver(String input) {
  final s = input.trim();
  if (s.isEmpty || s.contains('%') || s.contains('/') || s.length > 45) return null;
  if (s.contains(':')) return _v6(s);
  final parts = s.split('.');
  if (parts.length != 4) return null;
  final o = <int>[];
  for (final p in parts) {
    if (p.isEmpty || p.length > 3 || !RegExp(r'^[0-9]+$').hasMatch(p) || (p != '0' && p.startsWith('0'))) return null;
    final n = int.parse(p);
    if (n > 255) return null;
    o.add(n);
  }
  // "This network", loopback, link-local, multicast and everything from 224 up: the queries go through a tunnel, so such an
  // address would be the server's own, or nothing.
  if (o[0] == 0 || o[0] == 127 || o[0] >= 224 || (o[0] == 169 && o[1] == 254)) return null;
  return o.join('.');
}

String? _v6(String s) {
  if (s.contains('.')) return null; // a dotted tail prints differently
  final a = InternetAddress.tryParse(s);
  if (a == null || a.type != InternetAddressType.IPv6) return null;
  final b = a.rawAddress;
  if (b.length != 16) return null;
  if (b.sublist(0, 10).every((x) => x == 0) && b[10] == 0xff && b[11] == 0xff) return null; // IPv4-mapped
  final g = [for (var i = 0; i < 16; i += 2) b[i] << 8 | b[i + 1]];
  if (b.every((x) => x == 0)) return null; // unspecified
  if (b.sublist(0, 15).every((x) => x == 0) && b[15] == 1) return null; // loopback
  if ((g[0] & 0xffc0) == 0xfe80 || b[0] == 0xff) return null; // link-local, multicast
  // The longest run of zero groups (two or more) is written "::"; the first one when two are as long.
  var bestStart = -1, bestLen = 0, i = 0;
  while (i < 8) {
    if (g[i] != 0) {
      i++;
      continue;
    }
    var j = i;
    while (j < 8 && g[j] == 0) {
      j++;
    }
    if (j - i > bestLen) {
      bestStart = i;
      bestLen = j - i;
    }
    i = j;
  }
  String hex(Iterable<int> xs) => xs.map((x) => x.toRadixString(16)).join(':');
  if (bestLen < 2) return hex(g);
  return '${hex(g.sublist(0, bestStart))}::${hex(g.sublist(bestStart + bestLen))}';
}

/// A resolver as the settings keep it: how it is asked, where, and the one text that holds all of it.
class ResolverEndpoint {
  const ResolverEndpoint({required this.type, required this.host, required this.port, required this.path, required this.text});

  /// udp, tcp, tls, https, h3 or quic (never empty).
  final String type;

  /// An IP address in its canonical text, or a lower-case name.
  final String host;

  /// 0 is the protocol's own port.
  final int port;

  /// The DoH path; empty is /dns-query, and only https and h3 have one.
  final String path;

  /// What is stored: the bare address when the port and path are the defaults and the host is an address (the shape of the presets),
  /// else `scheme://host[:port][path]`.
  final String text;
}

const _resolverSchemes = {'udp': 53, 'tcp': 53, 'tls': 853, 'https': 443, 'quic': 853, 'h3': 443};
final _resolverName = RegExp(r'^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)+$');
final _resolverPath = RegExp(r'^/[A-Za-z0-9/_.~%-]{0,127}$');

/// The host of a resolver: an address (see [canonicalResolver]) or a lower-case name of at least two labels whose last label is not
/// all digits, as core's ValidResolverHost has it.
String? _resolverHost(String s) {
  final ip = canonicalResolver(s);
  if (ip != null) return ip;
  final n = s.toLowerCase();
  if (n.length > 253 || !_resolverName.hasMatch(n) || n.endsWith('.localhost')) return null;
  return RegExp(r'^[0-9]+$').hasMatch(n.substring(n.lastIndexOf('.') + 1)) ? null : n;
}

/// Reads what a person typed as a resolver: an address (asked with [type]) or `scheme://host[:port][/path]` with a scheme of udp, tcp,
/// tls, https, h3 or quic, a host that is an address or a name, and a path for https and h3 only. Null when it is none of those.
ResolverEndpoint? parseResolverEndpoint(String input, {String type = 'udp'}) {
  final s = input.trim();
  if (s.isEmpty || s.contains(RegExp(r'[\s?#@\\]'))) return null;
  final at = s.indexOf('://');
  if (at < 0) {
    final ip = canonicalResolver(s);
    return ip == null ? null : ResolverEndpoint(type: type, host: ip, port: 0, path: '', text: ip);
  }
  final scheme = s.substring(0, at).toLowerCase();
  final own = _resolverSchemes[scheme];
  if (own == null) return null;
  var rest = s.substring(at + 3);
  var path = '';
  final slash = rest.indexOf('/');
  if (slash >= 0) {
    path = rest.substring(slash);
    rest = rest.substring(0, slash);
  }
  String host;
  String? portText;
  if (rest.startsWith('[')) {
    final end = rest.indexOf(']');
    if (end < 0) return null;
    host = rest.substring(1, end);
    final tail = rest.substring(end + 1);
    if (tail.isNotEmpty) {
      if (!tail.startsWith(':')) return null;
      portText = tail.substring(1);
    }
    if (!host.contains(':')) return null; // brackets are for IPv6 only
  } else {
    final parts = rest.split(':');
    if (parts.length > 2) return null;
    host = parts[0];
    if (parts.length == 2) portText = parts[1];
  }
  final h = _resolverHost(host);
  if (h == null) return null;
  var port = 0;
  if (portText != null) {
    final p = RegExp(r'^[0-9]{1,5}$').hasMatch(portText) ? int.parse(portText) : 0;
    if (p < 1 || p > 65535 || portText.startsWith('0')) return null;
    port = p == own ? 0 : p;
  }
  if (scheme == 'https' || scheme == 'h3' ? (path == '/dns-query' ? false : (path.isNotEmpty && !_resolverPath.hasMatch(path))) : path.isNotEmpty) return null;
  if (path == '/dns-query') path = '';
  final isIp = canonicalResolver(h) != null;
  if (isIp && port == 0 && path.isEmpty) return ResolverEndpoint(type: scheme, host: h, port: 0, path: '', text: h);
  final shown = h.contains(':') ? '[$h]' : h;
  return ResolverEndpoint(type: scheme, host: h, port: port, path: path, text: '$scheme://$shown${port == 0 ? '' : ':$port'}$path');
}
