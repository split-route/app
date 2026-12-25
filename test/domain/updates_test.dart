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
  Future<FetchResult> get(
    Uri url, {
    int limit = 8 << 20,
    String? userAgent,
    Map<String, String> headers = const {},
    void Function(double?)? progress,
    bool allowHttp = false,
  }) async =>
      FetchResult(status, Uint8List.fromList(utf8.encode(body)), const {});
}

void main() {
  test(
    'versions compare as numbers, and a dev build is never told to update',
    () {
      expect(isNewer('v1.10.0', '1.9.9'), isTrue);
      expect(isNewer('1.2.4', '1.2.3'), isTrue);
      expect(isNewer('1.2.3', '1.2.3'), isFalse);
      expect(isNewer('1.2.2', '1.2.3'), isFalse);
      expect(isNewer('v2.0.0', 'dev'), isFalse);
      expect(isNewer('nightly', '1.0.0'), isFalse);
    },
  );

  test('a newer release is reported with its page, but only a page on this project', () async {
    final u = await checkForUpdate(
      _F(
        200,
        '{"tag_name":"v1.3.0","html_url":"https://github.com/split-route/app/releases/tag/v1.3.0"}',
      ),
      '1.2.0',
    );
    expect(
      [u?.version, u?.url],
      ['1.3.0', 'https://github.com/split-route/app/releases/tag/v1.3.0'],
    );
    final evil = await checkForUpdate(
      _F(200, '{"tag_name":"v1.3.0","html_url":"https://evil.example/x"}'),
      '1.2.0',
    );
    expect(evil?.url, releasesPage);
    expect(
      await checkForUpdate(_F(200, '{"tag_name":"v1.2.0"}'), '1.2.0'),
      isNull,
    );
  });

  test(
    'an answer that is not a release, or an error status, is a failure',
    () async {
      await expectLater(
        checkForUpdate(_F(200, '[]'), '1.0.0'),
        throwsA(isA<FetchError>()),
      );
      await expectLater(
        checkForUpdate(_F(403, '{}'), '1.0.0'),
        throwsA(isA<FetchError>()),
      );
    },
  );

  test('a Mac takes the archive for its kind when the release has it whole, else the one for both', () async {
    const base = 'https://github.com/split-route/app/releases/download/v1.3.0';
    Future<String?> taken(List<String> files) async {
      final assets = [for (final f in files) '{"name":"$f","browser_download_url":"$base/$f"}'].join(',');
      final u = await checkForUpdate(
        _F(200, '{"tag_name":"v1.3.0","assets":[$assets]}'),
        '1.2.0',
        names: (v) => [macZipName(v, appleSilicon: true), zipName(v)],
      );
      expect(u?.sha256?.pathSegments.last, u?.asset == null ? null : '${u!.asset!.pathSegments.last}.sha256');
      return u?.asset?.pathSegments.last;
    }

    const both = 'Splitroute_1.3.0_macos.zip', arm = 'Splitroute_1.3.0_macos_apple_silicon.zip', intel = 'Splitroute_1.3.0_macos_intel.zip';
    expect(await taken([both, '$both.sha256', intel, '$intel.sha256', arm, '$arm.sha256']), arm);
    expect(await taken([both, '$both.sha256', arm]), both, reason: 'no checksum for the first');
    expect(await taken([intel, '$intel.sha256']), isNull);
  });

  test('the archive and its checksum are taken from the release only when both are on this project\'s releases', () async {
    const base = 'https://github.com/split-route/app/releases/download/v1.3.0';
    String body(String zip, String sha) =>
        '{"tag_name":"v1.3.0","assets":[{"name":"Splitroute_1.3.0_macos.zip","browser_download_url":"$zip"},{"name":"Splitroute_1.3.0_macos.zip.sha256","browser_download_url":"$sha"}]}';
    final ok = await checkForUpdate(
      _F(
        200,
        body(
          '$base/Splitroute_1.3.0_macos.zip',
          '$base/Splitroute_1.3.0_macos.zip.sha256',
        ),
      ),
      '1.2.0',
    );
    expect(
      [ok?.asset?.path.endsWith('.zip'), ok?.sha256?.path.endsWith('.sha256')],
      [true, true],
    );
    // An address elsewhere, or with a port or credentials, is dropped; a release with only one of the two offers neither.
    for (final bad in [
      'https://evil.example/split-route/app/releases/download/x.zip',
      'http://github.com/split-route/app/releases/download/x.zip',
      'https://u:p@github.com/split-route/app/releases/download/x.zip',
      'https://github.com:444/split-route/app/releases/download/x.zip',
      'https://github.com/other/app/releases/download/x.zip',
    ]) {
      final u = await checkForUpdate(
        _F(200, body(bad, '$base/Splitroute_1.3.0_macos.zip.sha256')),
        '1.2.0',
      );
      expect([u?.asset, u?.sha256], [null, null], reason: bad);
    }
    expect(
      (await checkForUpdate(_F(200, '{"tag_name":"v1.3.0"}'), '1.2.0'))?.asset,
      isNull,
    );
  });

  test('a checksum file is read like shasum writes it, and nothing else is a checksum', () {
    final h = 'A' * 64;
    expect(parseChecksum('$h  Splitroute_1.3.0_macos.zip\n'), 'a' * 64);
    expect(parseChecksum('abc'), isNull);
    expect(parseChecksum('${'g' * 64}  x'), isNull);
    expect(parseChecksum(''), isNull);
  });
}
