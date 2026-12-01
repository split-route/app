import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/updates.dart';
import 'package:splitroute/net/http.dart';

class _F implements Fetcher {
  _F(this.status, this.body);
  final int status;
  final String body;
  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress}) async =>
      FetchResult(status, Uint8List.fromList(utf8.encode(body)), const {});
}

void main() {
  test('versions compare as numbers, and a dev build is never told to update', () {
    expect(isNewer('v1.10.0', '1.9.9'), isTrue);
    expect(isNewer('1.2.4', '1.2.3'), isTrue);
    expect(isNewer('1.2.3', '1.2.3'), isFalse);
    expect(isNewer('1.2.2', '1.2.3'), isFalse);
    expect(isNewer('v2.0.0', 'dev'), isFalse);
    expect(isNewer('nightly', '1.0.0'), isFalse);
  });

  test('a newer release is reported with its page, but only a page on this project', () async {
    final u = await checkForUpdate(_F(200, '{"tag_name":"v1.3.0","html_url":"https://github.com/split-route/app/releases/tag/v1.3.0"}'), '1.2.0');
    expect([u?.version, u?.url], ['1.3.0', 'https://github.com/split-route/app/releases/tag/v1.3.0']);
    final evil = await checkForUpdate(_F(200, '{"tag_name":"v1.3.0","html_url":"https://evil.example/x"}'), '1.2.0');
    expect(evil?.url, releasesPage);
    expect(await checkForUpdate(_F(200, '{"tag_name":"v1.2.0"}'), '1.2.0'), isNull);
  });

  test('an answer that is not a release, or an error status, is a failure', () async {
    await expectLater(checkForUpdate(_F(200, '[]'), '1.0.0'), throwsA(isA<FetchError>()));
    await expectLater(checkForUpdate(_F(403, '{}'), '1.0.0'), throwsA(isA<FetchError>()));
  });
}
