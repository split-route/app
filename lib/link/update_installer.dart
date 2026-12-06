import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../domain/updates.dart';
import '../net/http.dart';
import '../core/platform.dart';

/// Downloads a release of the app, checks it against the checksum the release publishes, and swaps it in. The proof is the checksum
/// only (it comes from the same release as the file, so it finds a damaged download, not a replaced release). Nothing here runs
/// unless the person pressed Download or Install. macOS only: other systems are sent to the release page.
class UpdateInstaller {
  UpdateInstaller({
    required this.fetcher,
    required this.downloader,
    required this.root,
    String? bundle,
    this.runSwap = _spawn,
  }) : bundle = bundle ?? runningBundle();

  final Fetcher fetcher;
  final Downloader downloader;

  /// Where staged updates live: one directory per version. Private to the person.
  final Directory root;

  /// The running app (`Splitroute.app`).
  final String? bundle;

  /// Starts the swap script detached; a test gives a fake.
  final Future<void> Function(List<String> args) runSwap;

  static const maxZip = 400 << 20;

  /// The `.app` the running executable is inside, or null for a development run.
  static String? runningBundle() {
    final parts = p.split(Platform.resolvedExecutable);
    final i = parts.lastIndexWhere((x) => x.endsWith('.app'));
    return i < 0 ? null : p.joinAll(parts.sublist(0, i + 1));
  }

  Directory dir(String version) => Directory(p.join(root.path, version));
  Directory staged(String version) =>
      Directory(p.join(dir(version).path, 'Splitroute.app'));

  /// Why this copy can't update itself, or null when it can.
  String? blockedReason() {
    if (!isMacOS)
      return 'Updating in the app is only available on macOS. Install the update from the release page.';
    final b = bundle;
    if (b == null) return 'This is a development build.';
    if (b.contains('/AppTranslocation/'))
      return 'Move Split Route to your Applications folder first.';
    if (const [
      '/opt/homebrew/Caskroom/splitroute',
      '/usr/local/Caskroom/splitroute',
    ].any((d) => Directory(d).existsSync())) {
      return 'Installed with Homebrew: run brew upgrade --cask splitroute.';
    }
    if (!_writable(Directory(p.dirname(b))))
      return "The app's folder isn't writable by you. Install the update from the release page.";
    return null;
  }

  static bool _writable(Directory d) {
    try {
      final probe = File(p.join(d.path, '.splitroute-write-test-$pid'));
      probe.writeAsStringSync('');
      probe.deleteSync();
      return true;
    } on FileSystemException {
      return false;
    }
  }

  /// A staged version newer than [current], if one is on disk; everything else is deleted.
  String? ready(String current) {
    if (!root.existsSync()) return null;
    String? best;
    for (final e in root.listSync().whereType<Directory>()) {
      final name = p.basename(e.path);
      if (!isNewer(name, current) || !staged(name).existsSync()) {
        e.deleteSync(recursive: true);
      } else if (best == null || isNewer(name, best)) {
        best = name;
      }
    }
    for (final e in root.listSync().whereType<Directory>()) {
      if (p.basename(e.path) != best) e.deleteSync(recursive: true);
    }
    return best;
  }

  /// Downloads, checks and stages [info]; returns the staged app. Anything that fails leaves nothing behind.
  Future<Directory> download(
    UpdateInfo info, {
    void Function(double?)? progress,
  }) async {
    final zipUrl = info.zip, shaUrl = info.sha256;
    if (zipUrl == null || shaUrl == null)
      throw const FetchError(
        'This release has no app archive to download. Get it from the release page.',
      );
    final d = dir(info.version);
    if (d.existsSync()) await d.delete(recursive: true);
    await d.create(recursive: true);
    if (!isWindows) await Process.run('chmod', ['700', d.path]);
    try {
      final shaFile = await fetcher.get(shaUrl, limit: 4096);
      final want = shaFile.status == 200 ? parseChecksum(shaFile.text) : null;
      if (want == null)
        throw const FetchError("The checksum of the update can't be read.");
      final zip = File(p.join(d.path, 'Splitroute.zip'));
      await downloader.download(zipUrl, zip, limit: maxZip, progress: progress);
      if (await _sha256(zip) != want)
        throw const FetchError(
          "The download is damaged (its checksum doesn't match). Try again.",
        );
      final out = Directory(p.join(d.path, 'extract'));
      await _unzip(zip, out);
      final items = out
          .listSync()
          .map((e) => p.basename(e.path))
          .where((n) => !n.startsWith('.') && n != '__MACOSX')
          .toList();
      if (items.length != 1 || items.first != 'Splitroute.app')
        throw const FetchError("The archive doesn't hold just Splitroute.app.");
      final app = Directory(p.join(out.path, 'Splitroute.app'));
      await _checkBundle(app, info.version);
      await app.rename(staged(info.version).path);
      await zip.delete();
      await out.delete(recursive: true);
      return staged(info.version);
    } catch (_) {
      if (d.existsSync()) await d.delete(recursive: true);
      rethrow;
    }
  }

