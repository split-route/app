import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sql;

import '../domain/names.dart';
import '../domain/releases.dart' show describeRelease;
import '../domain/snapshot_builder.dart' show Secret;
import '../state/prefs.dart';
import 'database.dart';
import 'files.dart';
import 'repository.dart';
import 'secrets.dart';

/// What the Swift app (split-route/macos) left on this Mac: its database, the files of each server and subscription, and its
/// preferences. The app reads them and never changes or deletes any: the old app keeps working beside it, and a failed import can
/// be run again.
class LegacyRoot {
  const LegacyRoot(this.dir, {this.plist});
  final Directory dir;

  /// The old app's preferences file (UserDefaults), when it is somewhere else.
  final File? plist;

  static LegacyRoot standard() {
    final home = Platform.environment['HOME'] ?? '';
    return LegacyRoot(Directory(p.join(home, 'Library', 'Application Support', 'Splitroute')), plist: File(p.join(home, 'Library', 'Preferences', 'io.github.aliraghebi.splitroute.app.plist')));
  }

  File get db => File(p.join(dir.path, 'splitroute.db'));
  bool get exists => db.existsSync();
}

/// How many things there are to bring over, for the question before it.
class LegacyPreview {
  const LegacyPreview({required this.servers, required this.subscriptions, required this.rules, required this.profiles});
  final int servers, subscriptions, rules, profiles;
}

class LegacyResult {
  LegacyResult({this.servers = 0, this.subscriptions = 0, this.rules = 0, this.profiles = 0, this.credentials = 0, this.traffic = 0, List<String>? skipped}) : skipped = skipped ?? [];
  int servers, subscriptions, rules, profiles, credentials, traffic;

  /// What could not come over, and why (a server whose saved file changed, a list that is not readable).
  final List<String> skipped;
}

String _hex(List<int> b) => sha256.convert(b).toString();

DateTime? _time(Object? v) {
  if (v is String && v.isNotEmpty) return DateTime.tryParse(v.contains('T') ? v : v.replaceFirst(' ', 'T'));
  return null;
}

/// One line of a list in the app's entry syntax, from a row of the old `entries` table.
String _entryLine(String kind, String value) => switch (kind) {
      'domain' => 'full:$value',
      'asn' => value.toUpperCase().startsWith('AS') ? value : 'AS$value',
      'keyword' => 'keyword:$value',
      'regex' => 'regexp:$value',
      'port' => 'port:$value',
      'app' => 'app:$value',
      'process' => 'process:$value',
      _ => value, // cidr, domain_suffix: the bare forms
    };

class LegacyImporter {
  LegacyImporter({required this.root, required this.repo, required this.files, required this.secrets, required this.setPref});
  final LegacyRoot root;
  final Repository repo;
  final ListFiles files;
  final Secrets secrets;

  /// Writes one preference (the notifier's `set`).
  final Future<void> Function<T>(PrefKey<T> key, T value) setPref;

  /// The database is copied first and read from the copy: the old app may be running (WAL mode), and a read-only open of the live
  /// file could miss what it has not checkpointed.
  sql.Database _open(Directory tmp) {
    final src = root.db;
    final dst = File(p.join(tmp.path, 'old.db'));
    src.copySync(dst.path);
    for (final ext in ['-wal', '-shm']) {
      final f = File('${src.path}$ext');
      if (f.existsSync()) f.copySync('${dst.path}$ext');
    }
    return sql.sqlite3.open(dst.path, mode: sql.OpenMode.readOnly);
  }

  LegacyPreview preview() {
    final tmp = Directory.systemTemp.createTempSync('lg');
    try {
      final d = _open(tmp);
      int n(String t) => d.select('SELECT count(*) AS c FROM $t').first['c'] as int;
      final r = LegacyPreview(servers: n('tunnels'), subscriptions: n('subscriptions'), rules: n('lists'), profiles: n('profiles'));
      d.dispose();
      return r;
    } finally {
      tmp.deleteSync(recursive: true);
    }
  }

  Future<LegacyResult> run() async {
    final tmp = Directory.systemTemp.createTempSync('lg');
    final out = LegacyResult();
    try {
      final d = _open(tmp);
      try {
        await _import(d, out);
      } finally {
        d.dispose();
      }
    } finally {
      tmp.deleteSync(recursive: true);
    }
    return out;
  }

