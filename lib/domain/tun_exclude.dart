import 'dart:io' show InternetAddress, InternetAddressType;
import 'dart:typed_data';

import 'fake_ip_range.dart' show defaultFakeIpRange;

/// The networks the tunnel leaves out, as typed: one per line or separated by commas or spaces, an address alone being a network of one.
/// [networks] are in the one text the service accepts (core: `config.ValidTunExclude`; the same vectors test both), without repeats;
/// [bad] is the first entry it would refuse, and why.
enum TunExcludeProblem { invalid, tooWide, own, tooMany }

const maxTunExclude = 64;

({List<String> networks, (String, TunExcludeProblem)? bad}) parseTunExclude(String text, {String fakeIpRange = ''}) {
  // The tunnel's own addresses and the fake ones: the service answers on them.
  final own = [
    for (final n in ['172.19.0.0/30', 'fdfe:dcba:9876::/126', fakeIpRange.isEmpty ? defaultFakeIpRange : fakeIpRange]) ?_parse(n),
  ];
  final out = <String>{};
  (String, TunExcludeProblem)? bad;
  for (final entry in text.split(RegExp(r'[\s,]+')).where((e) => e.isNotEmpty)) {
    final n = _parse(entry);
    final TunExcludeProblem? why = n == null
        ? TunExcludeProblem.invalid
        : n.bits < (n.bytes.length == 4 ? 8 : 16)
            ? TunExcludeProblem.tooWide
            : own.any((o) => _overlap(o, n))
                ? TunExcludeProblem.own
                : out.length >= maxTunExclude && !out.contains(n.text)
                    ? TunExcludeProblem.tooMany
                    : null;
    if (why == null) {
      out.add(n!.text);
    } else {
      bad ??= (entry, why);
    }
  }
  return (networks: [...out], bad: bad);
}

class _Net {
  _Net(this.bytes, this.bits);
  final Uint8List bytes; // host bits clear
  final int bits;
  String get text => '${InternetAddress.fromRawAddress(bytes).address}/$bits';
}

_Net? _parse(String s) {
  final parts = s.split('/');
  final a = parts.length > 2 || parts[0].contains('%') ? null : InternetAddress.tryParse(parts[0]);
  if (a == null || a.type == InternetAddressType.unix) return null;
  final raw = Uint8List.fromList(a.rawAddress);
  // An IPv4 address written as IPv6 (::ffff:203.0.113.1) is refused by the service.
  if (raw.length == 16 && raw.take(10).every((b) => b == 0) && raw[10] == 0xff && raw[11] == 0xff) return null;
  final max = raw.length * 8;
  final bits = parts.length == 1 ? max : (RegExp(r'^\d{1,3}$').hasMatch(parts[1]) ? int.parse(parts[1]) : -1);
  if (bits < 0 || bits > max) return null;
  for (var i = 0; i < raw.length; i++) {
    final keep = (bits - i * 8).clamp(0, 8);
    raw[i] &= 0xff << (8 - keep) & 0xff;
  }
  return _Net(raw, bits);
}

bool _overlap(_Net a, _Net b) {
  if (a.bytes.length != b.bytes.length) return false;
  final bits = a.bits < b.bits ? a.bits : b.bits;
  for (var i = 0; i < a.bytes.length; i++) {
    final keep = (bits - i * 8).clamp(0, 8);
    final mask = 0xff << (8 - keep) & 0xff;
    if (a.bytes[i] & mask != b.bytes[i] & mask) return false;
  }
  return true;
}
