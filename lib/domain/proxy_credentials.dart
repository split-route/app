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

/// The HTTP port that is used beside the SOCKS [port]: the saved one, or the next when they are the same.
int httpPortBeside(int port, int saved) => saved != port ? saved : (port < 65535 ? port + 1 : port - 1);

/// A password of the person's own: characters a proxy address can hold (plain ASCII: programs disagree on how to send others), and not
/// one that is guessed quickly over the network.
bool validProxyPassword(String s) => s.length >= 8 && validProxyUser(s) && !s.contains(RegExp(r'[^\x21-\x7e]'));

bool validProxyUser(String s) => s.isNotEmpty && s.length <= 64 && !s.contains(RegExp(r'[\s\x00-\x1f\x7f:@/]'));
