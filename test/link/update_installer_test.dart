import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:splitroute/domain/updates.dart';
import 'package:splitroute/link/update_installer.dart';
import 'package:splitroute/net/http.dart';

class _Fetch implements Fetcher {
  _Fetch(this.text);
  final String text;
  @override
  Future<FetchResult> get(
    Uri url, {
    int limit = 8 << 20,
    String? userAgent,
    Map<String, String> headers = const {},
    void Function(double?)? progress,
    bool allowHttp = false,
  }) async => FetchResult(200, Uint8List.fromList(utf8.encode(text)), const {});
}

class _Down implements Downloader {
  _Down(this.zip);
  final File zip;
  @override
  Future<int> download(
    Uri url,
    File file, {
    required int limit,
    void Function(double?)? progress,
  }) async {
    await zip.copy(file.path);
    progress?.call(1);
    return zip.lengthSync();
  }
}

/// A zip holding `Splitroute.app` with the given identifier and version, made with ditto like a release is.
Future<File> _zipOfApp(
  Directory tmp, {
  String id = 'io.example.app',
  String version = '9.9.9',
}) async {
  final app = Directory(p.join(tmp.path, 'src', 'Splitroute.app', 'Contents'))
    ..createSync(recursive: true);
  File(p.join(app.path, 'Info.plist')).writeAsStringSync(
    '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>$id</string><key>CFBundleShortVersionString</key><string>$version</string></dict></plist>''',
  );
  final zip = File(p.join(tmp.path, 'in.zip'));
  final r = await Process.run('/usr/bin/ditto', [
    '-c',
    '-k',
    '--keepParent',
    p.join(tmp.path, 'src', 'Splitroute.app'),
    zip.path,
  ]);
  expect(r.exitCode, 0);
  return zip;
}

UpdateInfo _info(String version) => UpdateInfo(
  version,
  releasesPage,
  asset: Uri.parse(
    'https://github.com/split-route/app/releases/download/v$version/x.zip',
  ),
  sha256: Uri.parse(
    'https://github.com/split-route/app/releases/download/v$version/x.zip.sha256',
  ),
);

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('upd'));
  tearDown(() => tmp.deleteSync(recursive: true));

  UpdateInstaller make(
    File zip,
    String checksumFile, {
    List<List<String>>? swaps,
  }) => UpdateInstaller(
    fetcher: _Fetch(checksumFile),
    downloader: _Down(zip),
    root: Directory(p.join(tmp.path, 'Updates')),
    bundle: null,
    runSwap: (a) async => swaps?.add(a),
  );

  test('a download whose checksum does not match is refused and leaves nothing behind', () async {
    final zip = await _zipOfApp(tmp);
    final u = make(zip, '${'0' * 64}  x.zip');
    await expectLater(u.download(_info('9.9.9')), throwsA(isA<FetchError>()));
    expect(u.dir('9.9.9').existsSync(), isFalse);
  }, skip: !Platform.isMacOS);

  test(
    'a checksum file that cannot be read stops the update before any download',
    () async {
      final zip = await _zipOfApp(tmp);
      final u = make(zip, 'not a checksum');
      await expectLater(u.download(_info('9.9.9')), throwsA(isA<FetchError>()));
      expect(u.dir('9.9.9').existsSync(), isFalse);
    },
    skip: !Platform.isMacOS,
  );

  test(
    'a matching download is extracted and staged, and the zip is removed',
    () async {
      final zip = await _zipOfApp(tmp);
      final sum = sha256.convert(zip.readAsBytesSync()).toString();
      final u = make(zip, '$sum  Splitroute_9.9.9_macos.zip');
      final app = await u.download(_info('9.9.9'));
      expect(
        File(p.join(app.path, 'Contents', 'Info.plist')).existsSync(),
        isTrue,
      );
      expect(
        File(p.join(u.dir('9.9.9').path, 'Splitroute.zip')).existsSync(),
        isFalse,
      );
      expect(u.ready('1.0.0'), '9.9.9');
      expect(
        u.ready('9.9.9'),
        isNull,
        reason: 'a staged version that is not newer is deleted',
      );
    },
    skip: !Platform.isMacOS,
  );

  test('an archive of the wrong version is refused', () async {
    final zip = await _zipOfApp(tmp, version: '1.0.0');
    final sum = sha256.convert(zip.readAsBytesSync()).toString();
    final u = make(zip, sum);
    await expectLater(u.download(_info('9.9.9')), throwsA(isA<FetchError>()));
    expect(u.dir('9.9.9').existsSync(), isFalse);
  }, skip: !Platform.isMacOS);

  test('a release without the archive says to use the release page', () async {
    final zip = await _zipOfApp(tmp);
    final u = make(zip, '');
    await expectLater(
      u.download(UpdateInfo('9.9.9', releasesPage)),
      throwsA(isA<FetchError>()),
    );
  }, skip: !Platform.isMacOS);

  test('the swap script runs the way the macOS app\'s did: wait for the old process, keep the old app until the new one is in', () {
    expect(
      UpdateInstaller.swapScript,
      allOf(
        contains('kill -0 "\$pid"'),
        contains('mv "\$old" "\$dest"'),
        startsWith('#!/bin/sh'),
      ),
    );
  });

  test('android stages the checked APK, hands it to the system installer, and refuses a damaged one', () async {
    final apk = File(p.join(tmp.path, 'in.apk'))..writeAsBytesSync([1, 2, 3]);
    final sum = sha256.convert([1, 2, 3]).toString();
    final calls = <List<String>>[];
    UpdateInstaller android(String checksum) => UpdateInstaller(
      fetcher: _Fetch(checksum),
      downloader: _Down(apk),
      root: Directory(p.join(tmp.path, 'Updates')),
      bundle: null,
      android: true,
      installApk: (path, version) async {
        calls.add([path, version]);
        return 'started';
      },
    );

    final bad = android('${'0' * 64}  x.apk');
    await expectLater(bad.download(_info('9.9.9')), throwsA(isA<FetchError>()));
    expect(bad.dir('9.9.9').existsSync(), isFalse);

    final u = android('$sum  Splitroute_9.9.9_android.apk');
    expect(u.blockedReason(), isNull);
    final staged = await u.download(_info('9.9.9'));
    expect(staged.path, u.stagedApk('9.9.9').path);
    expect(u.ready('1.0.0'), '9.9.9');
    await u.install('9.9.9', '1.0.0');
    expect(calls, [
      [u.stagedApk('9.9.9').path, '9.9.9'],
    ]);
    await expectLater(
      u.install('9.9.9', '9.9.9'),
      throwsA(isA<FetchError>()),
      reason: 'not newer',
    );
  });
}
