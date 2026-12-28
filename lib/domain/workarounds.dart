import 'dart:convert';

/// Another way to make the same server's TLS handshake: what a network that blocks the usual one may let through.
enum TlsWay {
  /// Split into TCP packets, or into TLS records.
  fragment,
  record,

  /// In one piece, where it is split now: some networks cut exactly the split ones.
  whole,

  /// As Chrome makes it.
  chrome,
}

/// The options of a server's other TLS ways, by [TlsWay]; empty for one with no TLS over TCP. [fragment], [record] and [fingerprint] are the
/// settings in use. What the server's own options say wins over the settings in the core (applyFragment, applyFingerprint), so a way the
/// settings could not bring about is not offered.
Map<TlsWay, String> tlsWays(String protocol, String options, {bool fragment = false, bool record = false, String fingerprint = ''}) {
  if (!const {'vless', 'vmess', 'trojan'}.contains(protocol)) return const {};
  final Object? o;
  try {
    o = jsonDecode(options);
  } on FormatException {
    return const {};
  }
  if (o is! Map<String, dynamic>) return const {};
  final tls = o['tls'];
  if (tls is! Map<String, dynamic> || tls['enabled'] != true) return const {};
  if (tls['reality'] case {'enabled': true}) return const {}; // it is not split, and has a browser's handshake already
  String having(Map<String, Object> more) => jsonEncode({...o as Map<String, dynamic>, 'tls': {...tls, ...more}});
  final own = tls.containsKey('fragment') || tls.containsKey('record_fragment');
  return {
    if (!own) ...{
      if (!fragment) TlsWay.fragment: having({'fragment': true}),
      if (!record || fragment) TlsWay.record: having({'record_fragment': true}),
      if (fragment || record) TlsWay.whole: having({'fragment': false}),
    },
    if (!tls.containsKey('utls') && fingerprint != 'chrome') TlsWay.chrome: having({'utls': {'enabled': true, 'fingerprint': 'chrome'}}),
  };
}
