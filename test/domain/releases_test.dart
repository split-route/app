import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/releases.dart';
import 'package:splitroute/net/http.dart';

class FakeFetcher implements Fetcher {
  final Map<String, FetchResult> answers = {};
  final calls = <String>[];
  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) async {
    calls.add(url.toString());
    final a = answers[url.toString()];
    if (a == null) throw const FetchError('Could not reach example.');
    return a;
  }
}

FetchResult ok(String body) => FetchResult(200, Uint8List.fromList(utf8.encode(body)), const {});

void main() {
  const text = 'example.com\nexample.org\n';
  final sum = sha256Hex(utf8.encode(text));

  test('sums parse, with the binary-mode star', () {
    expect(parseSums('$sum  ads.list\n${'a' * 64} *ir.list\nnot a line\n'), {'ads.list': sum, 'ir.list': 'a' * 64});
  });

  test('a list is accepted only when its checksum matches', () async {
    final f = FakeFetcher()
      ..answers['$defaultReleaseBase/SHA256SUMS'] = ok('$sum  ads.list\n')
      ..answers['$defaultReleaseBase/ads.list'] = ok(text);
    expect((await downloadRelease(f, 'ads')).text, text);
    f.answers['$defaultReleaseBase/ads.list'] = ok('tampered\n');
    expect((await downloadRelease(f, 'ads')).error, 'checksum mismatch');
    expect((await downloadRelease(f, 'gone')).error, 'not in this release');
  });

  test('an unreachable release is a failure with the reason, never an exception', () async {
    final r = await downloadRelease(FakeFetcher(), 'ads');
    expect(r.text, isNull);
    expect(r.error, contains('Could not reach'));
  });

  test('names come from the sums', () async {
    final f = FakeFetcher()..answers['$defaultReleaseBase/SHA256SUMS'] = ok('$sum  b.list\n$sum  a.list\n$sum  README.md\n');
    expect(await releaseNames(f), ['a', 'b']);
    expect(describeRelease('zzz').title, 'zzz');
  });
}
