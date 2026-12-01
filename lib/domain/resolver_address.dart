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
