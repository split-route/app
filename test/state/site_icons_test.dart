import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/net/http.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/state/site_icons.dart';
import 'package:splitroute/state/statistics.dart';

import '../support/harness.dart';

class _Web implements Fetcher {
  _Web(this.pages);
  final Map<String, Uint8List> pages;
  final asked = <String>[];
  final agents = <String?>{};
  int now = 0, most = 0;

  @override
  Future<FetchResult> get(Uri url, {int limit = 0, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) async {
    asked.add('$url');
    agents.add(userAgent);
    if (++now > most) most = now;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    now--;
    final site = url.queryParameters['domain']!;
    if (site == 'down.com') throw const FetchError('down');
    if (site == 'busy.com') return FetchResult(429, Uint8List(0), const {});
    final body = pages[site];
    return FetchResult(body == null ? 404 : 200, body ?? Uint8List(0), const {});
  }
}

Future<Uint8List> _png(int w, int h) async {
  final r = ui.PictureRecorder();
  ui.Canvas(r).drawPaint(ui.Paint()..color = const ui.Color(0xFF3366FF));
  final image = await r.endRecording().toImage(w, h);
  return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() => dir = Directory('${Directory.systemTemp.createTempSync('sr').path}/icons'));
  tearDown(() => dir.parent.deleteSync(recursive: true));
  bool yes() => true;

  test('only names on the internet are asked', () {
    for (final s in ['a.com', 'example.co.uk', 'xn--mgba.xn--mgba3a4f16a', '1.fm']) {
      expect(isPublicSite(s), isTrue, reason: s);
    }
    for (final s in ['', '*', 'router', 'nas.local', 'x.lan', 'x.internal', '10.0.0.1', '::1', 'a.com/x', 'a.com:81', 'a@b.com']) {
      expect(isPublicSite(s), isFalse, reason: s);
    }
  });

  test('an icon is asked for once, by no name of the app', () async {
    final web = _Web({'a.com': await _png(32, 32)});
    final icons = SiteIcons(dir, web);
    expect(await icons.saved('a.com'), isNull);
    expect(await icons.fetch('a.com', wanted: yes), isNotEmpty);
    expect(web.asked, ['https://www.google.com/s2/favicons?domain=a.com&sz=64']);
    expect(web.agents.single!.toLowerCase(), isNot(anyOf(contains('splitroute'), contains('sing-box'))));
    expect(await SiteIcons(dir, web).saved('a.com'), isNotEmpty);
    expect(dir.listSync().single.path, isNot(contains('a.com')));
  });

  test('a site without one is remembered, one without an answer is not', () async {
    final web = _Web({'page.com': Uint8List.fromList('<html>not a picture</html>'.codeUnits)});
    final icons = SiteIcons(dir, web);
    expect(await icons.fetch('a.com', wanted: yes), isNull);
    expect(await icons.saved('a.com'), isEmpty);
    for (final s in ['down.com', 'busy.com', 'page.com']) {
      expect(await icons.fetch(s, wanted: yes), isNull, reason: s);
      expect(await icons.saved(s), isNull, reason: s);
    }
  });

  test('four at a time, and none that is no longer wanted', () async {
    final web = _Web({});
    final icons = SiteIcons(dir, web);
    await Future.wait([for (var i = 0; i < 12; i++) icons.fetch('s$i.com', wanted: yes)]);
    expect(web.most, 4);
    web.asked.clear();
    await icons.fetch('b.com', wanted: () => false);
    expect(web.asked, isEmpty);
    expect(await icons.saved('b.com'), isNull);
  });

  test('clearing deletes them, also one on its way', () async {
    final web = _Web({'a.com': await _png(32, 32), 'b.com': await _png(32, 32)});
    final icons = SiteIcons(dir, web);
    await icons.fetch('a.com', wanted: yes);
    final late = icons.fetch('b.com', wanted: yes);
    await icons.clear();
    expect(await late, isNull);
    expect(dir.existsSync(), isFalse);
  });

  test('old ones are deleted', () async {
    dir.createSync();
    File('${dir.path}/old')
      ..writeAsBytesSync([1])
      ..setLastModifiedSync(DateTime.now().subtract(const Duration(days: 31)));
    File('${dir.path}/none')
      ..writeAsBytesSync([])
      ..setLastModifiedSync(DateTime.now().subtract(const Duration(days: 8)));
    File('${dir.path}/new').writeAsBytesSync([1]);
    await SiteIcons(dir, _Web({})).saved('a.com');
    expect([for (final f in dir.listSync()) f.uri.pathSegments.last], ['new']);
  });

  for (final (name, prefs, asks) in const [
    ('off', <String, Object>{'selectedServer': 's1', 'vpnOn': false}, false),
    ('as a proxy only', <String, Object>{'selectedServer': 's1', 'vpnOn': true, 'proxyMode': true}, false),
    ('connected', <String, Object>{'selectedServer': 's1', 'vpnOn': true}, true),
  ]) {
    test('icons are asked for only through the VPN: $name', () async {
      final web = _Web({'a.com': await _png(32, 32)});
      final h = await harness(prefsValues: prefs, fetcher: web);
      final c = ProviderContainer(overrides: [...h.overrides]);
      addTearDown(c.dispose);
      c.listen(syncProvider, (_, _) {});
      c.listen(siteIconProvider('a.com'), (_, _) {});
      for (var i = 0; i < 60 && web.asked.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(web.asked, asks ? isNotEmpty : isEmpty);
      if (!asks) return;
      while (c.read(siteIconProvider('a.com')).value == null) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      await c.read(trafficLogProvider.notifier).reset();
      expect(await c.read(siteIconsProvider).saved('a.com'), isNull);
    });
  }
}
