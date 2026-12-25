import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/features/settings/proxy_section.dart';
import 'package:splitroute/store/secrets.dart';

void main() {
  test('port: 1024 to 65535, plain digits only', () {
    expect((httpPortBeside(7890, 7891), httpPortBeside(7891, 7891), httpPortBeside(65535, 65535)), (7891, 7892, 65534));
    for (final ok in ['1024', '7890', '65535']) {
      expect(validProxyPort(ok), isTrue, reason: ok);
    }
    for (final bad in ['', '80', '1023', '65536', '07890', '+7890', '78 90', 'abc', '7890.5']) {
      expect(validProxyPort(bad), isFalse, reason: bad);
    }
  });

  test('user: no spaces, colons, at signs, slashes or control characters, at most 64', () {
    expect(validProxyUser('splitroute'), isTrue);
    expect(validProxyUser('a' * 64), isTrue);
    for (final bad in ['', 'a' * 65, 'a b', 'a:b', 'a@b', 'a/b', 'a\n']) {
      expect(validProxyUser(bad), isFalse, reason: bad);
    }
  });

  test('a password of one\'s own: at least 8, and what an address can hold', () {
    expect(validProxyPassword('p4ss-w0rd!'), isTrue);
    for (final bad in ['', 'short77', 'a' * 65, 'with space', 'pass:word', 'pass@word', 'pass/word', 'pässword1']) {
      expect(validProxyPassword(bad), isFalse, reason: bad);
    }
  });

  test('passwords are 20 letters and digits and not repeated', () {
    final seen = {for (var i = 0; i < 200; i++) newProxyPassword()};
    expect(seen.length, 200);
    for (final p in seen) {
      expect(p, matches(RegExp(r'^[A-Za-z0-9]{20}$')));
    }
  });

  test('the proxy password is kept in the secrets file, which is private', () async {
    final dir = await Directory.systemTemp.createTemp('proxy_secret');
    addTearDown(() => dir.delete(recursive: true));
    final f = File('${dir.path}/secrets.json');
    final s = Secrets(f);
    expect(s.proxyPassword, '');
    await s.setProxyPassword('hunter2xyz');
    expect(Secrets(f).proxyPassword, 'hunter2xyz');
    if (!Platform.isWindows) {
      expect(f.statSync().mode & 0x1ff, 0x180, reason: '0600');
    }
  });
}
