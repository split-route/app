import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/net/http.dart';

void main() {
  test('plain http is refused unless the caller allows it', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen(
      (r) => r.response
        ..write('ok')
        ..close(),
    );
    final url = Uri.parse('http://127.0.0.1:${server.port}/sub');
    final f = HttpFetcher();
    await expectLater(f.get(url), throwsA(isA<FetchError>()));
    expect((await f.get(url, allowHttp: true)).text, 'ok');
  });

  test('a redirect from http to another http address is followed, and one to a non-http scheme is not', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((r) {
      if (r.uri.path == '/a') {
        r.response
          ..statusCode = 302
          ..headers.set('location', '/b')
          ..close();
      } else if (r.uri.path == '/bad') {
        r.response
          ..statusCode = 302
          ..headers.set('location', 'ftp://example.com/x')
          ..close();
      } else {
        r.response
          ..write('done')
          ..close();
      }
    });
    final base = 'http://127.0.0.1:${server.port}';
    final f = HttpFetcher();
    expect((await f.get(Uri.parse('$base/a'), allowHttp: true)).text, 'done');
    await expectLater(f.get(Uri.parse('$base/bad'), allowHttp: true), throwsA(isA<FetchError>()));
  });
}
