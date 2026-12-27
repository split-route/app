import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/release_notes.dart';
import 'package:splitroute/net/http.dart';

class _F implements Fetcher {
  _F(this.status, this.body);
  final int status;
  final String body;
  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) async =>
      FetchResult(status, Uint8List.fromList(utf8.encode(body)), const {});
}

String _body(String en, [String fa = 'تغییر']) => '## Install\n\n- not this\n\n## English\n\n- $en\n\n## فارسی\n\n- $fa\n\n\n**Full Changelog**: https://github.com/x';

void main() {
  test('the notes of every stable version that was skipped, the newest first', () async {
    Map<String, Object?> release(String tag, String? body, {bool pre = false, bool draft = false}) => {'tag_name': tag, 'body': body, 'prerelease': pre, 'draft': draft};
    final notes = await fetchReleaseNotes(
      _F(200, jsonEncode([
        release('v0.25.0', _body('too new')),
        release('v0.24.0', _body('draft'), draft: true),
        release('v0.23.0', _body('c')),
        release('v0.23.0-rc1', _body('pre'), pre: true),
        release('v0.22.1', '## Install\r\n\r\n## English\r\n\r\n- b\r\n'),
        release('v0.22.0', null),
        release('v0.21.0', _body('installed')),
        'junk',
      ])),
      current: '0.21.0',
      found: '0.23.0',
    );
    expect([for (final n in notes) (n.version, n.en, n.fa)].toString(), [('0.23.0', ['c'], ['تغییر']), ('0.22.1', ['b'], <String>[])].toString());
  });

  test('an answer that is no list of releases is a failure, not a crash', () async {
    for (final f in [_F(403, '{}'), _F(200, '<html>')]) {
      await expectLater(fetchReleaseNotes(f, current: '1.0.0', found: '1.1.0'), throwsA(isA<FetchError>()));
    }
    expect(await fetchReleaseNotes(_F(200, '{}'), current: '1.0.0', found: '1.1.0'), isEmpty);
  });

  test('every file of changes/ can be shown in both languages', () {
    final files = Directory('changes').listSync().whereType<File>().where((f) => f.path.endsWith('.md'));
    expect(files, isNotEmpty);
    for (final f in files) {
      final version = f.uri.pathSegments.last.replaceFirst('.md', '');
      expect(version, matches(RegExp(r'^\d+\.\d+\.\d+$')));
      final n = ReleaseNotes.parse(version, f.readAsStringSync());
      expect(n?.en, isNotEmpty, reason: f.path);
      expect(n?.fa.length, n?.en.length, reason: f.path);
    }
  });
}
