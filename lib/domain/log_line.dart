enum LogLevel { info, warn, error }

/// One line of a log.
class LogLine {
  const LogLine(this.text, {this.level = LogLevel.info, this.at, this.since});

  /// A line as the service keeps it: `INFO[0005] text`, with terminal colors. The service's own notes are only text. A service before
  /// [at] was added has only the seconds since its engine started.
  factory LogLine.parse(String line, {DateTime? at}) {
    final plain = line.replaceAll(_colors, '');
    final m = _prefix.firstMatch(plain);
    if (m == null) return LogLine(plain, at: at);
    return LogLine(
      m[3]!,
      level: switch (m[1]) { 'WARN' => LogLevel.warn, 'ERROR' || 'FATAL' || 'PANIC' => LogLevel.error, _ => LogLevel.info },
      at: at,
      since: Duration(seconds: int.parse(m[2]!)),
    );
  }

  /// The service's answer: [atMs] has a time for each of [lines], or is empty.
  static List<LogLine> parseAll(List<String> lines, List<int> atMs) => [
    for (final (i, s) in lines.indexed) LogLine.parse(s, at: atMs.length == lines.length ? DateTime.fromMillisecondsSinceEpoch(atMs[i]) : null),
  ];

  final String text;
  final LogLevel level;
  final DateTime? at;
  final Duration? since;

  /// The date and the time, `2026-12-26 12:49:03`, or the time since the engine started, `01:05`.
  String get time {
    if (at case final at?) return '${at.year}-${_two(at.month)}-${_two(at.day)} ${_two(at.hour)}:${_two(at.minute)}:${_two(at.second)}';
    if (since case final since?) return '${since.inHours > 0 ? '${since.inHours}:' : ''}${_two(since.inMinutes % 60)}:${_two(since.inSeconds % 60)}';
    return '';
  }

  LogLine withText(String text) => LogLine(text, level: level, at: at, since: since);

  @override
  String toString() => [if (time.isNotEmpty) time, level.name.toUpperCase(), text].join(' ');
}

String _two(int n) => '$n'.padLeft(2, '0');

/// [a] and [b], each in its own order, as one list by time. Both have their times.
List<LogLine> byTime(List<LogLine> a, List<LogLine> b) {
  final out = <LogLine>[];
  var j = 0;
  for (final x in a) {
    while (j < b.length && b[j].at!.isBefore(x.at!)) {
      out.add(b[j++]);
    }
    out.add(x);
  }
  return out..addAll(b.skip(j));
}

final _colors = RegExp('\x1B\\[[0-9;]*m');
final _prefix = RegExp(r'^(TRACE|DEBUG|INFO|WARN|ERROR|FATAL|PANIC)\[(\d+)\] ?(.*)$', dotAll: true);

/// How many of [now]'s first lines were already in [before]: the service keeps only its last lines, so the old ones leave from the front.
int seenLines(List<String> before, List<String> now) {
  for (var n = before.length < now.length ? before.length : now.length; n > 0; n--) {
    var i = 0;
    while (i < n && before[before.length - n + i] == now[i]) {
      i++;
    }
    if (i == n) return n;
  }
  return 0;
}
