import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/snapshot_builder.dart';
import 'package:splitroute/store/secrets.dart';

class _Refusing extends Fake implements FlutterSecureStorage {
  @override
  Future<Map<String, String>> readAll({AppleOptions? iOptions, AndroidOptions? aOptions, LinuxOptions? lOptions, WebOptions? webOptions, AppleOptions? mOptions, WindowsOptions? wOptions}) =>
      throw PlatformException(code: 'locked');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late Directory dir_; // the same, for tests that name their own `dir`
  late File legacy;
  setUp(() async {
    dir = dir_ = await Directory.systemTemp.createTemp('secrets_secure');
    legacy = File('${dir.path}/secrets.json');
  });
  tearDown(() => dir.delete(recursive: true));

  test('the old file moves into the secure store once, then is deleted; saves go to the store', () async {
    await Secrets(legacy).saveServer('ovpn', const Secret(username: 'u', password: 'p1'));
    FlutterSecureStorage.setMockInitialValues({});
    final s = await Secrets.secure(legacy, files: false);
    expect(legacy.existsSync(), isFalse);
    expect(s.serverSecret('ovpn')?.password, 'p1');
    await s.saveServer('ovpn', const Secret(username: 'u', password: 'p2'));
    expect(legacy.existsSync(), isFalse, reason: 'nothing written to disk');
    expect((await Secrets.secure(legacy, files: false)).serverSecret('ovpn')?.password, 'p2');
    expect(await const FlutterSecureStorage().readAll(), {'server.ovpn.username': 'u', 'server.ovpn.password': 'p2', 'server.ovpn.key_password': ''},
        reason: 'one entry per value, no JSON');
  });

  test('files (macOS): an encrypted file per key; the old file moves in once', () async {
    await Secrets(legacy).setProxyPassword('x');
    FlutterSecureStorage.setMockInitialValues({});
    final s = await Secrets.secure(legacy, files: true);
    await s.saveServer('a', const Secret(username: 'u', password: 'p'));
    expect([s.proxyPassword, s.serverSecret('a')?.password], ['x', 'p']);
    expect(legacy.existsSync(), isFalse);
    expect(await const FlutterSecureStorage().readAll(), isEmpty, reason: 'the keychain is not used');

    await s.removeServer('a');
    await s.saveSubscriptionUrl('sub', 'https://example.com/token123');
    final dir = Directory('${dir_.path}/secrets');
    expect(dir.listSync().length, 2, reason: 'one file per key: the proxy password, the subscription');
    for (final f in dir.listSync().whereType<File>()) {
      expect(utf8.decode(f.readAsBytesSync(), allowMalformed: true), isNot(contains('token123')), reason: 'encrypted');
    }
    final again = await Secrets.secure(legacy, files: true);
    expect([again.proxyPassword, again.subscriptionUrl('sub'), again.serverSecret('a')], ['x', 'https://example.com/token123', null]);

    // A file copied over another key's does not open: that secret is lost, nothing else.
    final files = dir.listSync().whereType<File>().toList();
    files.first.copySync(files.last.path);
    final broken = await Secrets.secure(legacy, files: true);
    expect([broken.proxyPassword, broken.subscriptionUrl('sub')].where((v) => v != null && v.isNotEmpty).length, 1);
  });

  test('a store that refuses (on this desktop) leaves the old file in place and writes no plain text', () async {
    await Secrets(legacy).setProxyPassword('x');
    final before = legacy.readAsStringSync();
    final s = await Secrets.secure(legacy, storage: _Refusing(), files: false);
    await s.setProxyPassword('y');
    expect(legacy.readAsStringSync(), before);
  }, skip: Platform.isLinux ? 'Linux falls back to the file' : null);
}
