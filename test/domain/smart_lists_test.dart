import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/smart_lists.dart';
import 'package:splitroute/domain/smart_select.dart';
import 'package:splitroute/store/database.dart';

Server s(String id, {String? sub}) => Server(
  id: id,
  name: id,
  protocol: 'vless',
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
  test('lists survive a round trip, and garbage is no lists', () {
    final raw = encodeSmartLists([
      SmartList('l1', 'Fast', {'t1', 't2'}),
    ]);
    final back = decodeSmartLists(raw).single;
    expect(
      [back.id, back.name, back.servers],
      [
        'l1',
        'Fast',
        {'t1', 't2'},
      ],
    );
    expect(decodeSmartLists('not json'), isEmpty);
    expect(decodeSmartLists(''), isEmpty);
  });

  test('a removed server leaves every list, and a list that is gone or empty is every server again', () {
    final lists = withoutServers(
      [
        SmartList('l1', 'A', {'t1', 't2'}),
        SmartList('l2', 'B', {'t3'}),
      ],
      {'t1'},
    );
    expect(lists.map((l) => l.servers), [
      {'t1'},
      <String>{},
    ]);
    expect(validScope(scopeOfList('l1'), lists), scopeOfList('l1'));
    expect(validScope(scopeOfList('l2'), lists), 'all');
    expect(validScope(scopeOfList('zzz'), lists), 'all');
    expect(validScope('group', lists), 'group');
    expect(listIdOf('list:l1'), 'l1');
    expect(listIdOf('all'), isNull);
  });

  test('a custom scope offers only the list, never a session server, with the active one first', () {
    final all = [
      s('a'),
      s('b'),
      s('c'),
      Server(
        id: 'o',
        name: 'o',
        protocol: 'openvpn',
        options: '',
        needsAuth: false,
        keyEncrypted: false,
        serverOverride: '',
        country: '',
        sourceSha: '',
        warning: '',
        position: 0,
      ),
    ];
    final pool = smartPool(
      all,
      active: all[0],
      scope: SmartScope.custom,
      custom: {'c', 'o'},
      leftAt: {},
      now: DateTime(2026),
    );
    expect(pool.map((x) => x.id), ['a', 'c']);
  });
}
