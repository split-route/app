import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/smart_select.dart';
import 'package:splitroute/store/database.dart';

Server s(String id, {String protocol = 'vless', String? sub}) => Server(
  id: id,
  name: id,
  protocol: protocol,
  options: '{}',
  needsAuth: false,
  keyEncrypted: false,
  subscriptionId: sub,
  serverOverride: '',
  country: '',
  sourceSha: '',
  warning: '',
  position: 0,
);

void main() {
  group('smartPick', () {
    test('stays when it is the best, or the others are not faster by more than the tolerance', () {
      expect(
        smartPick(active: 'a', results: {'a': 100, 'b': 150}, tolerance: 100),
        isNull,
      );
      expect(
        smartPick(active: 'a', results: {'a': 300, 'b': 250}, tolerance: 100),
        isNull,
        reason: 'faster, but not by more than 100',
      );
      expect(
        smartPick(active: 'a', results: {'a': 300, 'b': 150}, tolerance: 100),
        'b',
      );
    });
    test('leaves a server that did not answer, and takes the first with no active one', () {
      expect(
        smartPick(active: 'a', results: {'b': 400, 'c': 200}, tolerance: 100),
        'c',
      );
      expect(
        smartPick(active: null, results: {'b': 400, 'c': 200}, tolerance: 100),
        'c',
      );
      expect(
        smartPick(active: 'a', results: {}, tolerance: 100),
        isNull,
        reason: 'nothing answered: nothing changes',
      );
    });
    test('equal times pick the same server every time', () {
      expect(
        smartPick(active: 'x', results: {'b': 100, 'a': 100}, tolerance: 0),
        'a',
      );
    });
  });

  group('smartPool', () {
    final now = DateTime(2026, 12, 1, 12);
    final all = [
      s('a', sub: 'g1'),
      s('b', sub: 'g2'),
      s('c', sub: 'g1'),
      s('o', protocol: 'openvpn', sub: 'g1'),
      s('d', sub: 'g1'),
    ];

    test('active first, its own group next, sessions never', () {
      final p = smartPool(
        all,
        active: all[0],
        scope: SmartScope.all,
        leftAt: {},
        now: now,
      );
      expect(p.map((x) => x.id), ['a', 'c', 'd', 'b']);
    });
    test('the group scope keeps only the group', () {
      expect(
        smartPool(
          all,
          active: all[0],
          scope: SmartScope.group,
          leftAt: {},
          now: now,
        ).map((x) => x.id),
        ['a', 'c', 'd'],
      );
    });
    test('a server left in the last ten minutes is skipped', () {
      final left = {
        'c': now.subtract(const Duration(minutes: 3)),
        'd': now.subtract(const Duration(minutes: 11)),
      };
      expect(
        smartPool(
          all,
          active: all[0],
          scope: SmartScope.all,
          leftAt: left,
          now: now,
        ).map((x) => x.id),
        ['a', 'd', 'b'],
      );
    });
  });
}
