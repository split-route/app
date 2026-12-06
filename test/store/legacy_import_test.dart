import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/names.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/store/database.dart';
import 'package:splitroute/store/files.dart';
import 'package:splitroute/store/legacy_import.dart';
import 'package:splitroute/store/repository.dart';
import 'package:splitroute/store/secrets.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

// The old app's schema, as `sqlite3 splitroute.db .schema` prints it (the tables the import reads).
const _schema = '''
CREATE TABLE profiles (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE CHECK (length(name) BETWEEN 1 AND 64), position INTEGER NOT NULL, created_at TEXT NOT NULL);
CREATE TABLE subscriptions (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE COLLATE NOCASE, last_error TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
  user_agent TEXT NOT NULL DEFAULT '', max_servers INTEGER NOT NULL DEFAULT 0, include_filter TEXT NOT NULL DEFAULT '', exclude_filter TEXT NOT NULL DEFAULT '', udp_relay TEXT NOT NULL DEFAULT '', allow_insecure TEXT NOT NULL DEFAULT '', tcp_fast_open TEXT NOT NULL DEFAULT '');
CREATE TABLE tunnels (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE COLLATE NOCASE, kind TEXT NOT NULL DEFAULT 'openvpn', source_sha256 TEXT NOT NULL, remotes TEXT NOT NULL DEFAULT '',
  needs_auth INTEGER NOT NULL DEFAULT 0, key_encrypted INTEGER NOT NULL DEFAULT 0, subscription_id INTEGER, warning TEXT NOT NULL DEFAULT '', position INTEGER NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
  server_override TEXT NOT NULL DEFAULT '', country TEXT NOT NULL DEFAULT '', country_at INTEGER NOT NULL DEFAULT 0, origin_sha256 TEXT NOT NULL DEFAULT '', via_tunnel_id INTEGER);
CREATE TABLE lists (id INTEGER PRIMARY KEY, profile_id INTEGER NOT NULL, name TEXT NOT NULL, source TEXT NOT NULL, action TEXT NOT NULL, tunnel_id INTEGER, position INTEGER NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '', builder TEXT NOT NULL DEFAULT '', ruleset BLOB);
CREATE TABLE entries (list_id INTEGER NOT NULL, position INTEGER NOT NULL, kind TEXT NOT NULL, value TEXT NOT NULL, PRIMARY KEY (list_id, kind, value));
CREATE TABLE import_sources (list_id INTEGER PRIMARY KEY, url TEXT NOT NULL, refresh_hours INTEGER NOT NULL DEFAULT 0, etag TEXT NOT NULL DEFAULT '', last_modified TEXT NOT NULL DEFAULT '', sha256 TEXT NOT NULL DEFAULT '', fetched_at TEXT NOT NULL DEFAULT '', checked_at TEXT NOT NULL DEFAULT '', last_error TEXT NOT NULL DEFAULT '', force INTEGER NOT NULL DEFAULT 0, skipped INTEGER NOT NULL DEFAULT 0);
CREATE TABLE traffic (bucket INTEGER PRIMARY KEY, direct_down INTEGER NOT NULL DEFAULT 0, direct_up INTEGER NOT NULL DEFAULT 0, proxy_down INTEGER NOT NULL DEFAULT 0, proxy_up INTEGER NOT NULL DEFAULT 0, peak_down INTEGER NOT NULL DEFAULT 0, peak_up INTEGER NOT NULL DEFAULT 0);
CREATE TABLE settings (id INTEGER PRIMARY KEY, created_at TEXT NOT NULL, migrated_from TEXT NOT NULL DEFAULT '', base_url TEXT NOT NULL DEFAULT '', vpn_on INTEGER NOT NULL DEFAULT 0, selected_tunnel_id INTEGER, routing_on INTEGER NOT NULL DEFAULT 1,
  active_profile_id INTEGER NOT NULL DEFAULT 1, final_action TEXT NOT NULL DEFAULT 'tunnel', final_tunnel_id INTEGER, kill_switch INTEGER NOT NULL DEFAULT 0, kill_switch_lan INTEGER NOT NULL DEFAULT 1, bootstrap TEXT NOT NULL DEFAULT '',
  block_quic INTEGER NOT NULL DEFAULT 0, block_stun INTEGER NOT NULL DEFAULT 0, block_ipv6 INTEGER NOT NULL DEFAULT 1, tls_fingerprint TEXT NOT NULL DEFAULT '', dns_type TEXT NOT NULL DEFAULT '', dns_server TEXT NOT NULL DEFAULT '', tun_stack TEXT NOT NULL DEFAULT '', tun_mtu INTEGER NOT NULL DEFAULT 0);
''';

