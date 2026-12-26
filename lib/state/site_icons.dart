import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../models/models.dart' show Phase;
import '../net/http.dart';
import 'connection.dart';
import 'prefs.dart';
import 'services.dart';

/// Whether [site] is a name on the internet: not an address or a local network's name.
bool isPublicSite(String site) =>
    RegExp(r'^(?:[a-z0-9_](?:[a-z0-9_-]*[a-z0-9])?\.)+(?:[a-z]{2,}|xn--[a-z0-9-]+)$').hasMatch(site) &&
    !RegExp(r'\.(?:local|localhost|localdomain|lan|home|internal|intranet|corp|private|test|invalid|example|onion|arpa)$').hasMatch(site);

/// The icons of sites, from Google's icon service: it is told the site's main domain, as the option that
/// records them says. Kept in [dir] under names that don't say whose they are; an empty file is a site without one.
class SiteIcons {
  SiteIcons(this.dir, this.fetcher);
  final Directory dir;
  final Fetcher fetcher;

  static const _keep = Duration(days: 30), _keepNone = Duration(days: 7);
  static const _atOnce = 4;

  /// Not the app's own: the service isn't told which app asks.
  static const _agent = 'Mozilla/5.0';

  int _running = 0, _cleared = 0;
  final _waiting = <Completer<void>>[];
  late final Future<void> _swept = _sweep();

  File _file(String site) => File(p.join(dir.path, sha256.convert(utf8.encode(site)).toString()));

  /// Deletes what is out of date, once a start: also the icons of sites that are no longer listed.
  Future<void> _sweep() async {
    try {
      if (!dir.existsSync()) return;
      await for (final f in dir.list()) {
        if (f is! File) continue;
        final s = f.statSync();
        if (DateTime.now().difference(s.modified) > (s.size == 0 ? _keepNone : _keep)) await f.delete();
      }
    } catch (_) {
      // The next start does.
    }
  }

  /// The saved icon: empty when the site has none, null when it is not known yet.
  Future<Uint8List?> saved(String site) async {
    await _swept;
    try {
      final f = _file(site);
      return f.existsSync() ? await f.readAsBytes() : null;
    } catch (_) {
      return null;
    }
  }

  /// Asks for the site's icon and saves it, or that it has none. Without an answer nothing is saved.
  Future<Uint8List?> fetch(String site, {required bool Function() wanted}) async {
    final run = _cleared;
    if (_running >= _atOnce) {
      final turn = Completer<void>();
      _waiting.add(turn);
      await turn.future; // the one that ended leaves its place to this one
    } else {
      _running++;
    }
    try {
      // Scrolled away, disconnected or deleted while it waited.
      if (!wanted() || run != _cleared) return null;
      final icon = await _ask(site);
      if (icon == null || run != _cleared) return null;
      try {
        await dir.create(recursive: true);
        await _file(site).writeAsBytes(icon);
        if (run != _cleared) await clear();
      } catch (_) {
        // Shown all the same.
      }
      return icon.isEmpty ? null : icon;
    } finally {
      if (_waiting.isEmpty) {
        _running--;
      } else {
        _waiting.removeAt(0).complete();
      }
    }
  }

  /// The icon, empty when the service knows none (its 404 has a globe in it), null without an answer.
  Future<Uint8List?> _ask(String site) async {
    try {
      final url = Uri.https('www.google.com', '/s2/favicons', {'domain': site, 'sz': '64'});
      final r = await fetcher.get(url, limit: 64 << 10, userAgent: _agent).timeout(const Duration(seconds: 10));
      if (r.status == 404) return Uint8List(0);
      return r.status == 200 && r.body.length > 8 && listEquals(r.body.sublist(0, 4), const [0x89, 0x50, 0x4E, 0x47]) ? r.body : null;
    } catch (_) {
      return null;
    }
  }

  /// With the statistics: which sites have an icon here tells which were used.
  Future<void> clear() async {
    _cleared++;
    try {
      if (dir.existsSync()) await dir.delete(recursive: true);
    } catch (_) {
      // Out of date some day, and swept.
    }
  }
}

final siteIconsDirProvider = Provider<Directory>((ref) => throw UnimplementedError('set in main'));
final siteIconsProvider = Provider<SiteIcons>((ref) => SiteIcons(ref.watch(siteIconsDirProvider), ref.watch(fetcherProvider)));

/// Whether the service may be asked: only while the app's own traffic goes through the VPN and its rules like every program's, so that the
/// person's own address isn't handed over with the sites. Off, or as a proxy only, it would be.
final _mayAskProvider = Provider<bool>((ref) => ref.watch(connectionProvider.select((c) => c.phase == Phase.on)) && !ref.watch(prefsProvider.select((p) => p.get(D.proxyMode))));

/// A site's icon, or null: none, or not known yet.
final siteIconProvider = FutureProvider.autoDispose.family<Uint8List?, String>((ref, site) async {
  if (!isPublicSite(site)) return null;
  final icons = ref.watch(siteIconsProvider);
  final ask = ref.watch(_mayAskProvider);
  final saved = await icons.saved(site);
  if (saved != null) {
    // Stays in memory: a row that scrolls back into view has its icon at once.
    if (ref.mounted) ref.keepAlive();
    return saved.isEmpty ? null : saved;
  }
  if (!ask || !ref.mounted) return null;
  final icon = await icons.fetch(site, wanted: () => ref.mounted && ref.read(_mayAskProvider));
  // Not asked again each time its row scrolls into view.
  if (ref.mounted) ref.keepAlive();
  return icon;
});
