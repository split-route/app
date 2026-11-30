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
