import 'dart:convert';

/// The service counts a tunnel or list name in UTF-8 bytes (`len(name) > 64` in Go), the database in characters and Dart in
/// UTF-16 units. A name that is short in one can be too long in another, and the service then refuses the whole snapshot: no
/// server runs. Every name is capped here, by bytes, without splitting a character.
const maxNameBytes = 64;

int nameBytes(String s) => utf8.encode(s).length;

/// [s] cut to at most [bytes] UTF-8 bytes at a character boundary.
String capName(String s, [int bytes = maxNameBytes]) {
  var n = 0;
  final out = StringBuffer();
  for (final r in s.runes) {
    final w = utf8.encode(String.fromCharCode(r)).length;
    if (n + w > bytes) break;
    n += w;
    out.writeCharCode(r);
  }
  return out.toString();
}
