import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/deep_link.dart';

void main() {
  group('our own link', () {
    test('servers/import takes data and name', () {
      final l = parseDeepLink('splitroute://servers/import?data=${Uri.encodeQueryComponent('vless://u@h:443?x=1#a')}&name=Work');
      expect(l, (data: 'vless://u@h:443?x=1#a', name: 'Work'));
    });
    test('a subscription address in data', () {
      expect(parseDeepLink('splitroute://servers/import?data=https%3A%2F%2Fexample.com%2Fsub%3Ftoken%3Dabc')?.data, 'https://example.com/sub?token=abc');
    });
    test('other paths, hosts and empty data are refused', () {
      expect(parseDeepLink('splitroute://servers/import'), isNull);
      expect(parseDeepLink('splitroute://servers/import?data='), isNull);
      expect(parseDeepLink('splitroute://servers/add?data=x'), isNull);
      expect(parseDeepLink('splitroute://routing/rules/import?data=x'), isNull, reason: 'not built yet: refused until it is');
      expect(parseDeepLink('splitroute://evil/import?data=x'), isNull);
    });
  });

  group('Hiddify', () {
    test('install-config with the name in the fragment', () {
      expect(parseDeepLink('hiddify://install-config?url=https%3A%2F%2Fp.example%2Fsub#My%20VPN'), (data: 'https://p.example/sub', name: 'My VPN'));
    });
    test('a name parameter wins over the fragment', () {
      expect(parseDeepLink('hiddify://install-config?url=https%3A%2F%2Fp.example%2Fsub&name=A#B')?.name, 'A');
    });
    test('import/<address>#name keeps the address query', () {
      expect(parseDeepLink('hiddify://import/https://p.example/sub?token=abc#Home'), (data: 'https://p.example/sub?token=abc', name: 'Home'));
    });
    test('an address that is not http or https is refused', () {
      expect(parseDeepLink('hiddify://import/file:///etc/passwd'), isNull);
      expect(parseDeepLink('hiddify://install-config?url=javascript%3Aalert(1)'), isNull);
      expect(parseDeepLink('hiddify://install-config?url=vless%3A%2F%2Fu%40h%3A1'), isNull);
    });
  });

  group('the other families', () {
    for (final s in ['v2ray', 'v2rayn', 'v2rayng', 'clash', 'clashmeta', 'sing-box']) {
      test('$s://install-config?url=', () {
        expect(parseDeepLink('$s://install-config?url=https%3A%2F%2Fp.example%2Fs&name=N'), (data: 'https://p.example/s', name: 'N'));
      });
    }
    test('sing-box import-remote-profile with the name in the fragment', () {
      expect(parseDeepLink('sing-box://import-remote-profile?url=https%3A%2F%2Fp.example%2Fs#Pro'), (data: 'https://p.example/s', name: 'Pro'));
    });
    test('no url, no import', () {
      expect(parseDeepLink('clash://install-config'), isNull);
      expect(parseDeepLink('v2ray://something'), isNull);
    });
    test('an unknown scheme is not ours', () {
      expect(parseDeepLink('https://example.com'), isNull);
      expect(parseDeepLink('vless://u@h:1'), isNull);
      expect(parseDeepLink('not a link'), isNull);
      expect(parseDeepLink(''), isNull);
    });
  });

  test('a name loses control and direction characters and is cut to 64 bytes', () {
    expect(cleanLinkName('  a\u202Eb\u0000c\n '), 'abc');
    expect(cleanLinkName('x' * 100).length, 64);
    expect(cleanLinkName('é' * 100).codeUnits.length * 1, 32, reason: 'two bytes each: 32 characters');
  });

  test('an oversize link is refused', () {
    expect(parseDeepLink('splitroute://servers/import?data=${'a' * maxLinkBytes}'), isNull);
  });

  group('the host shown to confirm', () {
    test('ASCII stays, case folds', () => expect(asciiHostOf('https://Example.COM/x'), 'example.com'));
    test('a look-alike letter shows as punycode', () {
      expect(asciiHostOf('https://exаmple.com/'), 'xn--exmple-4nf.com'); // Cyrillic a
    });
    test('RFC 3492 samples', () {
      expect(asciiHostOf('https://bücher.example/'), 'xn--bcher-kva.example');
      expect(asciiHostOf('https://münchen.de/'), 'xn--mnchen-3ya.de');
      expect(asciiHostOf('https://例え.jp/'), 'xn--r8jz45g.jp');
    });
    test('no host', () => expect(asciiHostOf('not a url'), isNull));
  });

  group('subscription link', () {
    test('one http or https address', () {
      expect(isSubscriptionLink('  https://a.example.com/PCD3/05724af3/#AliR \n'), isTrue);
      expect(isSubscriptionLink('HTTP://a.example/s'), isTrue);
    });
    test('share links, two addresses, no host', () {
      expect(isSubscriptionLink('vless://id@a.example:443#x'), isFalse);
      expect(isSubscriptionLink('https://a.example/1\nhttps://b.example/2'), isFalse);
      expect(isSubscriptionLink('https:///path'), isFalse);
    });
  });

  test('the commands of our own links', () {
    AppCommand cmd(AppAction a, {String name = '', int minutes = defaultPauseMinutes}) => (action: a, name: name, minutes: minutes);
    for (final (link, want) in [
      ('splitroute://open', cmd(AppAction.open)),
      ('splitroute://connect', cmd(AppAction.connect)),
      ('SplitRoute://Disconnect/', cmd(AppAction.disconnect)),
      ('splitroute://toggle', cmd(AppAction.toggle)),
      ('splitroute://pause', cmd(AppAction.pause)),
      ('splitroute://pause?minutes=60', cmd(AppAction.pause, minutes: 60)),
      ('splitroute://servers/use?name=My%20Server', cmd(AppAction.server, name: 'My Server')),
      ('splitroute://routing/profile?name=Work', cmd(AppAction.profile, name: 'Work')),
      ('splitroute://profile?name=Work', null),
      ('splitroute://routing/profile', null),
      ('splitroute://routing', null),
      ('splitroute://update-subs', cmd(AppAction.updateSubs)),
      ('splitroute://test', cmd(AppAction.test)),
      ('splitroute://pause?minutes=0', null),
      ('splitroute://pause?minutes=100000', null),
      ('splitroute://pause?minutes=x', null),
      ('splitroute://servers/use', null),
      ('splitroute://server?name=x', null),
      ('splitroute://connect/now', null),
      ('splitroute://quit', null),
      ('splitroute://servers/import?data=x', null),
      ('hiddify://connect', null),
    ]) {
      expect(parseCommandLink(link), want, reason: link);
    }
  });
}
