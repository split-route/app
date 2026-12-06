/// The range FakeIP answers come from, in the one text the settings keep. The service accepts a range when it is a canonical IPv4 CIDR with a
/// prefix from /8 to /16 that overlaps no private, loopback, link-local, multicast or reserved range and not the tunnel's own
/// (core: `config.ValidFakeIPRange`; the same vectors test both). '' is the default.
const defaultFakeIpRange = '198.18.0.0/15';

// First address and last address of each range a fake range may not touch (the tunnel's own is 172.19.0.0/30).
const _forbidden = <(int, int)>[
  (0x00000000, 0x00ffffff), // 0.0.0.0/8
  (0x0a000000, 0x0affffff), // 10.0.0.0/8
  (0x7f000000, 0x7fffffff), // 127.0.0.0/8
  (0xa9fe0000, 0xa9feffff), // 169.254.0.0/16
  (0xac100000, 0xac1fffff), // 172.16.0.0/12 (holds the tunnel's)
  (0xc0a80000, 0xc0a8ffff), // 192.168.0.0/16
  (0xe0000000, 0xffffffff), // 224.0.0.0/3
];

/// The canonical text of [input], or null when the service would refuse it.
String? canonicalFakeIpRange(String input) {
  final s = input.trim();
  final m = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})/(\d{1,2})$').firstMatch(s);
  if (m == null) return null;
  final o = [for (var i = 1; i <= 4; i++) m.group(i)!];
  if (o.any((p) => p.length > 1 && p.startsWith('0'))) return null; // not canonical
  final n = o.map(int.parse).toList();
  final bitsText = m.group(5)!;
  if (bitsText.length > 1 && bitsText.startsWith('0')) return null;
  final bits = int.parse(bitsText);
  if (n.any((x) => x > 255) || bits < 8 || bits > 16) return null;
  final base = n[0] << 24 | n[1] << 16 | n[2] << 8 | n[3];
  final size = 1 << (32 - bits);
  if (base % size != 0) return null; // host bits set
  final last = base + size - 1;
  for (final (lo, hi) in _forbidden) {
    if (base <= hi && last >= lo) return null;
  }
  return s;
}
