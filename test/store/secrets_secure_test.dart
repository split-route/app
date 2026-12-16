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
  late File legacy;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('secrets_secure');
    legacy = File('${dir.path}/secrets.json');
  });
  tearDown(() => dir.delete(recursive: true));

  test('the old file moves into the secure store once, then is deleted; saves go to the store', () async {
    await Secrets(legacy).saveServer('ovpn', const Secret(username: 'u', password: 'p1'));
    FlutterSecureStorage.setMockInitialValues({});
    final s = await Secrets.secure(legacy);
    expect(legacy.existsSync(), isFalse);
    expect(s.serverSecret('ovpn')?.password, 'p1');
    await s.saveServer('ovpn', const Secret(username: 'u', password: 'p2'));
    expect(legacy.existsSync(), isFalse, reason: 'nothing written to disk');
    expect((await Secrets.secure(legacy)).serverSecret('ovpn')?.password, 'p2');
    expect(await const FlutterSecureStorage().readAll(), {'server.ovpn.username': 'u', 'server.ovpn.password': 'p2', 'server.ovpn.key_password': ''},
        reason: 'one entry per value, no JSON');
  });

  test('a store that refuses (on this desktop) leaves the old file in place and writes no plain text', () async {
    await Secrets(legacy).setProxyPassword('x');
    final before = legacy.readAsStringSync();
    final s = await Secrets.secure(legacy, storage: _Refusing());
    await s.setProxyPassword('y');
    expect(legacy.readAsStringSync(), before);
  }, skip: Platform.isLinux ? 'Linux falls back to the file' : null);
}