  Future<void> _import(sql.Database d, LegacyResult out) async {
    final subMap = <int, String>{}, serverMap = <int, String>{}, profileMap = <int, String>{};

    // ── subscriptions
    for (final r in d.select('SELECT * FROM subscriptions ORDER BY id')) {
      final id = r['id'] as int;
      final sub = await repo.addSubscription(r['name'] as String);
      subMap[id] = sub.id;
      final info = File(p.join(root.dir.path, 'subscriptions', '$id', 'info.json'));
      int? used, total;
      DateTime? expires;
      if (info.existsSync()) {
        try {
          final j = jsonDecode(info.readAsStringSync()) as Map<String, dynamic>;
          used = ((j['upload'] as num?) ?? 0).toInt() + ((j['download'] as num?) ?? 0).toInt();
          total = (j['total'] as num?)?.toInt();
          final e = (j['expire'] as num?)?.toInt() ?? 0;
          if (e > 0) expires = DateTime.fromMillisecondsSinceEpoch(e * 1000, isUtc: true);
        } catch (_) {}
      }
      await repo.updateSubscription(
        sub.id,
        SubscriptionsCompanion(
          lastError: Value(r['last_error'] as String? ?? ''),
          updatedAt: Value(_time(r['updated_at'])),
          usedBytes: Value(used),
          totalBytes: Value(total),
          expiresAt: Value(expires),
          userAgent: Value(r['user_agent'] as String? ?? ''),
          maxServers: Value(r['max_servers'] as int? ?? 0),
          includeFilter: Value(r['include_filter'] as String? ?? ''),
          excludeFilter: Value(r['exclude_filter'] as String? ?? ''),
          udpRelay: Value(r['udp_relay'] as String? ?? ''),
          allowInsecure: Value(r['allow_insecure'] as String? ?? ''),
          tcpFastOpen: Value(r['tcp_fast_open'] as String? ?? ''),
        ),
      );
      final url = File(p.join(root.dir.path, 'subscriptions', '$id', 'url'));
      if (url.existsSync()) await secrets.saveSubscriptionUrl(sub.id, url.readAsStringSync().trim());
      out.subscriptions++;
    }

    // ── servers (a hop is mapped once every server has its new id)
    final vias = <int, int>{};
    for (final r in d.select('SELECT * FROM tunnels ORDER BY position, id')) {
      final id = r['id'] as int;
      final name = r['name'] as String;
      final kind = r['kind'] as String;
      final f = File(p.join(root.dir.path, 'tunnels', '$id', kind == 'openvpn' ? 'profile.ovpn' : 'options.json'));
      if (!f.existsSync()) {
        out.skipped.add('$name: its saved file is missing');
        continue;
      }
      final bytes = f.readAsBytesSync();
      // The old app checked this hash before every send; a file that no longer matches is not trusted here either.
      if (_hex(bytes) != r['source_sha256']) {
        out.skipped.add('$name: its saved file changed since it was imported');
        continue;
      }
      final s = await repo.addServer(
        name: name,
        protocol: kind,
        options: utf8.decode(bytes),
        needsAuth: (r['needs_auth'] as int? ?? 0) == 1,
        keyEncrypted: (r['key_encrypted'] as int? ?? 0) == 1,
        subscriptionId: r['subscription_id'] == null ? null : subMap[r['subscription_id'] as int],
        sourceSha: r['source_sha256'] as String,
        warning: r['warning'] as String? ?? '',
      );
      serverMap[id] = s.id;
      if (r['via_tunnel_id'] != null) vias[id] = r['via_tunnel_id'] as int;
      final at = r['country_at'] as int? ?? 0;
      await repo.updateServer(
        s.id,
        ServersCompanion(
          serverOverride: Value(r['server_override'] as String? ?? ''),
          country: Value(r['country'] as String? ?? ''),
          countryAt: Value(at > 0 ? DateTime.fromMillisecondsSinceEpoch(at * 1000) : null),
          originSha: Value((r['origin_sha256'] as String? ?? '').isEmpty ? null : r['origin_sha256'] as String),
        ),
      );
      final cred = File(p.join(root.dir.path, 'tunnels', '$id', 'credentials.json'));
      if (cred.existsSync()) {
        try {
          final j = jsonDecode(cred.readAsStringSync()) as Map<String, dynamic>;
          await secrets.saveServer(s.id, Secret(username: j['username'] as String? ?? '', password: j['password'] as String? ?? '', keyPassword: j['keyPassword'] as String? ?? ''));
          out.credentials++;
        } catch (_) {
          out.skipped.add('$name: its saved sign-in could not be read');
        }
      }
      out.servers++;
    }
    for (final e in vias.entries) {
      final from = serverMap[e.key], to = serverMap[e.value];
      if (from != null && to != null) await repo.updateServer(from, ServersCompanion(via: Value(to)));
    }

    // ── profiles: the first one becomes the app's own default
    final first = (await repo.profiles()).first;
    var firstDone = false;
    for (final r in d.select('SELECT * FROM profiles ORDER BY position, id')) {
      final id = r['id'] as int;
      final name = capName(r['name'] as String);
      if (!firstDone) {
        firstDone = true;
        await repo.renameProfile(first.id, name);
        profileMap[id] = first.id;
      } else {
        profileMap[id] = (await repo.addProfile(name)).id;
      }
      out.profiles++;
    }

    // ── rules
    for (final r in d.select('SELECT * FROM lists ORDER BY profile_id, position, id')) {
      final listId = r['id'] as int;
      final profile = profileMap[r['profile_id'] as int];
      if (profile == null) continue;
      final oldName = r['name'] as String;
      final source = r['source'] as String;
      final action = r['action'] as String;
      final blob = r['ruleset'];
      final serverId = r['tunnel_id'] == null ? null : serverMap[r['tunnel_id'] as int];
      final imp = d.select('SELECT * FROM import_sources WHERE list_id = ?', [listId]);
      final entryRows = source == 'import' && blob == null ? d.select('SELECT kind, value FROM entries WHERE list_id = ? ORDER BY position', [listId]) : null;
      try {
        final String name, description, kindOut;
        if (source == 'release') {
          final c = describeRelease(oldName);
          name = c.title;
          description = (r['description'] as String? ?? '').isEmpty ? c.description : r['description'] as String;
          kindOut = 'release';
        } else {
          name = oldName;
          description = r['description'] as String? ?? '';
          kindOut = source == 'custom' ? 'custom' : (blob != null ? 'ruleset' : 'import');
        }
        final rule = await repo.addRule(
          profileId: profile,
          name: name,
          description: description,
          source: kindOut,
          action: action,
          serverId: action == 'tunnel' ? serverId : null,
          builder: kindOut == 'custom' && (r['builder'] as String? ?? '').isNotEmpty ? r['builder'] as String : null,
          url: source == 'release' ? oldName : (imp.isEmpty ? null : imp.first['url'] as String),
        );
        if (source == 'release') {
          final f = File(p.join(root.dir.path, 'lists', '$oldName.list'));
          if (f.existsSync()) await files.writeText(rule.id, f.readAsStringSync());
        } else if (blob != null) {
          await files.writeData(rule.id, blob as List<int>);
        } else if (entryRows != null) {
          final lines = [for (final e in entryRows) _entryLine(e['kind'] as String, e['value'] as String)];
          await files.writeText(rule.id, '${lines.join('\n')}\n');
          await repo.updateRule(rule.id, RulesCompanion(entries: Value(lines.length)));
        }
        if (imp.isNotEmpty) {
          final i = imp.first;
          await repo.updateRule(
            rule.id,
            RulesCompanion(
              refreshHours: Value(i['refresh_hours'] as int? ?? 0),
              etag: Value(i['etag'] as String? ?? ''),
              sha256: Value(i['sha256'] as String? ?? ''),
              fetchedAt: Value(_time(i['fetched_at'])),
              checkedAt: Value(_time(i['checked_at'])),
              lastError: Value(i['last_error'] as String? ?? ''),
            ),
          );
        }
        out.rules++;
      } on StoreError catch (e) {
        out.skipped.add('$oldName: ${e.message}');
      }
    }

    // ── traffic
    final rows = d.select('SELECT * FROM traffic');
    await repo.mergeTraffic([
      for (final t in rows)
        TrafficBucketsCompanion(
          bucket: Value(t['bucket'] as int),
          directDown: Value(t['direct_down'] as int),
          directUp: Value(t['direct_up'] as int),
          proxyDown: Value(t['proxy_down'] as int),
          proxyUp: Value(t['proxy_up'] as int),
          peakDown: Value(t['peak_down'] as int),
          peakUp: Value(t['peak_up'] as int),
        )
    ]);
    out.traffic = rows.length;

    // ── settings (the connection itself stays off: the person turns it on)
    final st = d.select('SELECT * FROM settings WHERE id = 1');
    if (st.isNotEmpty) {
      final s = st.first;
      final sel = s['selected_tunnel_id'] as int?;
      if (sel != null && serverMap[sel] != null) await setPref(D.selectedServer, serverMap[sel]!);
      await setPref(D.routingOn, (s['routing_on'] as int? ?? 1) == 1);
      final prof = profileMap[s['active_profile_id'] as int? ?? 1];
      if (prof != null) await setPref(D.profile, prof);
      await setPref(D.finalAction, s['final_action'] as String? ?? 'tunnel');
      final ft = s['final_tunnel_id'] as int?;
      await setPref(D.finalServer, ft == null ? '' : (serverMap[ft] ?? ''));
      await setPref(K.killSwitch, (s['kill_switch'] as int? ?? 0) == 1);
      await setPref(K.killSwitchLan, (s['kill_switch_lan'] as int? ?? 1) == 1);
      final b = s['bootstrap'] as String? ?? '';
      await setPref(K.bootstrap, b.isEmpty ? 'auto' : b);
      await setPref(K.blockQuic, (s['block_quic'] as int? ?? 0) == 1);
      await setPref(K.blockStun, (s['block_stun'] as int? ?? 0) == 1);
      await setPref(K.blockIpv6, (s['block_ipv6'] as int? ?? 1) == 1);
      await setPref(K.tlsFingerprint, s['tls_fingerprint'] as String? ?? '');
      final dt = s['dns_type'] as String? ?? '';
      await setPref(K.dnsType, dt.isEmpty ? 'udp' : dt);
      await setPref(K.dnsServer, s['dns_server'] as String? ?? '');
      final ts = s['tun_stack'] as String? ?? '';
      await setPref(K.tunStack, ts.isEmpty ? 'system' : ts);
      await setPref(K.tunMtu, s['tun_mtu'] as int? ?? 0);
    }
    await _importPrefs();
  }

