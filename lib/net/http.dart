import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../core/app_version.dart';

/// What a download of the app's own (lists, subscriptions, the update check) needs, so tests give a fake.
abstract interface class Fetcher {
  Future<FetchResult> get(
    Uri url, {
    int limit = 8 << 20,
    String? userAgent,
    Map<String, String> headers = const {},
    void Function(double?)? progress,

    /// Plain http too, for what the person typed (a subscription, a rule list). Never for the app's own traffic (the update check).
    bool allowHttp = false,
  });
}

/// A download of the app's own that is too big to hold in memory (an update): streamed to a file.
abstract interface class Downloader {
  /// Writes the body to [file] (replacing it) and returns its size. A body over [limit] bytes stops the download and deletes the file.
  Future<int> download(Uri url, File file, {required int limit, void Function(double?)? progress});
}

class FetchResult {
  const FetchResult(this.status, this.body, this.headers);
  final int status;
  final Uint8List body;

  /// Lower-cased names.
  final Map<String, String> headers;
  String get text => utf8.decode(body, allowMalformed: true);
}

class FetchError implements Exception {
  const FetchError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// https only unless [Fetcher.get] is told otherwise (and then never from https down to http, also across redirects), a size limit that stops the download, no cookies, and errors that name the host and never
/// the path or query: a subscription's address carries the user's token.
class HttpFetcher implements Fetcher, Downloader {
  HttpFetcher({this.timeout = const Duration(seconds: 60)});
  final Duration timeout;

  /// The final response: redirects are followed by hand so each hop is https. The caller reads or drains it.
  Future<HttpClientResponse> _open(HttpClient client, Uri url, String? userAgent, Map<String, String> headers, bool allowHttp) async {
    var current = url;
    for (var hop = 0; hop < 5; hop++) {
      final req = await client.getUrl(current).timeout(timeout);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.userAgentHeader, userAgent ?? defaultUserAgent);
      headers.forEach(req.headers.set);
      final res = await req.close().timeout(timeout);
      if (!res.isRedirect) return res;
      final loc = res.headers.value(HttpHeaders.locationHeader);
      await res.drain<void>();
      final next = loc == null ? null : current.resolve(loc);
      // http is only ever allowed when the first address was http: a redirect from https down to http would hand the token over.
      if (next == null || !(next.scheme == 'https' || (allowHttp && url.scheme == 'http' && next.scheme == 'http'))) throw const FetchError('The server redirected somewhere that is not https.');
      current = next;
    }
    throw FetchError('${url.host} redirected too many times.');
  }

  Future<T> _guarded<T>(Uri url, Future<T> Function(HttpClient client) run, {bool allowHttp = false}) async {
    if (url.scheme != 'https' && !(allowHttp && url.scheme == 'http')) throw const FetchError('Only https addresses are allowed.');
    final host = url.host;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..idleTimeout = const Duration(seconds: 5);
    try {
      return await run(client);
    } on FetchError {
      rethrow;
    } on TimeoutException {
      throw FetchError('$host did not answer in time.');
    } on SocketException catch (e) {
      throw FetchError('Could not reach $host: ${e.osError?.message ?? 'network error'}.');
    } on HandshakeException {
      throw FetchError('The certificate of $host was refused.');
    } on HttpException catch (e) {
      throw FetchError('$host: ${e.message.split('\n').first}');
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) =>
      _guarded(allowHttp: allowHttp, url, (client) async {
        final res = await _open(client, url, userAgent, headers, allowHttp);
        final out = BytesBuilder(copy: false);
        final total = res.contentLength;
        await for (final chunk in res.timeout(timeout)) {
          out.add(chunk);
          if (out.length > limit) throw FetchError('The answer from ${url.host} is larger than ${limit >> 20} MB.');
          if (progress != null) progress(total > 0 ? out.length / total : null);
        }
        final h = <String, String>{};
        res.headers.forEach((k, v) => h[k.toLowerCase()] = v.join(', '));
        return FetchResult(res.statusCode, out.takeBytes(), h);
      });

  @override
  Future<int> download(Uri url, File file, {required int limit, void Function(double?)? progress}) => _guarded(url, (client) async {
    final res = await _open(client, url, null, const {}, false);
    if (res.statusCode != 200) {
      await res.drain<void>();
      throw FetchError('${url.host} answered HTTP ${res.statusCode}.');
    }
    if (res.contentLength > limit) {
      await res.drain<void>();
      throw FetchError('The file from ${url.host} is larger than ${limit >> 20} MB.');
    }
    final total = res.contentLength;
    final sink = file.openWrite();
    var n = 0;
    try {
      await for (final chunk in res.timeout(timeout)) {
        n += chunk.length;
        if (n > limit) throw FetchError('The file from ${url.host} is larger than ${limit >> 20} MB.');
        sink.add(chunk);
        if (progress != null) progress(total > 0 ? n / total : null);
      }
      await sink.close();
    } catch (_) {
      await sink.close().catchError((_) {});
      if (file.existsSync()) await file.delete();
      rethrow;
    }
    return n;
  });
}
