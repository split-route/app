import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/log_line.dart';
import 'package:splitroute/state/logs.dart' show scrubLines;

void main() {
  test('a line is read as sing-box writes it: colors, level and seconds', () {
    final x = LogLine.parse('\x1B[33mWARN\x1B[0m[0065] \x1B[38;5;42m[123 5ms]\x1B[0m dns: slow');
    expect((x.level, x.time, x.text), (LogLevel.warn, '01:05', '[123 5ms] dns: slow'));
    expect(LogLine.parse('\x1B[31mFATAL\x1B[0m[3725] gone').toString(), '1:02:05 ERROR gone');
    final note = LogLine.parse('auto: the network changed');
    expect((note.level, note.time, note.text), (LogLevel.info, '', 'auto: the network changed'));
  });

  test('with its time a line has the date and the time of day, and the year for another reader', () {
    final at = DateTime(2026, 12, 6, 9, 5, 3);
    final [x, note] = LogLine.parseAll(const ['INFO[0005] up', 'auto: x'], [at.millisecondsSinceEpoch, at.millisecondsSinceEpoch]);
    expect((x.time, '$x'), ('2026-12-06 09:05:03', '2026-12-06 09:05:03 INFO up'));
    expect(note.time, '2026-12-06 09:05:03');
    // An older service sends none.
    expect(LogLine.parseAll(const ['INFO[0005] up'], const []).single.time, '00:05');
  });

  test('a scrubbed line keeps its time', () {
    final x = LogLine('dial 10.0.0.1:443 for Office', level: LogLevel.error, at: DateTime(2026, 12, 6, 9, 5, 3));
    expect(scrubLines([x], const ['Office']), '2026-12-06 09:05:03 ERROR dial [address]:443 for [name]');
  });

  test('two logs become one by time', () {
    LogLine at(String s, int ms) => LogLine(s, at: DateTime.fromMillisecondsSinceEpoch(ms));
    expect([for (final x in byTime([at('a', 1), at('b', 5)], [at('x', 0), at('y', 3), at('z', 9)])) x.text], ['x', 'a', 'y', 'b', 'z']);
  });

  test('lines seen before are found again after the oldest have left', () {
    expect(seenLines(const [], const ['a']), 0);
    expect(seenLines(const ['a', 'b', 'c'], const ['b', 'c', 'd']), 2);
    expect(seenLines(const ['a', 'a', 'a'], const ['a', 'a', 'a', 'a']), 3);
    expect(seenLines(const ['a', 'b'], const ['x', 'y']), 0);
  });
}
