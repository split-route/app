import 'dart:math';

/// A password for the local proxy: 20 characters of a 62-letter alphabet from the system's secure source (about 119 bits).
String newProxyPassword() {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  final r = Random.secure();
  return String.fromCharCodes(List.generate(20, (_) => alphabet.codeUnitAt(r.nextInt(alphabet.length))));
}

bool validProxyPort(String s) {
  final n = int.tryParse(s);
  return n != null && n >= 1024 && n <= 65535 && '$n' == s;
}

bool validProxyUser(String s) => s.isNotEmpty && s.length <= 64 && !s.contains(RegExp(r'[\s\x00-\x1f\x7f:@/]'));
