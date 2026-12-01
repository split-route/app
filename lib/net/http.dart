import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// What a download of the app's own (lists, subscriptions, the update check) needs, so tests give a fake.
abstract interface class Fetcher {
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress});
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

const userAgent = 'SplitRoute';

/// https only (also across redirects), a size limit that stops the download, no cookies, and errors that name the host and never
/// the path or query: a subscription's address carries the user's token.
class HttpFetcher implements Fetcher {
  HttpFetcher({this.timeout = const Duration(seconds: 60)});
  final Duration timeout;

  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress}) async {
    if (url.scheme != 'https') throw const FetchError('Only https addresses are allowed.');
    final host = url.host;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..idleTimeout = const Duration(seconds: 5);
    try {
      var current = url;
      for (var hop = 0; hop < 5; hop++) {
        final req = await client.getUrl(current).timeout(timeout);
        req.followRedirects = false;
        req.headers.set(HttpHeaders.userAgentHeader, userAgent ?? 'SplitRoute');
        headers.forEach(req.headers.set);
        final res = await req.close().timeout(timeout);
        if (res.isRedirect) {
          final loc = res.headers.value(HttpHeaders.locationHeader);
          await res.drain<void>();
          final next = loc == null ? null : current.resolve(loc);
          if (next == null || next.scheme != 'https') throw const FetchError('The server redirected somewhere that is not https.');
          current = next;
          continue;
        }
        final out = BytesBuilder(copy: false);
        final total = res.contentLength;
        await for (final chunk in res.timeout(timeout)) {
          out.add(chunk);
          if (out.length > limit) throw FetchError('The answer from $host is larger than ${limit >> 20} MB.');
          if (progress != null) progress(total > 0 ? out.length / total : null);
        }
        final h = <String, String>{};
        res.headers.forEach((k, v) => h[k.toLowerCase()] = v.join(', '));
        return FetchResult(res.statusCode, out.takeBytes(), h);
      }
      throw FetchError('$host redirected too many times.');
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
}
