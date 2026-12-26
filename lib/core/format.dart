/// Speeds are written in bits by default (`12.4 Mbps`) and sizes in bytes (`1.55 MB`), decimal, as in the macOS app.
enum SpeedUnit { bits, bytes }

({String value, String unit}) speedParts(double bytesPerSecond, SpeedUnit unit) {
  if (unit == SpeedUnit.bytes) {
    return _scale(bytesPerSecond, const ['B/s', 'KB/s', 'MB/s', 'GB/s']);
  }
  return _scale(bytesPerSecond * 8, const ['bps', 'Kbps', 'Mbps', 'Gbps']);
}

String speedText(double bytesPerSecond, SpeedUnit unit) {
  final p = speedParts(bytesPerSecond, unit);
  return '${p.value} ${p.unit}';
}

String bytesText(num bytes) {
  final p = _scale(bytes.toDouble(), const ['B', 'KB', 'MB', 'GB', 'TB']);
  return '${p.value} ${p.unit}';
}

/// The smallest round step (1, 2 or 5 times a power of ten, whole) of at least [min], for the lines of a chart's axis.
double axisStep(double min) {
  var power = 1.0;
  while (power * 10 <= min) {
    power *= 10;
  }
  return [1, 2, 5, 10].map((m) => m * power).firstWhere((s) => s >= min);
}

/// A size or a speed as an axis label, without the zeros that say nothing: `50 Mbps` for `50.0 Mbps`, `4.5 Mbps` for `4.50 Mbps`.
String axisText(String text) => text.replaceFirstMapped(RegExp(r'\.(\d*?)0+(?= )'), (m) => m[1]!.isEmpty ? '' : '.${m[1]}');

/// Used of the total in the total's unit, so the unit is written once: `230 / 400 GB`, `0.1 / 400 GB`. No total (no limit) is `∞`,
/// in the unit of what was used.
String usageText(num usedBytes, num? totalBytes) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  final ref = (totalBytes ?? usedBytes).toDouble();
  var i = 0;
  var div = 1.0;
  while (ref / div >= 1000 && i < units.length - 1) {
    div *= 1000;
    i++;
  }
  String n(double v) => v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
  final used = n(usedBytes / div);
  final total = totalBytes == null ? '\u221E' : n(totalBytes / div);
  return '$used / $total ${units[i]}';
}

({String value, String unit}) _scale(double v, List<String> units) {
  var i = 0;
  while (v >= 1000 && i < units.length - 1) {
    v /= 1000;
    i++;
  }
  final digits = i == 0 ? 0 : (v >= 100 ? 0 : (v >= 10 ? 1 : 2));
  return (value: v.toStringAsFixed(digits), unit: units[i]);
}

/// `HH:MM:SS`.
String uptime(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(s ~/ 3600)}:${two(s % 3600 ~/ 60)}:${two(s % 60)}';
}

/// What is left of a pause, as Android's own countdown writes it: `14:59`, from an hour on `1:00:00`.
String countdown(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  String two(int n) => n.toString().padLeft(2, '0');
  final h = s ~/ 3600;
  return h > 0 ? '$h:${two(s % 3600 ~/ 60)}:${two(s % 60)}' : '${two(s ~/ 60)}:${two(s % 60)}';
}

/// A duration by its largest unit, whole: `45s`, `2m`, `3h`, `2d`.
String shortDuration(Duration d) {
  if (d.inDays > 0) return '${d.inDays}d';
  if (d.inHours > 0) return '${d.inHours}h';
  if (d.inMinutes > 0) return '${d.inMinutes}m';
  return '${d.isNegative ? 0 : d.inSeconds}s';
}
