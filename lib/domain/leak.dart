import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// The parts of the leak test that need no network: what an answer says, and whether it gives the person away.
enum LeakVerdict {
  /// The person's own address or resolver was not seen.
  safe,

  /// It was seen, because a routing rule sends the test's site outside the VPN.
  byRule,

  /// It was seen, though the rules send the test's site through the VPN.
  leak,

  /// The test could not tell.
  unknown,
}

/// Whether two addresses are of one line: the same IPv4 /24 (a provider that shares addresses among customers can give each connection
/// another one of a range), or the same IPv6 /64 (one home's).
bool sameLine(String a, String b) {
  final x = InternetAddress.tryParse(a), y = InternetAddress.tryParse(b);
  if (x == null || y == null || x.type != y.type) return false;
  final n = x.type == InternetAddressType.IPv4 ? 3 : 8;
  for (var i = 0; i < n; i++) {
    if (x.rawAddress[i] != y.rawAddress[i]) return false;
  }
  return true;
}

/// What a site that saw [seen] learned. [own] is the address outside the VPN and [exit] the server's, null when they are not known.
LeakVerdict judgeAddress(String seen, {String? own, String? exit}) {
  final isOwn = own != null && sameLine(seen, own), isExit = exit != null && sameLine(seen, exit);
  if (isOwn && isExit) return LeakVerdict.unknown; // both ways out are the same: nothing can be told apart
  if (isOwn) return LeakVerdict.leak;
  if (isExit) return LeakVerdict.safe;
  // Another address of the server, or another server by a rule. An own address of the other family says nothing about this one.
  final comparable = own != null && InternetAddress.tryParse(own)?.type == InternetAddress.tryParse(seen)?.type;
  return comparable ? LeakVerdict.safe : LeakVerdict.unknown;
}

/// A resolver that asked for the test's names.
typedef Resolver = ({String ip, String country, String network, int asn});

/// The resolvers in the answer of bash.ws: a list of {"ip", "country", "asn": "AS13335 CloudFlare Inc", "type": "dns"}.
List<Resolver> parseResolvers(String body) => [
  for (final e in jsonDecode(body) as List)
    if (e case {'type': 'dns', 'ip': final String ip})
      if (InternetAddress.tryParse(ip) != null)
        (
          ip: ip,
          country: '${e['country'] ?? ''}'.toUpperCase(),
          network: '${e['asn'] ?? ''}'.replaceFirst(RegExp(r'^AS\d+ '), ''),
          asn: int.tryParse(RegExp(r'^AS(\d+)').firstMatch('${e['asn'] ?? ''}')?[1] ?? '') ?? 0,
        ),
];

/// A leak is a resolver of the person's own provider ([ownAsn], 0 when not known).
LeakVerdict judgeResolvers(List<Resolver> seen, int ownAsn) {
  if (seen.isEmpty || ownAsn == 0) return LeakVerdict.unknown;
  return seen.any((r) => r.asn == ownAsn) ? LeakVerdict.leak : LeakVerdict.safe;
}

const _stunCookie = [0x21, 0x12, 0xA4, 0x42];

/// A STUN binding request (RFC 8489), what WebRTC sends to learn its own address.
Uint8List stunRequest(Random rnd) => Uint8List.fromList([0, 1, 0, 0, ..._stunCookie, for (var i = 0; i < 12; i++) rnd.nextInt(256)]);

/// The address in the answer to [request], or null when it isn't one.
String? stunAddress(Uint8List request, Uint8List answer) {
  if (answer.length < 20 || answer[0] != 1 || answer[1] != 1) return null;
  for (var i = 4; i < 20; i++) {
    if (answer[i] != request[i]) return null;
  }
  for (var at = 20; at + 4 <= answer.length;) {
    final type = answer[at] << 8 | answer[at + 1], length = answer[at + 2] << 8 | answer[at + 3];
    final v = at + 4;
    if (v + length > answer.length) return null;
    if ((type == 0x0020 || type == 0x0001) && length >= 8) {
      final size = answer[v + 1] == 1 ? 4 : 16;
      if (length < 4 + size) return null;
      final mask = type == 0x0020 ? request.sublist(4, 20) : Uint8List(16);
      return InternetAddress.fromRawAddress(Uint8List.fromList([for (var i = 0; i < size; i++) answer[v + 4 + i] ^ mask[i]])).address;
    }
    at = v + (length + 3) ~/ 4 * 4;
  }
  return null;
}
