import 'package:flutter_test/flutter_test.dart' hide isBrowser;
import 'package:splitroute/domain/threats.dart';
import 'package:splitroute/state/threats.dart' show signerIn;
import 'package:splitroute/store/database.dart';

void main() {
  final now = DateTime(2026, 5, 1, 12);
  ThreatRow row(String id, {String app = '/usr/local/bin/x', String site = 'bad.example', int attempts = 1, Duration ago = Duration.zero, Duration? toldAgo, String network = 'tcp', String protocol = '', String address = '', int port = 443}) {
    final last = now.subtract(ago).millisecondsSinceEpoch;
    return ThreatRow(id: id, app: app, site: site, port: port, network: network, protocol: protocol, address: address, attempts: attempts, first: last - 1000, last: last, told: toldAgo == null ? 0 : now.subtract(toldAgo).millisecondsSinceEpoch);
  }

  test("one program's requests to one site are one threat", () {
    final got = threatsOf([row('1', attempts: 2, ago: const Duration(hours: 2)), row('2', attempts: 3), row('3', site: 'other.example', ago: const Duration(hours: 1))]);
    expect([for (final t in got) (t.site, t.attempts)], [('bad.example', 5), ('other.example', 1)]);
    expect(got.first.first, now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch - 1000);
    expect(got.first.last, now.millisecondsSinceEpoch);
  });

  test('a threat has every way it was asked for once, and a ping is one only when nothing else was', () {
    final t = threatsOf([
      row('1', protocol: 'tls', address: '203.0.113.1'), row('2', network: 'udp', protocol: 'quic', address: '203.0.113.1'), row('3', port: 80, protocol: 'tls', address: '203.0.113.2'), //
    ]).single;
    expect(t.kinds, {('tcp', 'tls'), ('udp', 'quic')});
    expect([t.addresses, t.ports], [{'203.0.113.1', '203.0.113.2'}, {443, 80}]);
    final ping = row('4', app: '', site: '203.0.113.9', address: '203.0.113.9', network: 'icmp', port: 0);
    expect(threatsOf([ping]).single.ping, isTrue);
    expect(threatsOf([ping]).single.addresses, isEmpty, reason: 'the site is the address');
    expect(threatsOf([ping, row('5', app: '', site: '203.0.113.9')]).single.ping, isFalse);
  });

  test('a program is told of once an hour, and with the same site once a day', () {
    List<String> tell(List<ThreatRow> rows) => [for (final r in threatsToTell(rows, now)) r.id];
    expect(tell([row('1'), row('2', site: 'b.example'), row('3', app: '/bin/y')]), ['1', '2', '3']);
    expect(tell([row('1', site: 'a.example', toldAgo: const Duration(minutes: 30)), row('2'), row('3', app: '/bin/y')]), ['3']);
    expect(tell([row('1', site: 'a.example', toldAgo: const Duration(hours: 2)), row('2')]), ['2']);
    expect(tell([row('1', toldAgo: const Duration(hours: 23)), row('2')]), isEmpty);
    expect(tell([row('1', toldAgo: const Duration(hours: 25)), row('2')]), ['1', '2']);
    expect(tell([row('1', ago: const Duration(hours: 26), toldAgo: const Duration(hours: 25))]), isEmpty, reason: 'nothing new since');
  });

  test('a browser is one that is installed, not any program with its name', () {
    for (final app in const [
      '/Applications/Google Chrome.app/Contents/Frameworks/x/Google Chrome Helper',
      '/Applications/Safari.app/Contents/MacOS/Safari',
      '/System/Cryptexes/App/System/Applications/Safari.app/Contents/MacOS/Safari',
      '/System/Library/Frameworks/WebKit.framework/Versions/A/XPCServices/com.apple.WebKit.Networking.xpc/Contents/MacOS/com.apple.WebKit.Networking',
      'org.mozilla.firefox',
    ]) {
      expect(isBrowser(app), isTrue, reason: app);
    }
    for (final app in const ['', '/usr/bin/curl', '/Users/x/Downloads/Safari.app/Contents/MacOS/Safari', '/tmp/System/WebKit.framework/x', '/Applications/Google Chrome Update.app/Contents/MacOS/x', 'com.android.chrome.fake']) {
      expect(isBrowser(app), isFalse, reason: app);
    }
  });

  test('the signer is read from what codesign says', () {
    expect(signerIn('Executable=/x\nAuthority=Developer ID Application: Google LLC (EQHXZ8M8AV)\nAuthority=Developer ID Certification Authority\n'), 'Google LLC (EQHXZ8M8AV)');
    expect(signerIn('Authority=macOS Software Signing\nAuthority=Apple Root CA'), 'Apple');
    expect(signerIn('Authority=Apple Mac OS Application Signing'), 'App Store');
    expect(signerIn('Signature=adhoc'), isNull);
  });
}
