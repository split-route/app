import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/features/routing/routing_page.dart';

void main() {
  test('a drag among the shown rules keeps the hidden ones in place', () {
    // b and d are hidden; c is dragged above a.
    expect(placeShown(['a', 'b', 'c', 'd', 'e'], ['c', 'a', 'e']), ['c', 'b', 'a', 'd', 'e']);
    expect(placeShown(['a', 'b'], ['b', 'a']), ['b', 'a']);
  });
}
