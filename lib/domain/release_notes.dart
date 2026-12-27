import 'dart:convert';

import '../net/http.dart';
import 'updates.dart';

/// What changed in one version, a line for each change, as plain text: nothing in it is a link or is formatted.
class ReleaseNotes {
  const ReleaseNotes(this.version, {required this.en, this.fa = const []});
  final String version;
  final List<String> en, fa;

  /// Reads `changes/VERSION.md`, or the release page it was published on: the bullets under `## English` and `## فارسی`, up to the next
  /// heading. Null without English ones (a release from before there were notes).
  static ReleaseNotes? parse(String version, String text) {
    final found = {'English': <String>[], 'فارسی': <String>[]};
    List<String>? into;
    for (final line in const LineSplitter().convert(text)) {
      if (line.startsWith('## ')) {
        into = found[line.substring(3).trim()];
      } else if (into != null && line.startsWith('- ')) {
        final s = line.substring(2).trim();
        if (s.isNotEmpty) into.add(s);
      }
    }
    return found['English']!.isEmpty ? null : ReleaseNotes(version, en: found['English']!, fa: found['فارسی']!);
  }
}

/// Those of [all] after version [after] up to [upTo], the newest first.
List<ReleaseNotes> notesBetween(Iterable<ReleaseNotes> all, {required String after, required String upTo}) =>
    [for (final n in all) if (isNewer(n.version, after) && !isNewer(n.version, upTo)) n]..sort((a, b) => isNewer(a.version, b.version) ? -1 : 1);

/// The last releases, for the ones a person skipped. Asked only once a newer version is found.
const recentReleasesApi = 'https://api.github.com/repos/split-route/app/releases?per_page=10';

/// The notes of the releases after [current] up to [found]. Throws a [FetchError] when GitHub can't be reached.
Future<List<ReleaseNotes>> fetchReleaseNotes(Fetcher f, {required String current, required String found}) async {
  final r = await f.get(Uri.parse(recentReleasesApi), limit: 2 << 20, headers: const {'Accept': 'application/vnd.github+json'});
  if (r.status != 200) throw FetchError('GitHub answered HTTP ${r.status}.');
  final Object? j;
  try {
    j = jsonDecode(r.text);
  } on FormatException {
    throw const FetchError('The answer was not a list of releases.');
  }
  return notesBetween([
    if (j is List)
      for (final e in j)
        if (e case {'tag_name': final String tag, 'body': final String body} when e['draft'] != true && e['prerelease'] != true)
          ?ReleaseNotes.parse(tag.replaceFirst(RegExp('^v'), ''), body),
  ], after: current, upTo: found);
}
