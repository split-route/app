import 'dart:convert';

/// What a server's options hold that unlocks the server: never in the database, each value in the secure store under its own key
/// (see `Secrets`). The database keeps the options without them; [mergeCredentials] puts them back where the full options are needed.

/// sing-box option keys whose value is a credential, at any depth (`peers[0].pre_shared_key`, `tls.client_key`, `obfs.password`).
const credentialKeys = {
  'uuid',
  'password',
  'auth',
  'auth_str',
  'psk',
  'userkey',
  'private_key',
  'private_key_passphrase',
  'pre_shared_key',
  'client_key',
  'client_key_password',
  'mca_key',
  'mca_key_password',
  'token', // a Hysteria2 realm's (OpenConnect's is an object: its secret and PIN are below)
  'secret',
  'pin',
};

/// OpenVPN inline blocks that hold keys or a login.
const ovpnCredentialBlocks = ['key', 'tls-auth', 'tls-crypt', 'tls-crypt-v2', 'secret', 'pkcs12', 'auth-user-pass', 'http-proxy-user-pass'];

/// [options] without its credentials, and the credentials by where they were: a JSON path (`peers/0/pre_shared_key`, each segment
/// URI-encoded) or the tag of an OpenVPN block (`tls-crypt`). Options that are not valid JSON are returned as they are.
({String options, Map<String, String> parts}) splitCredentials(String protocol, String options) {
  if (protocol == 'openvpn') return _splitOvpn(options);
  final Object? o;
  try {
    o = jsonDecode(options);
  } on FormatException {
    return (options: options, parts: const {});
  }
  final parts = <String, String>{};
  void walk(Object? node, List<String> path) {
    if (node is Map) {
      for (final k in node.keys.toList()) {
        final v = node[k];
        final here = [...path, Uri.encodeComponent('$k')];
        // Hysteria (v1) has the obfuscation password as a plain string; Hysteria 2 has an object with a password in it.
        if ((credentialKeys.contains(k) || k == 'obfs') && _isCredential(v)) {
          parts[here.join('/')] = jsonEncode(v);
          node.remove(k);
        } else {
          walk(v, here);
        }
      }
    } else if (node is List) {
      for (var i = 0; i < node.length; i++) {
        walk(node[i], [...path, '$i']);
      }
    }
  }

  walk(o, const []);
  return parts.isEmpty ? (options: options, parts: const {}) : (options: jsonEncode(o), parts: parts);
}

bool _isCredential(Object? v) => (v is String && v.isNotEmpty) || (v is List && v.isNotEmpty && v.every((e) => e is String));

/// [options] with [parts] (from [splitCredentials]) put back. A part whose place no longer exists is left out.
String mergeCredentials(String protocol, String options, Map<String, String> parts) {
  if (parts.isEmpty) return options;
  if (protocol == 'openvpn') {
    final blocks = [for (final t in ovpnCredentialBlocks) ?parts[t]];
    return blocks.isEmpty ? options : '${options.trimRight()}\n${blocks.join('\n')}\n';
  }
  final Object? o;
  try {
    o = jsonDecode(options);
  } on FormatException {
    return options;
  }
  for (final e in parts.entries) {
    final path = e.key.split('/').map(Uri.decodeComponent).toList();
    Object? node = o;
    for (final seg in path.take(path.length - 1)) {
      final i = int.tryParse(seg) ?? -1;
      node = switch (node) {
        Map<String, Object?> m => m[seg],
        List<Object?> l when i >= 0 && i < l.length => l[i],
        _ => null,
      };
    }
    if (node is Map<String, Object?>) node[path.last] = jsonDecode(e.value);
  }
  return jsonEncode(o);
}

final _ovpnSignIn = RegExp(r'^[ \t]*<auth-user-pass>[ \t]*\r?\n([\s\S]*?)^[ \t]*</auth-user-pass>[ \t]*\r?$', multiLine: true);

/// The sign-in an OpenVPN [profile] brings in its `<auth-user-pass>` block (the username's line, then the password's), and the profile
/// that asks for one instead, so the password is kept in one place. Null without a block that has both.
({String username, String password, String profile})? takeOvpnSignIn(String profile) {
  final lines = const LineSplitter().convert(_ovpnSignIn.firstMatch(profile)?[1] ?? '');
  if (lines.length < 2 || lines[0].isEmpty || lines[1].isEmpty) return null;
  return (username: lines[0], password: lines[1], profile: profile.replaceAll(_ovpnSignIn, 'auth-user-pass'));
}

final _ovpnBlock = RegExp('<(${ovpnCredentialBlocks.map(RegExp.escape).join('|')})>[\\s\\S]*?</\\1>[ \\t]*\\r?\\n?');

({String options, Map<String, String> parts}) _splitOvpn(String profile) {
  final parts = <String, String>{};
  final stripped = profile.replaceAllMapped(_ovpnBlock, (m) {
    final key = m[1]!;
    final block = m[0]!.trimRight();
    parts[key] = parts.containsKey(key) ? '${parts[key]}\n$block' : block;
    return '';
  });
  return (options: stripped, parts: parts);
}
