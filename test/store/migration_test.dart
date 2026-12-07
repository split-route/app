import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:splitroute/store/database.dart';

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
    r.dispose();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final profiles = await db.select(db.profiles).get();
    expect(profiles.single.id, 'p1');
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 10);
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
    expect(version.read<int>('user_version'), 10);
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
    expect([for (final m in modes) m.strategy], ['sticky', 'round_robin', 'fastest', 'first_alive', 'gaming', 'sticky', 'round_robin']);
    expect(modes.where((m) => m.chosen).map((m) => m.strategy), ['fastest'], reason: 'a chosen Stable moves to Fastest');
    expect(modes[5].name, 'Hash');
    expect(modes.last.name, 'Round Robin (custom)', reason: 'a custom name that a built-in needs is renamed');
    expect(modes.where((m) => m.builtin).length, 5);
    expect((await db.select(db.autoModeServers).get()).map((x) => x.serverId), ['t1'], reason: 'the rebuild must not cascade away the subset');
  });

  test('an upgrade from version 9 drops the default route columns and keeps the profiles, and one from before they existed still opens', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    for (final (name, version, hasCols) in [('d.db', 9, true), ('e.db', 5, false)]) {
      final file = File('${dir.path}/$name');
      var db = AppDatabase(NativeDatabase(file));
      await db.select(db.profiles).get();
      await db.close();
      final r = raw.sqlite3.open(file.path);
      if (hasCols) {
        r.execute("ALTER TABLE profiles ADD COLUMN final_action TEXT NOT NULL DEFAULT 'tunnel'");
        r.execute("ALTER TABLE profiles ADD COLUMN final_server_id TEXT NOT NULL DEFAULT ''");
        r.execute("UPDATE profiles SET final_action = 'direct'");
      }
      r.execute('PRAGMA user_version = $version');
      r.close();
      db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      expect((await db.select(db.profiles).get()).single.id, 'p1');
      final cols = await db.customSelect('PRAGMA table_info("profiles")').get();
      expect(cols.map((c) => c.read<String>('name')), isNot(contains('final_action')));
      expect(cols.map((c) => c.read<String>('name')), isNot(contains('final_server_id')));
    }
  });
}
