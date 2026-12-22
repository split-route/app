import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/core/format.dart';

void main() {
  test('a short duration is its largest unit, whole', () {
    for (final (seconds, want) in [(-3, '0s'), (0, '0s'), (59, '59s'), (60, '1m'), (3599, '59m'), (3600, '1h'), (86399, '23h'), (86400 * 2, '2d')]) {
      expect(shortDuration(Duration(seconds: seconds)), want);
    }
  });

  test('usage is written with one unit, in the total\'s', () {
    expect(usageText(230e9, 400e9), '230 / 400 GB');
    expect(usageText(0.1e9, 400e9), '0.1 / 400 GB');
    expect(usageText(12.34e9, 429e9), '12.3 / 429 GB');
    expect(usageText(190e9, null), '190 / \u221E GB');
    expect(usageText(1.5e12, 2e12), '1.5 / 2 TB');
  });
}
