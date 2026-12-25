/// [text] without what says who or where somebody is: addresses, host names, links, emails, ids, keys and what is quoted, and each of
/// [known] (server names, say). It takes too much rather than too little.
String scrub(String text, {Iterable<String> known = const []}) {
  var s = text;
  for (final k in known.where((k) => k.trim().length > 1).toList()..sort((a, b) => b.length - a.length)) {
    s = s.replaceAll(RegExp(RegExp.escape(k), caseSensitive: false), '[name]');
  }
  for (final (pattern, name) in _patterns) {
    s = s.replaceAll(pattern, name);
  }
  return s;
}

final _patterns = [
  (RegExp(r'[a-z][a-z0-9+.-]*://\S+', caseSensitive: false), '[link]'),
  (RegExp(r'[^\s@"<>]+@[^\s@"<>]+'), '[account]'),
  (RegExp('"[^"]*"|“[^”]*”|`[^`]*`'), '[text]'),
  (RegExp(r'\b[0-9a-f]{8}-[0-9a-f-]{8,}\b', caseSensitive: false), '[id]'),
  (RegExp(r'\b\d{1,3}(\.\d{1,3}){3}\b'), '[address]'),
  // IPv6, with a zone or not: at least two colons between hex.
  (RegExp(r'(?<![\w:])[0-9a-f]{0,4}(:[0-9a-f]{0,4}){2,}(%\w+)?', caseSensitive: false), '[address]'),
  (RegExp(r'(?<![\w.-])([\p{L}\p{N}_-]+\.)+[\p{L}][\p{L}\p{N}-]+', unicode: true), '[host]'),
  (RegExp(r'[A-Za-z0-9+/=_-]{20,}'), '[key]'),
];
