import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io' show Process, ProcessException;

import '../core/platform.dart';
import '../net/http.dart';

class UpdateInfo {
  const UpdateInfo(this.version, this.url, {this.asset, this.sha256});
  final String version;

  /// This system's package of the app ([assetNames]: the zipped app on macOS, the APK on Android) and its checksum file, when the
  /// release has both (an older release is installed by hand). Both are on this project's GitHub releases, https only.
  final Uri? asset, sha256;

  /// The release page, which must be on this project's GitHub: the app never opens an address the answer chose.
  final String url;
}

/// The releases of this app, asked of GitHub without a token (https only).
const releasesApi =
    'https://api.github.com/repos/split-route/app/releases/latest';
const releasesPage = 'https://github.com/split-route/app/releases';

/// The name of a release's zipped app for both kinds of Mac, which is also the name of its checksum file without ".sha256". Versions
/// up to 0.14 know only this one.
String zipName(String version) => 'Splitroute_${version}_macos.zip';

/// The zipped app for one kind of Mac, about half the size.
String macZipName(String version, {required bool appleSilicon}) =>
    'Splitroute_${version}_macos_${appleSilicon ? 'apple_silicon' : 'intel'}.zip';

/// Whether this Mac has Apple silicon, also when the Intel app runs on it under Rosetta (it then moves to the right one); null when
/// the system doesn't say.
bool? _appleSilicon() {
  try {
    final r = Process.runSync('/usr/sbin/sysctl', ['-n', 'hw.optional.arm64']);
    if (r.exitCode != 0) return Abi.current() == Abi.macosX64 ? false : null; // an Intel Mac may not know the name
    return '${r.stdout}'.trim() == '1';
  } on ProcessException {
    return null;
  }
}

/// The name of a release's Android app, which is also the name of its checksum file without ".sha256".
String apkName(String version) => 'Splitroute_${version}_android.apk';

/// The packages this system can install, the best first: the APK on Android, the zipped app elsewhere (only macOS installs it itself).
List<String> assetNames(String version) {
  if (isAndroid) return [apkName(version)];
  final arm = isMacOS ? _appleSilicon() : null;
  return [
    if (arm != null) macZipName(version, appleSilicon: arm),
    zipName(version),
  ];
}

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
  List<String> Function(String version) names = assetNames,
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

  Uri? file, sha;
  for (final name in names(version)) {
    file = asset(name);
    sha = asset('$name.sha256');
    if (file != null && sha != null) break;
  }
  return UpdateInfo(
    version,
    page is String && page.startsWith('https://github.com/split-route/app/')
        ? page
        : releasesPage,
    asset: file != null && sha != null ? file : null,
    sha256: file != null && sha != null ? sha : null,
  );
}
