import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/leak.dart';

void main() {
  test('an address is judged by the line it belongs to', () {
    LeakVerdict v(String seen, {String? own = '198.51.100.7', String? exit = '203.0.113.5'}) => judgeAddress(seen, own: own, exit: exit);
    expect(v('203.0.113.5'), LeakVerdict.safe);
    expect(v('198.51.100.7'), LeakVerdict.leak);
    expect(v('198.51.100.200'), LeakVerdict.leak, reason: 'a provider that shares addresses gives each connection another of the range');
    expect(v('192.0.2.1'), LeakVerdict.safe, reason: "another of the server's, or another server by a rule");
    expect(v('192.0.2.1', own: null), LeakVerdict.unknown);
    expect(v('192.0.2.1', own: '2001:db8::1'), LeakVerdict.unknown, reason: 'the own IPv4 address is not known');
    expect(v('203.0.113.5', own: null), LeakVerdict.safe);
    expect(v('203.0.113.5', own: '203.0.113.5'), LeakVerdict.unknown);
    expect(sameLine('2001:db8:1:2::1', '2001:db8:1:2:ffff::9'), isTrue);
    expect(sameLine('2001:db8:1:2::1', '2001:db8:1:3::1'), isFalse);
  });

  test("a resolver of the person's provider is a leak", () {
    final seen = parseResolvers('[{"ip":"198.51.100.7","asn":"AS64500 Home","type":"ip"},{"ip":"192.0.2.9","country":"de","asn":"AS13335 CloudFlare Inc","type":"dns"},{"ip":"DNS may be leaking.","asn":"","type":"conclusion"}]');
    expect(seen, [(ip: '192.0.2.9', country: 'DE', network: 'CloudFlare Inc', asn: 13335)]);
    expect(judgeResolvers(seen, 64500), LeakVerdict.safe);
    expect(judgeResolvers(seen, 13335), LeakVerdict.leak);
    expect(judgeResolvers(seen, 0), LeakVerdict.unknown);
    expect(judgeResolvers(const [], 64500), LeakVerdict.unknown);
  });

  test('the address in a STUN answer is read, and any other packet is not', () {
    final ask = stunRequest(Random(1));
    // XOR-MAPPED-ADDRESS after an attribute of an odd length: 192.0.2.1, each byte masked with the cookie's.
    final answer = Uint8List.fromList([1, 1, 0, 20, ...ask.sublist(4), 0x80, 0x22, 0, 3, 65, 66, 67, 0, 0, 0x20, 0, 8, 0, 1, 1, 2, 192 ^ 0x21, 0 ^ 0x12, 2 ^ 0xA4, 1 ^ 0x42]);
    expect(stunAddress(ask, answer), '192.0.2.1');
    expect(stunAddress(stunRequest(Random(2)), answer), isNull, reason: 'the answer to another question');
    for (var n = 0; n < answer.length; n++) {
      expect(stunAddress(ask, answer.sublist(0, n)), isNull);
    }
  });
}
