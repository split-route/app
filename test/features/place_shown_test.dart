import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/features/routing/routing_page.dart';
import 'package:splitroute/models/models.dart';

void main() {
  test('a drag among the shown rules keeps the hidden ones in place', () {
    // b and d are hidden; c is dragged above a.
    expect(placeShown(['a', 'b', 'c', 'd', 'e'], ['c', 'a', 'e']), ['c', 'b', 'a', 'd', 'e']);
    expect(placeShown(['a', 'b'], ['b', 'a']), ['b', 'a']);
  });

  test('threat protection, which is not shown, stays right ahead of the other built-in rules', () {
    RoutingRule rule(String id, [String? builtin]) =>
        RoutingRule(id: id, name: id, note: '', action: RuleAction.block, kind: builtin == null ? RuleKind.custom : RuleKind.builtin, builtin: builtin);
    final rules = [rule('6', 'ipv6'), rule('mine'), rule('t', 'threats'), rule('ads', 'ads'), rule('lan', 'lan')];
    expect(placeThreats(rules, ['6', 'mine', 't', 'lan', 'ads']), ['6', 'mine', 't', 'lan', 'ads']);
    expect(placeThreats(rules, ['6', 'lan', 't', 'mine', 'ads']), ['6', 't', 'lan', 'mine', 'ads']);
    expect(placeThreats([rule('a'), rule('b')], ['b', 'a']), ['b', 'a']);
  });
}
