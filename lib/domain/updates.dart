import 'dart:convert';

import '../core/platform.dart';
import '../net/http.dart';

class UpdateInfo {
  const UpdateInfo(this.version, this.url, {this.asset, this.sha256});
  final String version;

  /// This system's package of the app ([assetName]: the zipped app on macOS, the APK on Android) and its checksum file, when the
  /// release has both (an older release is installed by hand). Both are on this project's GitHub releases, https only.
  final Uri? asset, sha256;

  /// The release page, which must be on this project's GitHub: the app never opens an address the answer chose.
  final String url;
}

/// The releases of this app, asked of GitHub without a token (https only).
const releasesApi =
    'https://api.github.com/repos/split-route/app/releases/latest';
const releasesPage = 'https://github.com/split-route/app/releases';

/// The name of a release's zipped app, which is also the name of its checksum file without ".sha256".
String zipName(String version) => 'Splitroute_${version}_macos.zip';

/// The name of a release's Android app, which is also the name of its checksum file without ".sha256".
String apkName(String version) => 'Splitroute_${version}_android.apk';

/// The package this system installs: the APK on Android, the zipped app elsewhere (only macOS installs it itself).
String assetName(String version) =>
    isAndroid ? apkName(version) : zipName(version);

/// A release asset's address: https on this project's GitHub releases only, so the answer can't point the download elsewhere.
Uri? assetUrl(Object? s) {
  final u = s is String ? Uri.tryParse(s) : null;
  if (u == null ||
      u.scheme != 'https' ||
      u.host != 'github.com' ||
      u.userInfo.isNotEmpty ||
      u.hasPort) {
    return null;
  }
  return u.path.startsWith('/split-route/app/releases/download/') ? u : null;
}

/// The checksum a `shasum -a 256` file holds: the first 64 hex characters.
String? parseChecksum(String text) {
  final h = text.trim().split(RegExp(r'\s+')).first.toLowerCase();
  return RegExp(r'^[0-9a-f]{64}$').hasMatch(h) ? h : null;
}

List<int>? _parts(String v) {
  final m = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)').firstMatch(v.trim());
  return m == null
      ? null
      : [for (var i = 1; i <= 3; i++) int.parse(m.group(i)!)];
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
Future<UpdateInfo?> checkForUpdate(
  Fetcher f,
  String current, {
  String Function(String version) name = assetName,
}) async {
  final r = await f.get(
    Uri.parse(releasesApi),
    limit: 1 << 20,
    headers: const {'Accept': 'application/vnd.github+json'},
  );
  if (r.status != 200) throw FetchError('GitHub answered HTTP ${r.status}.');
  final j = jsonDecode(r.text);
  if (j is! Map || j['tag_name'] is! String) {
    throw const FetchError('The answer was not a release.');
  }
  final tag = j['tag_name'] as String;
  if (!isNewer(tag, current)) return null;
  final page = j['html_url'];
  final version = tag.replaceFirst(RegExp('^v'), '');
  Uri? asset(String name) {
    final assets = j['assets'];
    if (assets is! List) return null;
    for (final a in assets) {
      if (a is Map && a['name'] == name) {
        return assetUrl(a['browser_download_url']);
      }
    }
    return null;
  }

  final file = asset(name(version));
  final sha = asset('${name(version)}.sha256');
  return UpdateInfo(
    version,
    page is String && page.startsWith('https://github.com/split-route/app/')
        ? page
        : releasesPage,
    asset: file != null && sha != null ? file : null,
    sha256: file != null && sha != null ? sha : null,
  );
}