  /// The staged app must be this app at the version the release says: not a certificate check, a check that the zip holds the right thing.
  Future<void> _checkBundle(Directory app, String version) async {
    final plist = p.join(app.path, 'Contents', 'Info.plist');
    final id = await _plist(plist, 'CFBundleIdentifier');
    final mine = bundle == null
        ? null
        : await _plist(
            p.join(bundle!, 'Contents', 'Info.plist'),
            'CFBundleIdentifier',
          );
    if (id == null || (mine != null && id != mine))
      throw const FetchError('The downloaded app is not Split Route.');
    if (await _plist(plist, 'CFBundleShortVersionString') != version)
      throw FetchError('The downloaded app is not version $version.');
  }

  static Future<String?> _plist(String file, String key) async {
    final r = await Process.run('/usr/libexec/PlistBuddy', [
      '-c',
      'Print :$key',
      file,
    ]);
    return r.exitCode == 0 ? (r.stdout as String).trim() : null;
  }

  static Future<String> _sha256(File f) async =>
      (await sha256.bind(f.openRead()).first).toString();

  /// `ditto` keeps what an app needs (symlinks, extended attributes, the seal of its signature).
  static Future<void> _unzip(File zip, Directory into) async {
    final r = await Process.run('/usr/bin/ditto', [
      '-x',
      '-k',
      zip.path,
      into.path,
    ]);
    if (r.exitCode != 0) throw const FetchError("The archive can't be opened.");
  }

  /// The script that swaps the app once this process has quit: it keeps the old app until the new one is in place, puts it back if
  /// anything fails, and opens whichever is there. Its arguments are paths, never spliced into the text.
  static const swapScript = r'''#!/bin/sh
pid=$1; new=$2; dest=$3; work=$4
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 60 ]; do sleep 0.5; i=$((i+1)); done
if kill -0 "$pid" 2>/dev/null; then exit 1; fi
parent=$(dirname "$dest")
tmp="$parent/.Splitroute.new.$$"
old="$parent/.Splitroute.old.$$"
if ! /usr/bin/ditto "$new" "$tmp"; then rm -rf "$tmp"; /usr/bin/open "$dest"; exit 1; fi
if ! mv "$dest" "$old"; then rm -rf "$tmp"; /usr/bin/open "$dest"; exit 1; fi
if mv "$tmp" "$dest"; then rm -rf "$old" "$work"; else mv "$old" "$dest"; rm -rf "$tmp"; fi
/usr/bin/open "$dest"
''';

  static Future<void> _spawn(List<String> args) async {
    await Process.start('/usr/bin/nohup', [
      '/bin/sh',
      ...args,
    ], mode: ProcessStartMode.detached);
  }

  /// Starts the swap. The caller quits right after: the script waits for that.
  Future<void> install(String version, String current) async {
    final why = blockedReason();
    if (why != null) throw FetchError(why);
    if (!isNewer(version, current))
      throw const FetchError('That is not a newer version.');
    final app = staged(version);
    if (!app.existsSync())
      throw const FetchError('The update is not downloaded.');
    await _checkBundle(app, version);
    final script = File(p.join(dir(version).path, 'swap.sh'));
    await script.writeAsString(swapScript, flush: true);
    await Process.run('chmod', ['700', script.path]);
    await runSwap([script.path, '$pid', app.path, bundle!, dir(version).path]);
  }
}
