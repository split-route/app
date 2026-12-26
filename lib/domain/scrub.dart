/// [text] without what says who or where somebody is: addresses, host names, links, emails, ids, keys and what is quoted, and each of
/// [known] (server names, say). It takes too much rather than too little.
String scrub(String text, {Iterable<String> known = const []}) {
  var s = text;
  for (final k in known.where((k) => k.trim().length > 1).toList()..sort((a, b) => b.length - a.length)) {
    s = s.replaceAll(RegExp(RegExp.escape(k), caseSensitive: false), '[name]');
  }
  for (final p in _lines) {
    s = s.replaceAllMapped(p, (m) => '${m[1]}[hidden]');
  }
  for (final (pattern, name) in _patterns) {
    s = s.replaceAll(pattern, name);
  }
  return s;
}

/// What the engine's log says after words of its own, where nothing in the value itself gives it away: a program's path (the account's name
/// is in it), who runs it, a neighbor, a Wi-Fi, a DNS answer, and a name with no dot in it.
final _lines = [
  RegExp(r'(found (?:process path|package name|user|user id|neighbor|neighbor hostname): ).*'),
  RegExp(r'(\bSSID=).*'),
  RegExp(r'(\b(?:cached|optimistic|exchanged|refreshed|rejected) [A-Z][A-Z0-9]* ).*'),
  RegExp(r'(\b(?:connection|packet) (?:from|to) |\b(?:failed|succeed) for |\blookup (?!failed|succeed))\S+'),
  RegExp(r'(\bsearch: )\[[^\]]*\]'),
];

final _patterns = [
  (RegExp(r'[a-z][a-z0-9+.-]*://\S+', caseSensitive: false), '[link]'),
  (RegExp(r'[^\s@"<>]+@[^\s@"<>]+'), '[account]'),
  (RegExp(r"'(?:/|[A-Za-z]:\\)[^']*'"), '[path]'),
  (RegExp(r'(?<![\w/\]])(?:/[^\s/:,]+){2,}/?|\b[A-Za-z]:\\\S+'), '[path]'),
  (RegExp('"[^"]*"|“[^”]*”|`[^`]*`'), '[text]'),
  (RegExp(r'\b[0-9a-f]{8}-[0-9a-f-]{8,}\b', caseSensitive: false), '[id]'),
  (RegExp(r'\b\d{1,3}(\.\d{1,3}){3}\b'), '[address]'),
  // IPv6, with a zone or not: at least two colons between hex.
  (RegExp(r'(?<![\w:])[0-9a-f]{0,4}(:[0-9a-f]{0,4}){2,}(%\w+)?', caseSensitive: false), '[address]'),
  (RegExp(r'(?<![\w.-])([\p{L}\p{N}_-]+\.)+[\p{L}][\p{L}\p{N}-]+', unicode: true), '[host]'),
  (RegExp(r'[A-Za-z0-9+/=_-]{20,}'), '[key]'),
  // A name with no dot, by its port.
  (RegExp(r'(?<![\w:.-])[A-Za-z][\w-]*:\d{1,5}\b'), '[address]'),
];
