import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Secrets as files, one per key, in a directory only the person's account can open (0700). Each file is the key's value sealed with
/// AES-256-GCM, the key's name as associated data (a file renamed to another key does not open), after a version byte.
///
/// The name of a file is its key in unpadded base64url, so any key is a file name.
class KeyFiles {
  KeyFiles(this.dir);
  final Directory dir;

  static final _aes = AesGcm.with256bits();
  // ponytail: a fixed key, the same in every copy of the app. It keeps the values out of plain sight (a backup, a search, a copied
  // folder), but anyone with the app can derive it: the directory's mode is what protects them. Upgrade: a random key kept in the
  // keychain (one entry, one question per update) or, with a Developer ID, the data protection keychain; it is version 2 of the files.
  static final _key = SecretKey(sha256.convert(utf8.encode('io.splitroute.app/secrets/v1')).bytes);
  static const _version = 1;

  File _file(String key) => File('${dir.path}/${base64Url.encode(utf8.encode(key)).replaceAll('=', '')}');

  /// Every key and value. A file that does not open costs that secret only: the person is asked for it again.
  Future<Map<String, String>> readAll() async {
    if (!dir.existsSync()) return {};
    final out = <String, String>{};
    for (final f in dir.listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      if (name.endsWith('.tmp')) continue;
      try {
        final key = utf8.decode(base64Url.decode(base64Url.normalize(name)));
        out[key] = await _open(key, await f.readAsBytes());
      } catch (e) {
        debugPrint('secret file $name: $e');
      }
    }
    return out;
  }

  /// Writes (or, for null, deletes) each key. A write goes to a temp file renamed over the old one: a crash leaves the old value or
  /// the new, never half of one.
  Future<void> save(Map<String, String?> changed) async {
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
      if (!Platform.isWindows) await Process.run('chmod', ['700', dir.path]); // before anything is written into it
    }
    for (final e in changed.entries) {
      final f = _file(e.key);
      if (e.value == null) {
        if (f.existsSync()) await f.delete();
        continue;
      }
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsBytes(await _seal(e.key, e.value!), flush: true);
      await tmp.rename(f.path);
    }
  }

  static Future<List<int>> _seal(String key, String value) async {
    final box = await _aes.encrypt(utf8.encode(value), secretKey: _key, nonce: _aes.newNonce(), aad: utf8.encode(key));
    return [_version, ...box.concatenation()];
  }

  static Future<String> _open(String key, List<int> bytes) async {
    if (bytes.isEmpty || bytes[0] != _version) throw const FormatException('unknown version');
    final box = SecretBox.fromConcatenation(bytes.sublist(1), nonceLength: _aes.nonceLength, macLength: _aes.macAlgorithm.macLength);
    return utf8.decode(await _aes.decrypt(box, secretKey: _key, aad: utf8.encode(key)));
  }
}
