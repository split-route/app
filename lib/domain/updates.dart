import 'dart:convert';

import '../net/http.dart';

class UpdateInfo {
  const UpdateInfo(this.version, this.url);
  final String version;

  /// The release page, which must be on this project's GitHub: the app never opens an address the answer chose.
  final String url;
}

/// The releases of this app, asked of GitHub without a token (https only).
const releasesApi = 'https://api.github.com/repos/split-route/app/releases/latest';
const releasesPage = 'https://github.com/split-route/app/releases';

List<int>? _parts(String v) {
  final m = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)').firstMatch(v.trim());
  return m == null ? null : [for (var i = 1; i <= 3; i++) int.parse(m.group(i)!)];
}

/// Whether [latest] is a newer version than [current]. A development build ("dev") is never told to update, and a tag that isn't
/// three dotted numbers is ignored.
bool isNewer(String latest, String current) {
  final l = _parts(latest), c = _parts(current);
  if (l == null || c == null) return false;
  for (var i = 0; i < 3; i++) {
    if (l[i] != c[i]) return l[i] > c[i];
  }
  return false;
}

/// The newest release, or null when this is it. Throws a [FetchError] when GitHub can't be reached.
Future<UpdateInfo?> checkForUpdate(Fetcher f, String current) async {
  final r = await f.get(Uri.parse(releasesApi), limit: 1 << 20, headers: const {'Accept': 'application/vnd.github+json'});
  if (r.status != 200) throw FetchError('GitHub answered HTTP ${r.status}.');
  final j = jsonDecode(r.text);
  if (j is! Map || j['tag_name'] is! String) throw const FetchError('The answer was not a release.');
  final tag = j['tag_name'] as String;
  if (!isNewer(tag, current)) return null;
  final page = j['html_url'];
  return UpdateInfo(tag.replaceFirst(RegExp('^v'), ''), page is String && page.startsWith('https://github.com/split-route/app/') ? page : releasesPage);
}
