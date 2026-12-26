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

  test('an axis goes in round steps, labeled without empty decimals', () {
    for (final (min, want) in [(0.25, 1), (1, 1), (1.5, 2), (180e6, 200e6), (200e6, 200e6), (201e6, 500e6), (600e6, 1e9)]) {
      expect(axisStep(min.toDouble()), want, reason: '$min');
    }
    for (final (text, want) in [('50.0 Mbps', '50 Mbps'), ('4.50 Mbps', '4.5 Mbps'), ('1.25 MB', '1.25 MB'), ('200 MB', '200 MB'), ('0 B', '0 B')]) {
      expect(axisText(text), want);
    }
  });

  test('what is left of a pause counts down as minutes and seconds, with hours only when there are any', () {
    expect([for (final s in [900, 899, 59, 0, -3, 3600, 86399]) countdown(Duration(seconds: s))], ['15:00', '14:59', '00:59', '00:00', '00:00', '1:00:00', '23:59:59']);
  });
}