String hex(String s) => sha256.convert(utf8.encode(s)).toString();

void main() {
  late Directory old, work;
  late AppDatabase db;
  late Repository repo;
  late Secrets secrets;
  late ListFiles files;
  final prefs = <String, Object>{};

  Future<void> setPref<T>(PrefKey<T> k, T v) async => prefs[k.name] = v as Object;

  void put(String rel, String text) {
    final f = File('${old.path}/$rel')..createSync(recursive: true);
    f.writeAsStringSync(text);
  }

  setUp(() {
    old = Directory.systemTemp.createTempSync('old');
    work = Directory.systemTemp.createTempSync('new');
    prefs.clear();
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    repo = Repository(db);
    secrets = Secrets(File('${work.path}/secrets.json'));
    files = ListFiles(Directory('${work.path}/lists'));

    final d = sql.sqlite3.open('${old.path}/splitroute.db');
    d.execute(_schema);
    final longName = '${'س' * 40}🇩🇪'; // 40 characters, over 64 bytes
    const vless = '{"type":"vless","server":"example.com","server_port":443,"uuid":"b0e80a62-8a51-47f0-91f1-f0f7faf8d9d4"}';
    d.execute("INSERT INTO profiles VALUES (1, 'Default', 0, 'x'), (2, 'Work', 1, 'x')");
    d.execute("INSERT INTO subscriptions (id, name, last_error, created_at, updated_at, user_agent, max_servers, include_filter) VALUES (1, 'Nord', '', 'x', '2026-11-30 10:00:00', 'clash', 5, 'DE')");
    d.execute("INSERT INTO tunnels (id, name, kind, source_sha256, needs_auth, key_encrypted, subscription_id, position, created_at, updated_at, country, country_at) VALUES (1, 'ali (1)', 'openvpn', '${hex('client\nremote a 1 tcp\n')}', 1, 0, NULL, 0, 'x', 'x', 'DE', 1700000000)");
    d.execute("INSERT INTO tunnels (id, name, kind, source_sha256, subscription_id, position, created_at, updated_at) VALUES (2, '$longName', 'vless', '${hex(vless)}', 1, 1, 'x', 'x')");
    d.execute("INSERT INTO tunnels (id, name, kind, source_sha256, subscription_id, position, created_at, updated_at, via_tunnel_id) VALUES (3, 'Through', 'vless', '${hex(vless)}', 1, 2, 'x', 'x', 2)");
    d.execute("INSERT INTO tunnels (id, name, kind, source_sha256, position, created_at, updated_at) VALUES (4, 'Tampered', 'vless', '${hex(vless)}', 3, 'x', 'x')");
    d.execute("INSERT INTO lists (id, profile_id, name, source, action, tunnel_id, position, created_at, updated_at, description) VALUES (1, 1, 'ir-cidr', 'release', 'direct', NULL, 0, 'x', 'x', '')");
    d.execute("INSERT INTO lists (id, profile_id, name, source, action, tunnel_id, position, created_at, updated_at, builder) VALUES (2, 1, 'Mine', 'custom', 'tunnel', 1, 1, 'x', 'x', '{\"domain_suffix\":[\"example.org\"]}')");
    d.execute("INSERT INTO lists (id, profile_id, name, source, action, position, created_at, updated_at) VALUES (3, 2, 'Imported', 'import', 'block', 0, 'x', 'x')");
    d.execute("INSERT INTO import_sources (list_id, url, refresh_hours, etag) VALUES (3, 'https://example.com/list.txt', 6, 'abc')");
    d.execute("INSERT INTO entries VALUES (3, 0, 'domain_suffix', 'ads.example'), (3, 1, 'cidr', '8.8.8.0/24'), (3, 2, 'domain', 'exact.example'), (3, 3, 'asn', '13335'), (3, 4, 'keyword', 'tracker')");
    d.execute("INSERT INTO traffic VALUES (100, 1, 2, 3, 4, 5, 6)");
    d.execute("INSERT INTO settings (id, created_at, selected_tunnel_id, routing_on, active_profile_id, final_action, final_tunnel_id, kill_switch, bootstrap, dns_type, dns_server, tun_stack, tun_mtu) VALUES (1, 'x', 2, 0, 2, 'direct', NULL, 1, '8.8.8.8', 'tls', '9.9.9.9', '', 1400)");
    d.dispose();

    put('tunnels/1/profile.ovpn', 'client\nremote a 1 tcp\n');
    put('tunnels/1/credentials.json', '{"username":"u","password":"p","keyPassword":""}');
    put('tunnels/2/options.json', vless);
    put('tunnels/3/options.json', vless);
    put('tunnels/4/options.json', '{"type":"vless","tampered":true}');
    put('subscriptions/1/url', 'https://sub.example.net/token123\n');
    put('subscriptions/1/info.json', '{"upload":10,"download":20,"total":100,"expire":1811721600}');
    put('lists/ir-cidr.list', '1.2.3.0/24\n');
  });

  tearDown(() {
    old.deleteSync(recursive: true);
    work.deleteSync(recursive: true);
  });

  LegacyImporter importer() => LegacyImporter(root: LegacyRoot(old), repo: repo, files: files, secrets: secrets, setPref: setPref);

  test('the preview counts what is there', () {
    final p = importer().preview();
    expect([p.servers, p.subscriptions, p.rules, p.profiles], [4, 1, 3, 2]);
  });

  test('servers, subscriptions and secrets come over with their ids mapped and nothing of the old files changed', () async {
    final before = File('${old.path}/tunnels/1/credentials.json').readAsStringSync();
    final r = await importer().run();
    expect([r.servers, r.subscriptions, r.credentials], [3, 1, 1]);
    expect(r.skipped.single, contains('Tampered'), reason: 'a saved file that no longer matches its hash is not trusted');
    final servers = await repo.servers();
    expect(servers.map((s) => s.protocol), ['openvpn', 'vless', 'vless']);
    final through = servers.last;
    expect(through.via, servers[1].id, reason: 'the hop is the new id of the server it went through');
    expect(servers.first.country, 'DE');
    expect(servers.first.countryAt, isNotNull);
    for (final s in servers) {
      expect(nameBytes(s.name), lessThanOrEqualTo(64), reason: 'a name the service would refuse is cut');
    }
    expect(secrets.serverSecret(servers.first.id)?.username, 'u');
    final sub = (await repo.subscriptions()).single;
    expect([sub.userAgent, sub.maxServers, sub.includeFilter, sub.usedBytes, sub.totalBytes], ['clash', 5, 'DE', 30, 100]);
    expect(secrets.subscriptionUrl(sub.id), 'https://sub.example.net/token123');
    expect(servers[1].subscriptionId, sub.id);
    expect(File('${old.path}/tunnels/1/credentials.json').readAsStringSync(), before);
  });

  test('rules: release lists keep their text, imports become text with the entry syntax, profiles and actions follow', () async {
    await importer().run();
    final profiles = await repo.profiles();
    expect(profiles.map((p) => p.name), ['Default', 'Work']);
    final rules = await repo.rules(profiles.first.id);
    expect(rules.map((r) => r.source), ['release', 'custom']);
    final release = rules.first;
    expect(release.name, 'Iran IP ranges');
    expect(release.url, 'ir-cidr');
    expect(files.text(release.id), '1.2.3.0/24\n');
    final mine = rules.last;
    expect(mine.serverId, (await repo.servers()).first.id);
    expect(jsonDecode(mine.builder!)['domain_suffix'], ['example.org']);
    final imported = (await repo.rules(profiles.last.id)).single;
    expect([imported.action, imported.url, imported.refreshHours, imported.etag], ['block', 'https://example.com/list.txt', 6, 'abc']);
    expect(files.text(imported.id), 'ads.example\n8.8.8.0/24\nfull:exact.example\nAS13335\nkeyword:tracker\n');
  });

  test('traffic and settings come over, and the connection itself stays off', () async {
    await importer().run();
    expect((await repo.trafficSince(0)).single.proxyDown, 3);
    final servers = await repo.servers();
    expect(prefs[D.selectedServer.name], servers[1].id);
    expect([prefs[K.killSwitch.name], prefs[K.bootstrap.name], prefs[K.dnsType.name], prefs[K.tunMtu.name]],
        [true, '8.8.8.8', 'tls', 1400]);
    expect([for (final x in await repo.profiles()) x.finalAction], everyElement('direct'), reason: 'the old default route goes into each profile');
    expect(prefs.containsKey(D.vpnOn.name), isFalse, reason: 'the person turns the VPN on');
    expect(prefs[D.profile.name], (await repo.profiles()).last.id);
  });
}

