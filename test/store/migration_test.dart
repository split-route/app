import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/builtin_rules.dart';
import 'package:splitroute/store/database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

void main() {
  test('an upgrade from an older version whose newer columns already exist opens, and keeps its rows', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get(); // created at the current schema, with its columns
    await db.close();
    // What a development build left behind: every column present, the version still behind.
    final r = raw.sqlite3.open(file.path);
    r.execute('PRAGMA user_version = 5');
    r.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final profiles = await db.select(db.profiles).get();
    expect(profiles.single.id, 'p1');
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), AppDatabase.version);
  });

  test('an upgrade from version 7 adds the auto mode tables and keeps its rows', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/b.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    final r = raw.sqlite3.open(file.path);
    r.execute('DROP TABLE auto_mode_servers');
    r.execute('DROP TABLE auto_modes');
    r.execute('PRAGMA user_version = 7');
    r.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.profiles).get()).single.id, 'p1');
    expect(await db.select(db.autoModes).get(), isEmpty);
    expect(await db.select(db.autoModeServers).get(), isEmpty);
    final idx = await db.customSelect("SELECT 1 FROM sqlite_master WHERE type='index' AND name='auto_modes_group'").get();
    expect(idx, isNotEmpty);
    final uniq = await db.customSelect("SELECT name FROM sqlite_master WHERE type='index' AND name IN ('auto_modes_chosen','auto_modes_name')").get();
    expect(uniq.length, 2);
  });

  test('an upgrade from version 8 keeps the modes and their subset servers, brings the indexes back, and takes the new strategies', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/c.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    // The tables as version 8 made them: the old CHECK, no TTL column.
    final r = raw.sqlite3.open(file.path);
    r.execute('DROP TABLE auto_mode_servers');
    r.execute('DROP TABLE auto_modes');
    r.execute("""CREATE TABLE auto_modes (
      id TEXT NOT NULL CHECK (length(id) BETWEEN 1 AND 32 AND id GLOB '[a-z0-9]*' AND id NOT GLOB '*[^a-z0-9_-]*') PRIMARY KEY,
      group_id TEXT NULL REFERENCES subscriptions (id) ON DELETE CASCADE,
      name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 64),
      builtin INTEGER NOT NULL DEFAULT 0 CHECK (builtin IN (0, 1)),
      chosen INTEGER NOT NULL DEFAULT 0 CHECK (chosen IN (0, 1)),
      strategy TEXT NOT NULL CHECK (strategy IN ('fastest','stable','first_alive','gaming')),
      active_count INTEGER NOT NULL DEFAULT 5 CHECK (active_count BETWEEN 1 AND 16),
      tolerance_ms INTEGER NOT NULL DEFAULT 30 CHECK (tolerance_ms BETWEEN 0 AND 5000),
      tolerance_pct INTEGER NOT NULL DEFAULT 20 CHECK (tolerance_pct BETWEEN 0 AND 100),
      min_stay_s INTEGER NOT NULL DEFAULT 60 CHECK (min_stay_s BETWEEN 0 AND 3600),
      interval_s INTEGER NOT NULL DEFAULT 0 CHECK (interval_s = 0 OR interval_s BETWEEN 30 AND 86400),
      jitter_weight INTEGER NOT NULL DEFAULT 2 CHECK (jitter_weight BETWEEN 0 AND 5),
      max_switches INTEGER NOT NULL DEFAULT 6 CHECK (max_switches BETWEEN 0 AND 30),
      has_subset INTEGER NOT NULL DEFAULT 0 CHECK (has_subset IN (0, 1)),
      position INTEGER NOT NULL)""");
    r.execute('CREATE TABLE auto_mode_servers (mode_id TEXT NOT NULL REFERENCES auto_modes (id) ON DELETE CASCADE, server_id TEXT NOT NULL REFERENCES servers (id) ON DELETE CASCADE, PRIMARY KEY (mode_id, server_id))');
    r.execute('CREATE INDEX auto_modes_group ON auto_modes (group_id)');
    r.execute("CREATE UNIQUE INDEX auto_modes_chosen ON auto_modes (ifnull(group_id, '')) WHERE chosen");
    r.execute("CREATE UNIQUE INDEX auto_modes_name ON auto_modes (ifnull(group_id, ''), lower(name))");
    r.execute("INSERT INTO servers (id, name, protocol, options, position) VALUES ('t1', 'S1', 'vless', '{}', 0)");
    r.execute("INSERT INTO auto_modes (id, name, strategy, has_subset, position, active_count) VALUES ('m1', 'Mine', 'stable', 1, 0, 3)");
    r.execute("INSERT INTO auto_mode_servers (mode_id, server_id) VALUES ('m1', 't1')");
    r.execute('PRAGMA user_version = 8');
    r.close();
    db = AppDatabase(NativeDatabase(file, setup: (d) => d.execute('PRAGMA foreign_keys = ON'))); // on from the start: a cascade would show
    addTearDown(db.close);
    final modes = await db.select(db.autoModes).get();
    expect(modes.single.id, 'm1');
    expect(modes.single.activeCount, 3);
    expect(modes.single.hasSubset, isTrue);
    expect(modes.single.stickyTtlS, 0);
    expect((await db.select(db.autoModeServers).get()).map((s) => s.serverId), ['t1'], reason: 'the rebuild must not cascade away the subset');
    final names = (await db.customSelect("SELECT name FROM sqlite_master WHERE type='index' AND tbl_name='auto_modes'").get()).map((x) => x.read<String>('name')).toSet();
    expect(names, containsAll(['auto_modes_group', 'auto_modes_chosen', 'auto_modes_name']));
    await db.into(db.autoModes).insert(AutoModesCompanion.insert(id: 'm2', name: 'RR', strategy: 'round_robin', position: 1));
    await expectLater(db.into(db.autoModes).insert(AutoModesCompanion.insert(id: 'm3', name: 'Hash', strategy: 'consistent_hash', position: 2)), throwsA(anything));
    await db.into(db.autoModes).insert(AutoModesCompanion.insert(id: 'm4', name: 'Sticky', strategy: 'sticky', stickyTtlS: const Value(300), position: 3));
    await expectLater(db.into(db.autoModes).insert(AutoModesCompanion.insert(id: 'm5', name: 'Bad', strategy: 'random', position: 4)), throwsA(anything));
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), AppDatabase.version);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('a development database from before the unique indexes, holding what they refuse, still opens', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/d.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    final r = raw.sqlite3.open(file.path);
    r.execute('DROP INDEX auto_modes_chosen');
    r.execute('DROP INDEX auto_modes_name');
    for (final id in ['m1', 'm2']) {
      r.execute("INSERT INTO auto_modes (id, name, strategy, chosen, position) VALUES ('$id', 'Same', 'stable', 1, 0)");
    }
    r.execute('PRAGMA user_version = 8');
    r.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final modes = await db.select(db.autoModes).get();
    expect(modes.length, 2);
    expect(modes.where((m) => m.chosen).length, 1);
    expect(modes.map((m) => m.name.toLowerCase()).toSet().length, 2);
  });

  test('an upgrade from version 9 turns hash modes into sticky and renews the built-in modes, keeping the choice', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/c.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    final r = raw.sqlite3.open(file.path);
    r.execute('DROP TABLE auto_mode_servers');
    r.execute('DROP TABLE auto_modes');
    r.execute("""CREATE TABLE auto_modes (
      id TEXT NOT NULL PRIMARY KEY, group_id TEXT NULL REFERENCES subscriptions (id) ON DELETE CASCADE,
      name TEXT NOT NULL, builtin INTEGER NOT NULL DEFAULT 0, chosen INTEGER NOT NULL DEFAULT 0,
      strategy TEXT NOT NULL CHECK (strategy IN ('fastest','stable','first_alive','gaming','round_robin','consistent_hash','sticky')),
      active_count INTEGER NOT NULL DEFAULT 5, tolerance_ms INTEGER NOT NULL DEFAULT 30, tolerance_pct INTEGER NOT NULL DEFAULT 20,
      min_stay_s INTEGER NOT NULL DEFAULT 60, interval_s INTEGER NOT NULL DEFAULT 0, jitter_weight INTEGER NOT NULL DEFAULT 2,
      max_switches INTEGER NOT NULL DEFAULT 6, sticky_ttl_s INTEGER NOT NULL DEFAULT 0, has_subset INTEGER NOT NULL DEFAULT 0, position INTEGER NOT NULL)""");
    r.execute('CREATE TABLE auto_mode_servers (mode_id TEXT NOT NULL REFERENCES auto_modes (id) ON DELETE CASCADE, server_id TEXT NOT NULL REFERENCES servers (id) ON DELETE CASCADE, PRIMARY KEY (mode_id, server_id))');
    var pos = 0;
    for (final (id, name, strat, chosen) in [('m1', 'Fastest', 'fastest', 0), ('m2', 'Stable', 'stable', 1), ('m3', 'Gaming', 'gaming', 0), ('m4', 'First alive', 'first_alive', 0)]) {
      r.execute("INSERT INTO auto_modes (id, name, builtin, chosen, strategy, position) VALUES ('$id', '$name', 1, $chosen, '$strat', ${pos++})");
    }
    r.execute("INSERT INTO auto_modes (id, name, strategy, position) VALUES ('m5', 'Hash', 'consistent_hash', $pos)");
    r.execute("INSERT INTO auto_modes (id, name, strategy, position) VALUES ('m6', 'Round Robin', 'round_robin', ${pos + 1})");
    r.execute("INSERT INTO servers (id, name, protocol, options, position) VALUES ('t1', 'S1', 'vless', '{}', 0)");
    r.execute("UPDATE auto_modes SET has_subset = 1 WHERE id = 'm6'");
    r.execute("INSERT INTO auto_mode_servers (mode_id, server_id) VALUES ('m6', 't1')");
    r.execute('PRAGMA user_version = 9');
    r.close();
    db = AppDatabase(NativeDatabase(file, setup: (d) => d.execute('PRAGMA foreign_keys = ON')));
    addTearDown(db.close);
    final modes = await (db.select(db.autoModes)..orderBy([(m) => OrderingTerm.asc(m.position)])).get();
    expect([for (final m in modes) m.strategy], ['sticky', 'round_robin', 'fastest', 'first_alive', 'gaming', 'speed', 'sticky', 'round_robin']);
    expect(modes.where((m) => m.chosen).map((m) => m.strategy), ['fastest'], reason: 'a chosen Stable moves to Fastest');
    expect(modes[6].name, 'Hash');
    expect(modes.last.name, 'Round Robin (custom)', reason: 'a custom name that a built-in needs is renamed');
    expect(modes.where((m) => m.builtin).length, 6);
    expect((await db.select(db.autoModeServers).get()).map((x) => x.serverId), ['t1'], reason: 'the rebuild must not cascade away the subset');
  });

  test('an upgrade from version 9 drops its default route (version 10 did), and version 12 gives every profile Proxy again', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    for (final (name, version, hasCols) in [('d.db', 9, true), ('e.db', 5, false)]) {
      final file = File('${dir.path}/$name');
      var db = AppDatabase(NativeDatabase(file));
      await db.select(db.profiles).get();
      await db.close();
      final r = raw.sqlite3.open(file.path);
      // That version's profiles: the old columns (a direct default route), or none at all.
      r.execute('CREATE TABLE old_profiles (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, position INTEGER NOT NULL)');
      r.execute('INSERT INTO old_profiles SELECT id, name, position FROM profiles');
      r.execute('DROP TABLE profiles');
      r.execute('ALTER TABLE old_profiles RENAME TO profiles');
      if (hasCols) {
        r.execute("ALTER TABLE profiles ADD COLUMN final_action TEXT NOT NULL DEFAULT 'tunnel'");
        r.execute("ALTER TABLE profiles ADD COLUMN final_server_id TEXT NOT NULL DEFAULT ''");
        r.execute("UPDATE profiles SET final_action = 'direct'");
      }
      r.execute('PRAGMA user_version = $version');
      r.close();
      db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final p = (await db.select(db.profiles).get()).single;
      expect([p.id, p.finalAction, p.finalServerId], ['p1', 'tunnel', null]);
    }
  });

  /// A database at version 10: today's tables with that version's column names, and the columns it had that are gone now.
  Future<File> v10(Directory dir, {void Function(raw.Database r)? also}) async {
    final file = File('${dir.path}/v10.db');
    final db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    final r = raw.sqlite3.open(file.path);
    for (final (table, old, now) in const [
      ('servers', 'via', 'via_server_id'),
      ('servers', 'server_override', 'remote_override'),
      ('servers', 'source_sha', 'source_hash'),
      ('rules', 'builder', 'spec'),
      ('rules', 'entries', 'entry_count'),
      ('auto_modes', 'group_id', 'subscription_id'),
    ]) {
      r.execute('ALTER TABLE "$table" RENAME COLUMN "$now" TO "$old"');
    }
    r.execute('ALTER TABLE servers ADD COLUMN origin_sha TEXT NULL');
    r.execute('ALTER TABLE servers ADD COLUMN country_at INTEGER NULL');
    r.execute("ALTER TABLE rules ADD COLUMN etag TEXT NOT NULL DEFAULT ''");
    r.execute("ALTER TABLE rules ADD COLUMN sha256 TEXT NOT NULL DEFAULT ''");
    r.execute("INSERT INTO subscriptions (id, name) VALUES ('s1', 'Sub')");
    r.execute("INSERT INTO servers (id, name, protocol, options, via, server_override, source_sha, origin_sha, subscription_id, position) VALUES ('t1', 'A', 'openvpn', 'x', NULL, 'remote a 1', 'h1', 'o', 's1', 0)");
    r.execute("INSERT INTO servers (id, name, protocol, options, via, position) VALUES ('t2', 'B', 'vless', '{}', 't1', 1)");
    r.execute("INSERT INTO rules (id, profile_id, name, source, action, builder, entries, etag, position) VALUES ('r1', 'p1', 'R', 'custom', 'direct', '{\"domain\":[\"a.b\"]}', 3, 'e', 0)");
    r.execute("INSERT INTO auto_modes (id, group_id, name, chosen, strategy, position) VALUES ('m1', 's1', 'Mine', 1, 'fastest', 0)");
    r.execute("INSERT INTO meta (key, value) VALUES ('credentials_moved', 1)");
    also?.call(r);
    r.execute('PRAGMA user_version = 10');
    r.close();
    return file;
  }

  test('an upgrade from version 10 renames the columns, keeps every value, and drops the unused ones', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final db = AppDatabase(NativeDatabase(await v10(dir), setup: (d) => d.execute('PRAGMA foreign_keys = ON')));
    addTearDown(db.close);
    final servers = await (db.select(db.servers)..orderBy([(s) => OrderingTerm.asc(s.position)])).get();
    expect([servers[0].remoteOverride, servers[0].sourceHash, servers[0].subscriptionId], ['remote a 1', 'h1', 's1']);
    expect(servers[1].viaServerId, 't1');
    final rule = (await db.select(db.rules).get()).where((r) => r.builtin == null).single;
    expect([rule.spec, rule.entryCount], ['{"domain":["a.b"]}', 3]);
    final mode = (await db.select(db.autoModes).get()).single;
    expect([mode.subscriptionId, mode.chosen], ['s1', true]);
    Future<Set<String>> cols(String t) async => {for (final c in await db.customSelect('PRAGMA table_info("$t")').get()) c.read<String>('name')};
    expect(await cols('servers'), isNot(anyOf(contains('origin_sha'), contains('country_at'), contains('via'))));
    expect(await cols('rules'), isNot(anyOf(contains('etag'), contains('sha256'), contains('builder'))));
    expect([for (final m in await db.select(db.meta).get()) m.key], ['ipv6_from_setting'], reason: 'the old record of the credentials move is gone');
    // The indexes followed the rename: a second chosen mode in the group is still refused.
    await expectLater(
      db.into(db.autoModes).insert(AutoModesCompanion.insert(id: 'm2', subscriptionId: const Value('s1'), name: 'Two', chosen: const Value(true), strategy: 'gaming', position: 1)),
      throwsA(anything),
    );
    expect((await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'), AppDatabase.version);
  });

  test('an upgrade to version 20 drops the kept speed and leak tests, also where there never were any, and nothing else', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/v19.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    for (final (from, had) in [(19, true), (14, true), (13, false)]) {
      final r = raw.sqlite3.open(file.path);
      if (had) {
        r.execute('CREATE TABLE test_runs (kind TEXT NOT NULL, at INTEGER NOT NULL, result TEXT NOT NULL, PRIMARY KEY (kind, at))');
        r.execute("INSERT INTO test_runs VALUES ('speed_test', 1, '{}')");
      }
      r.execute("INSERT OR REPLACE INTO servers (id, name, protocol, options, position) VALUES ('t1', 'A', 'vless', '{}', 0)");
      r.execute('PRAGMA user_version = $from');
      r.close();
      db = AppDatabase(NativeDatabase(file));
      expect((await db.select(db.servers).get()).single.name, 'A');
      expect((await db.select(db.profiles).get()).single.id, 'p1');
      expect(await db.customSelect("SELECT 1 FROM sqlite_master WHERE name = 'test_runs'").get(), isEmpty, reason: 'from $from');
      expect((await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'), AppDatabase.version);
      await db.close();
    }
  });

  test('an upgrade from version 15 adds the usage table, also over one a failed upgrade left', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/v15.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    for (final had in [false, true]) {
      final r = raw.sqlite3.open(file.path);
      if (!had) r.execute('DROP TABLE usage_rows');
      r.execute('PRAGMA user_version = 15');
      r.close();
      db = AppDatabase(NativeDatabase(file));
      expect(await db.select(db.usageRows).get(), hasLength(had ? 1 : 0));
      await db.into(db.usageRows).insertOnConflictUpdate(UsageRowsCompanion.insert(slot: 1, app: 'a', site: 'x.com', server: 's1', up: 1, down: 2));
      expect((await db.select(db.profiles).get()).single.id, 'p1');
      expect((await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'), AppDatabase.version);
      await db.close();
    }
  });

  test('an upgrade from version 16 gives the modes a country, any, and keeps them and their servers', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/v16.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    final r = raw.sqlite3.open(file.path);
    r.execute('ALTER TABLE auto_modes DROP COLUMN country');
    r.execute("INSERT INTO servers (id, name, protocol, options, position) VALUES ('t1', 'A', 'vless', '{}', 0)");
    r.execute("INSERT INTO auto_modes (id, name, chosen, strategy, has_subset, position) VALUES ('m1', 'Mine', 1, 'fastest', 1, 0)");
    r.execute("INSERT INTO auto_mode_servers (mode_id, server_id) VALUES ('m1', 't1')");
    r.execute('PRAGMA user_version = 16');
    r.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final m = (await db.select(db.autoModes).get()).single;
    expect((m.name, m.chosen, m.hasSubset, m.country), ('Mine', true, true, ''));
    expect((await db.select(db.autoModeServers).get()).single.serverId, 't1');
  });

  test('an upgrade from version 12 gives every group with built-in modes Highest Speed, and marks OpenConnect servers as signing in', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/v12.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    final r = raw.sqlite3.open(file.path);
    // Version 12's CHECK, which refuses the new strategy.
    final sql = r.select("SELECT sql FROM sqlite_master WHERE name = 'auto_modes'").single['sql'] as String;
    r.execute('DROP TABLE auto_modes');
    r.execute(sql.replaceFirst("'speed',", ''));
    r.execute("INSERT INTO subscriptions (id, name) VALUES ('s1', 'Sub'), ('s2', 'Bare')");
    r.execute("""INSERT INTO auto_modes (id, subscription_id, name, builtin, chosen, strategy, position) VALUES
      ('m1', NULL, 'Fastest', 1, 0, 'fastest', 0), ('m2', NULL, 'Gaming', 1, 0, 'gaming', 1), ('m3', NULL, 'highest speed', 0, 1, 'sticky', 2),
      ('m4', 's1', 'Fastest', 1, 1, 'fastest', 0), ('m5', 's1', 'Highest Speed', 0, 0, 'sticky', 1), ('m6', 's1', 'Highest Speed (custom)', 0, 0, 'sticky', 2),
      ('m7', 's2', 'Mine', 0, 0, 'fastest', 0)""");
    r.execute("""INSERT INTO servers (id, name, protocol, options, position) VALUES ('t1', 'A', 'vless', '{}', 0),
      ('t2', 'B', 'openconnect', '{"server":"a.b"}', 1), ('t3', 'C', 'openconnect', '{"tls":{"client_certificate":["x"]}}', 2)""");
    r.execute("INSERT INTO auto_mode_servers (mode_id, server_id) VALUES ('m3', 't1')");
    expect(() => r.execute("UPDATE auto_modes SET strategy = 'speed'"), throwsA(anything), reason: 'the old CHECK is in place');
    r.execute('PRAGMA user_version = 12');
    r.close();
    db = AppDatabase(NativeDatabase(file, setup: (d) => d.execute('PRAGMA foreign_keys = ON')));
    addTearDown(db.close);
    Future<List<String>> group(String? id) async => [
          for (final m in await (db.select(db.autoModes)..where((m) => id == null ? m.subscriptionId.isNull() : m.subscriptionId.equals(id))..orderBy([(m) => OrderingTerm.asc(m.position)])).get())
            '${m.name}${m.builtin ? '' : '*'}${m.chosen ? '!' : ''}'
        ];
    expect(await group(null), ['Fastest', 'Gaming', 'Highest Speed', 'highest speed (custom)*!']);
    expect(await group('s1'), ['Fastest!', 'Highest Speed*', 'Highest Speed (custom)*'], reason: 'both names are taken: the database still opens');
    expect(await group('s2'), ['Mine*'], reason: 'a group with no built-ins gets them when it needs them');
    expect((await db.select(db.autoModeServers).get()).single.modeId, 'm3');
    expect({for (final x in await db.select(db.servers).get()) x.id: x.needsAuth}, {'t1': false, 't2': true, 't3': false});
  });

  test('an upgrade that fails halfway leaves the database as it was, at its old version', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    // The last rename runs into a column that is already there: everything before it in the upgrade must be undone.
    final file = await v10(dir, also: (r) => r.execute('ALTER TABLE auto_modes ADD COLUMN subscription_id TEXT NULL'));
    final db = AppDatabase(NativeDatabase(file));
    await expectLater(db.select(db.servers).get(), throwsA(anything));
    await db.close();
    final r = raw.sqlite3.open(file.path);
    addTearDown(r.close);
    expect(r.select('PRAGMA user_version').single.values.single, 10);
    final cols = {for (final c in r.select('PRAGMA table_info("servers")')) c['name'] as String};
    expect(cols, containsAll(['via', 'server_override', 'origin_sha']));
    expect(r.select("SELECT via FROM servers WHERE id = 't2'").single['via'], 't1');
  });

  test('an upgrade from version 11 keeps how every rule routes: no action is off, the order is the one the service applied, the LAN stays direct', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/v11.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    // Version 11's rules and profiles: a description, no switch, no built-in rules, no default route.
    final r = raw.sqlite3.open(file.path);
    r.execute('DROP INDEX rules_builtin');
    r.execute('DELETE FROM rules');
    for (final c in ['enabled', 'builtin']) {
      r.execute('ALTER TABLE rules DROP COLUMN $c');
    }
    r.execute("ALTER TABLE rules ADD COLUMN description TEXT NOT NULL DEFAULT ''");
    r.execute('CREATE TABLE old_profiles (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, position INTEGER NOT NULL)');
    r.execute('INSERT INTO old_profiles SELECT id, name, position FROM profiles');
    r.execute('DROP TABLE profiles');
    r.execute('ALTER TABLE old_profiles RENAME TO profiles');
    for (final (id, name, action, pos) in const [
      ('r1', 'Tunnel first', 'tunnel', 0),
      ('r2', 'Bypass LAN', 'direct', 1), // named like a built-in: it is renamed
      ('r3', 'Off', 'none', 2),
      ('r4', 'Block late', 'block', 3),
    ]) {
      r.execute("INSERT INTO rules (id, profile_id, name, source, action, position, description) VALUES ('$id', 'p1', '$name', 'custom', '$action', $pos, 'd')");
    }
    r.execute('PRAGMA user_version = 11');
    r.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final rules = await (db.select(db.rules)..orderBy([(x) => OrderingTerm.asc(x.position)])).get();
    // Block IPv6 first (its state comes from the old setting, at the app upgrade), the built-ins, then block, direct, tunnel.
    expect([for (final x in rules) x.builtin ?? x.id], [
      'ipv6', 'threats', 'ads', 'lan', if (Platform.isMacOS) 'apps', if (Platform.isMacOS) 'apple', 'country', //
      'r4', 'r2', 'r1', 'r3',
    ]);
    expect({for (final x in rules) x.builtin ?? x.id: x.enabled}, {
      'ipv6': false, 'threats': true, 'lan': true, if (Platform.isMacOS) 'apps': false, if (Platform.isMacOS) 'apple': false, 'ads': false, 'country': false, //
      'r4': true, 'r2': true, 'r1': true, 'r3': false,
    }, reason: 'only the LAN rule, which the service always applied, and threat protection are on among the new ones');
    expect(rules.firstWhere((x) => x.id == 'r3').action, 'tunnel', reason: 'no action is a rule turned off');
    expect(rules.firstWhere((x) => x.id == 'r2').name, 'Bypass LAN (own)');
    expect((await db.select(db.profiles).getSingle()).finalAction, 'tunnel');
    final cols = await db.customSelect('PRAGMA table_info("rules")').get();
    expect(cols.map((c) => c.read<String>('name')), isNot(contains('description')));
    expect((await db.customSelect("SELECT 1 FROM meta WHERE key = 'ipv6_from_setting'").get()), hasLength(1));
  });

  test('a built-in rule a newer app has is added to every profile at the next start, after the built-in before it', () async {
    if (!BuiltinRule.apps.offered) return;
    final file = File('${Directory.systemTemp.createTempSync('sr').path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement("INSERT INTO rules (id, profile_id, name, source, action, position) VALUES ('mine', 'p1', 'Mine', 'custom', 'direct', 9)");
    await db.customStatement("DELETE FROM rules WHERE builtin = 'apps'"); // what an app before the rule existed has
    await db.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final rules = await (db.select(db.rules)..orderBy([(x) => OrderingTerm.asc(x.position)])).get();
    final order = [for (final x in rules) x.builtin ?? x.id];
    expect(order.indexOf('apps'), order.indexOf('lan') + 1);
    expect(order.last, 'mine');
    expect(rules.firstWhere((x) => x.builtin == 'apps').enabled, isFalse);
  });

  test('version 18 adds threat protection, on, after the rules ahead of the built-in ones', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/t.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get();
    await db.close();
    // What version 17 left: no such rule or table, the ads rule by its old name, and the person's own rules, some with the names now taken.
    final r = raw.sqlite3.open(file.path);
    r.execute('DROP TABLE threat_rows');
    r.execute("DELETE FROM rules WHERE builtin = 'threats'");
    r.execute("UPDATE rules SET name = 'Ads and malware', enabled = 1 WHERE builtin = 'ads'");
    r.execute('UPDATE rules SET position = position + 10');
    r.execute("UPDATE rules SET position = 0 WHERE builtin = 'ipv6'");
    for (final (id, name, pos) in const [
      ('own1', 'Mine', 1),
      ('own2', 'Threat protection', 50), ('own3', 'threat protection (OWN)', 51), //
      ('own4', 'Block ads and trackers', 52), ('own5', 'Block ads and trackers (own)', 53),
    ]) {
      r.execute("INSERT INTO rules (id, profile_id, name, source, action, position) VALUES ('$id', 'p1', '$name', 'custom', 'direct', $pos)");
    }
    r.execute('PRAGMA user_version = 17');
    r.close();
    for (var i = 0; i < 2; i++) {
      db = AppDatabase(NativeDatabase(file));
      final rules = await (db.select(db.rules)..orderBy([(x) => OrderingTerm.asc(x.position)])).get();
      expect([for (final x in rules) x.builtin ?? x.id].take(4), ['ipv6', 'own1', 'threats', 'ads'], reason: "the person's own rule ahead of the built-in ones stays an exception");
      final byId = {for (final x in rules) x.builtin ?? x.id: x};
      expect(byId['threats']!.enabled, isTrue);
      expect(byId['ads']!.name, BuiltinRule.ads.storedName);
      expect(byId['ads']!.enabled, isTrue);
      expect([byId['own2']!.name, byId['own4']!.name], ['Threat protection (own 2)', 'Block ads and trackers (own 2)']);
      expect(await db.select(db.threatRows).get(), isEmpty);
      await db.close();
    }
  });

  // Versions 17 and 18: without and with threat protection.
  for (final version in [17, 18]) {
    for (final (what, order, want) in [
      ('moves up past the direct ones', ['mine', 'lan', 'apple', 'ads', 'country'], ['mine', 'threats', 'ads', 'lan', if (Platform.isMacOS) 'apple', 'country']),
      ("stays under one of the person's own", ['lan', 'mine', 'ads', 'country'], ['threats', 'lan', 'mine', 'ads', 'country']),
      ('stays after the country rule, where it was dragged', ['lan', 'country', 'ads'], ['threats', 'lan', 'country', 'ads']),
    ]) {
      test('from version $version the ads rule $what, keeping its state', () async {
        final dir = Directory.systemTemp.createTempSync('mig');
        addTearDown(() => dir.deleteSync(recursive: true));
        final file = File('${dir.path}/t.db');
        var db = AppDatabase(NativeDatabase(file));
        await db.select(db.profiles).get();
        await db.close();
        final r = raw.sqlite3.open(file.path);
        r.execute("INSERT INTO rules (id, profile_id, name, source, action, position) VALUES ('mine', 'p1', 'Mine', 'custom', 'direct', 9)");
        if (version == 17) r.execute("DELETE FROM rules WHERE builtin = 'threats'");
        r.execute("UPDATE rules SET enabled = 1 WHERE builtin = 'ads'");
        r.execute('UPDATE rules SET position = 90');
        for (final (i, k) in ['ipv6', if (version == 18 && order.first != 'mine') 'threats', for (final k in order) ...[k, if (version == 18 && k == 'mine' && order.first == k) 'threats']].indexed) {
          r.execute("UPDATE rules SET position = $i WHERE ifnull(builtin, id) = '$k'");
        }
        // What a development build of 18 had.
        for (final c in ['network', 'protocol', 'address']) {
          r.execute('ALTER TABLE threat_rows DROP COLUMN $c');
        }
        r.execute("INSERT INTO threat_rows (id, app, site, port, attempts, first, last) VALUES ('t', '/x', 'bad.example', 443, 1, 1, 2)");
        r.execute('PRAGMA user_version = $version');
        r.close();
        db = AppDatabase(NativeDatabase(file));
        addTearDown(db.close);
        expect((await db.select(db.threatRows).getSingle()).network, '');
        final rules = await (db.select(db.rules)..orderBy([(x) => OrderingTerm.asc(x.position)])).get();
        expect(rules.first.builtin, 'ipv6');
        expect([for (final x in rules) if (want.contains(x.builtin ?? x.id)) x.builtin ?? x.id], want);
        expect(rules.firstWhere((x) => x.builtin == 'ads').enabled, isTrue);
      });
    }
  }

  test('the encrypted DNS rule of development builds is removed at the start, and no other, a newer version\'s included', () async {
    final file = File('${Directory.systemTemp.createTempSync('sr').path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    final before = [for (final x in await db.select(db.rules).get()) x.id];
    await db.customStatement("INSERT INTO rules (id, profile_id, name, source, action, position) VALUES ('mine', 'p1', 'Mine', 'custom', 'direct', 9)");
    await db.customStatement("INSERT INTO rules (id, profile_id, name, source, builtin, action, position) VALUES ('p1-dns', 'p1', 'Encrypted DNS', 'builtin', 'dns', 'block', 4)");
    await db.customStatement("INSERT INTO rules (id, profile_id, name, source, builtin, action, position) VALUES ('p1-later', 'p1', 'Later', 'builtin', 'later', 'block', 5)");
    await db.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect({for (final x in await db.select(db.rules).get()) x.id}, {...before, 'mine', 'p1-later'});
  });
}