  /// The old app's own preferences (UserDefaults): the look, the quit action, the schedules, the test.
  Future<void> _importPrefs() async {
    final f = root.plist;
    if (f == null || !f.existsSync()) return;
    final r = await Process.run('/usr/bin/plutil', ['-convert', 'json', '-o', '-', f.path]);
    if (r.exitCode != 0) return;
    final m = jsonDecode(r.stdout as String) as Map<String, dynamic>;
    bool? b(String k) => m[k] is bool ? m[k] as bool : (m[k] is num ? (m[k] as num) != 0 : null);
    int? i(String k) => m[k] is num ? (m[k] as num).toInt() : null;
    String? s(String k) => m[k] is String ? m[k] as String : null;
    Future<void> setB(PrefKey<bool> key, String k) async {
      final v = b(k);
      if (v != null) await setPref(key, v);
    }

    final theme = s('theme');
    if (theme != null) await setPref(K.theme, const {'System': 'system', 'Light': 'light', 'Dark': 'dark'}[theme] ?? theme.toLowerCase());
    final unit = s('speedUnit');
    if (unit != null) await setPref(K.speedUnit, unit == 'mbs' ? 'bytes' : 'bits');
    await setB(K.sortByPing, 'sortByPing');
    await setB(K.alwaysOn, 'alwaysOn');
    await setB(K.disconnectOnSleep, 'disconnectOnSleep');
    await setB(K.confirmDisconnect, 'confirmDisconnect');
    await setB(K.confirmRoutingOff, 'confirmRouting');
    await setB(K.confirmKillSwitch, 'confirmKillSwitch');
    await setB(K.confirmProfile, 'confirmProfile');
    await setB(K.smartSelect, 'autoSwitch');
    await setB(K.smartAfterTest, 'smartAfterTest');
    await setB(K.subAutoUpdate, 'subsAutoUpdate');
    await setB(K.subOnOpen, 'subsUpdateOnOpen');
    await setB(K.ruleAutoUpdate, 'listsAutoUpdate');
    await setB(K.ruleOnOpen, 'listsUpdateOnOpen');
    await setB(K.autoUpdateCheck, 'autoCheckUpdates');
    await setB(K.autoUpdateDownload, 'autoDownloadUpdates');
    final every = i('smartInterval');
    if (every != null) await setPref(K.smartInterval, every ~/ 60);
    final health = i('smartHealth');
    if (health != null) await setPref(K.smartHealth, health);
    final tol = i('smartTolerance');
    if (tol != null) await setPref(K.smartTolerance, tol);
    final subs = i('subsIntervalHours');
    if (subs != null) await setPref(K.subInterval, subs);
    final lists = i('listsIntervalHours');
    if (lists != null) await setPref(K.ruleInterval, lists);
    final q = s('quitAction');
    if (q != null) await setPref(K.quitAction, const {'turnOff': 'disconnect', 'keep': 'keep'}[q] ?? 'ask');
    final method = s('testMethod');
    if (method != null && const {'connect', 'tcp', 'icmp'}.contains(method)) await setPref(K.testMethod, method);
    final timeout = i('testTimeout');
    if (timeout != null) await setPref(K.testTimeout, timeout);
    final url = s('testURL');
    if (url != null) await setPref(K.testUrl, url);
    final custom = s('testCustomURL');
    if (custom != null) await setPref(K.testCustomUrl, custom);
  }
}
