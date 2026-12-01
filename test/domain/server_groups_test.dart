import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/server_groups.dart';
import 'package:splitroute/models/models.dart';

void main() {
  Server s(String id, [String? group]) => Server(id: id, name: id, protocol: 'vless', flag: '', groupId: group);

  test('hand-added servers come first with no title, then each subscription in its order; empty groups are left out', () {
    final g = groupServers([s('a', 'x'), s('b'), s('c', 'y'), s('d'), s('e', 'x')], const [Subscription(id: 'y', name: 'Y'), Subscription(id: 'x', name: 'X'), Subscription(id: 'z', name: 'Z')]);
    expect(g.map((e) => e.title), [null, 'Y', 'X']);
    expect(g.map((e) => e.servers.map((v) => v.id).toList()), [['b', 'd'], ['c'], ['a', 'e']]);
  });

  test('no hand-added servers means no untitled group', () {
    expect(groupServers([s('a', 'x')], const [Subscription(id: 'x', name: 'X')]).map((e) => e.title), ['X']);
    expect(groupServers(const [], const []), isEmpty);
  });
}
