import 'package:crypto/crypto.dart';

import '../net/http.dart';

/// The release the ready-made lists come from. Each is `<name>.list`, listed with its checksum in `SHA256SUMS`.
const defaultReleaseBase = 'https://raw.githubusercontent.com/split-route/routing-rules/release';
const maxListBytes = 64 << 20;

/// `<sha256>  <file>` lines (the file name may start with `*` in binary mode).
Map<String, String> parseSums(String text) {
  final m = <String, String>{};
  for (final line in text.split('\n')) {
    final f = line.trim().split(RegExp(r'\s+'));
    if (f.length == 2) m[f[1].startsWith('*') ? f[1].substring(1) : f[1]] = f[0].toLowerCase();
  }
  return m;
}

String sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

class ReleaseResult {
  const ReleaseResult.ok(String this.text) : error = null;
  const ReleaseResult.failed(String this.error) : text = null;
  final String? text;
  final String? error;
}

/// The names of the lists in a release.
Future<List<String>> releaseNames(Fetcher f, {String base = defaultReleaseBase}) async {
  final r = await f.get(Uri.parse('$base/SHA256SUMS'), limit: 1 << 20);
  if (r.status != 200) throw FetchError('The release answered HTTP ${r.status}.');
  return [
    for (final k in parseSums(r.text).keys)
      if (k.endsWith('.list')) k.substring(0, k.length - 5)
  ]..sort();
}

/// Downloads one list and checks it against the release's checksums. A list that can't be downloaded or verified is never
/// accepted: the caller keeps its last verified copy, so a network hiccup never drops routes.
Future<ReleaseResult> downloadRelease(Fetcher f, String name, {String base = defaultReleaseBase, Map<String, String>? sums, void Function(double?)? progress}) async {
  try {
    if (sums == null) {
      final r = await f.get(Uri.parse('$base/SHA256SUMS'), limit: 1 << 20);
      if (r.status != 200) return ReleaseResult.failed('SHA256SUMS: HTTP ${r.status}');
      sums = parseSums(r.text);
    }
    final want = sums['$name.list'];
    if (want == null) return const ReleaseResult.failed('not in this release');
    final r = await f.get(Uri.parse('$base/$name.list'), limit: maxListBytes, progress: progress);
    if (r.status != 200) return ReleaseResult.failed('HTTP ${r.status}');
    if (sha256Hex(r.body) != want) return const ReleaseResult.failed('checksum mismatch');
    return ReleaseResult.ok(r.text);
  } on FetchError catch (e) {
    return ReleaseResult.failed(e.message);
  }
}

/// Titles and descriptions of the release lists, and the action most people want (see the release's sources.yaml). Content, not
/// engine: the release may add lists after this build, which show under their bare name.
class CatalogEntry {
  const CatalogEntry(this.name, this.title, this.description, this.action);
  final String name, title, description, action;
}

const catalog = [
  CatalogEntry('ir-cidr', 'Iran IP ranges', 'Addresses registered in Iran. Direct keeps Iranian sites off the server.', 'direct'),
  CatalogEntry('ir-domains', 'Iranian websites', 'Iranian domains, .ir and sites hosted in Iran.', 'direct'),
  CatalogEntry('ir-injected', 'Iran block pages', "Addresses Iran's DNS returns for filtered sites.", 'block'),
  CatalogEntry('private', 'Local networks', 'Private and special-use ranges, such as your home network.', 'direct'),
  CatalogEntry('malware', 'Malware', 'Known malware and command servers.', 'block'),
  CatalogEntry('phishing', 'Phishing', 'Sites that imitate others to steal passwords.', 'block'),
  CatalogEntry('cryptominers', 'Crypto miners', 'In-browser cryptocurrency miners.', 'block'),
  CatalogEntry('ads', 'Ads and trackers', 'Ad networks and trackers, Iranian ones included.', 'block'),
  CatalogEntry('ads-lite', 'Ads and trackers (lite)', 'A smaller ads rule for low-memory devices.', 'block'),
  CatalogEntry('tracking', 'Device telemetry', 'Telemetry from Windows, phones and smart TVs.', 'block'),
  CatalogEntry('sanctioned', 'Sites that block Iran', 'Services that refuse Iranian IP addresses.', 'tunnel'),
  CatalogEntry('social', 'Social networks', 'Major social networks and their apps.', 'tunnel'),
  CatalogEntry('nsfw', 'Adult content', 'Adult websites.', 'block'),
  CatalogEntry('arvancloud', 'ArvanCloud', 'Iranian CDN and cloud, including its servers abroad.', 'direct'),
  CatalogEntry('parspack', 'ParsPack', 'Iranian hosting and cloud servers.', 'direct'),
  CatalogEntry('derak', 'Derak Cloud', 'Iranian CDN.', 'direct'),
  CatalogEntry('cloudflare', 'Cloudflare', "Cloudflare's CDN and services.", 'tunnel'),
  CatalogEntry('cloudfront', 'Amazon CloudFront', "Amazon's CDN.", 'tunnel'),
  CatalogEntry('fastly', 'Fastly', "Fastly's CDN.", 'tunnel'),
  CatalogEntry('gcore', 'Gcore', "Gcore's CDN and cloud.", 'tunnel'),
  CatalogEntry('telegram', 'Telegram', "Telegram's servers.", 'tunnel'),
  CatalogEntry('tor-exit', 'Tor exit nodes', 'Addresses Tor traffic leaves the Tor network from.', 'tunnel'),
  CatalogEntry('netflix', 'Netflix', "Netflix's own network.", 'tunnel'),
];

CatalogEntry describeRelease(String name) =>
    catalog.where((c) => c.name == name).firstOrNull ?? CatalogEntry(name, name, '', 'direct');
