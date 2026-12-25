import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/auto_connect.dart';

NetworkNow net(String kind, {String key = '', String name = '', String id = 'n1'}) => (kind: kind, key: key, name: name, id: id);

void main() {
  test('what auto-connect wants on each network', () {
    bool? wants(String kind, {bool trusted = false, bool mobile = true, bool holdOn = false}) => autoConnectWants(net(kind), trusted: trusted, mobile: mobile, holdOn: holdOn);
    expect(wants('wifi'), isTrue);
    expect(wants('wifi', trusted: true), isFalse);
    expect(wants('ethernet', trusted: true), isFalse);
    expect(wants('ethernet'), isNull);
    expect(wants('cellular'), isTrue);
    expect(wants('cellular', mobile: false), isNull);
    expect(wants(''), isNull);
    expect(wants('wifi', trusted: true, holdOn: true), isNull, reason: 'the kill switch is never lifted without the person');
    expect(wants('wifi', holdOn: true), isTrue);
  });

  test('a network is trusted by its address, never by its name; access points of one name are one network', () {
    var all = addTrusted(const [], 'Home', 'AA:00');
    all = addTrusted(all, 'Home', 'aa:01');
    all = addTrusted(all, 'Home', 'aa:01');
    all = addTrusted(all, 'Office', 'bb:00');
    expect([for (final n in all) (n.name, n.keys.join(','))], [('Home', 'aa:00,aa:01'), ('Office', 'bb:00')]);
    final back = parseTrusted(encodeTrusted(all));
    expect(isTrusted(back, net('wifi', key: 'aa:00', name: 'x')), isTrue);
    expect(isTrusted(back, net('wifi', key: 'cc:00', name: 'Home')), isFalse);
    expect(isTrusted(back, net('wifi', name: 'Home')), isFalse);
    expect(parseTrusted('nonsense'), isEmpty);
    expect(parseTrusted('{"a":1}'), isEmpty);
  });

  test('roaming inside a Wi-Fi is the same stay, unless it stops being trusted', () {
    String stay(NetworkNow n, {bool trusted = false}) => networkStay(n, trusted: trusted);
    expect(stay(net('wifi', key: 'a', name: 'Cafe')), stay(net('wifi', key: 'b', name: 'Cafe', id: 'n2')));
    expect(stay(net('wifi', key: 'a', name: 'Home'), trusted: true), isNot(stay(net('wifi', key: 'b', name: 'Home'))));
    expect(stay(net('wifi')), isNot(stay(net('wifi', id: 'n2'))), reason: 'nothing known of either');
    expect(stay(net('cellular')), stay(net('cellular', id: 'n2')));
  });
}
