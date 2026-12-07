import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/platform.dart';
import '../domain/names.dart';

part 'database.g.dart';

/// A subscription: a group of servers that one address provides. The address carries the user's token, so it is not here
/// (see `Secrets`); only what the UI shows is.
class Subscriptions extends Table {
  TextColumn get id => text()();

  /// Unique ignoring case, like the service's own check: a snapshot with two servers of one name is refused whole.
  TextColumn get name => text().customConstraint(
    'NOT NULL COLLATE NOCASE UNIQUE CHECK (length(name) BETWEEN 1 AND 64)',
  )();
  TextColumn get lastError => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get usedBytes => integer().nullable()();
  IntColumn get totalBytes => integer().nullable()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  TextColumn get userAgent => text().withDefault(const Constant(''))();
  IntColumn get maxServers => integer().withDefault(const Constant(0))();
  TextColumn get includeFilter => text().withDefault(const Constant(''))();
  TextColumn get excludeFilter => text().withDefault(const Constant(''))();

  /// Forced on every server at each update, where its protocol has the setting: '' leaves the provider's, 'on' or 'off' sets it.
  TextColumn get udpRelay => text().withDefault(const Constant(''))();
  TextColumn get allowInsecure => text().withDefault(const Constant(''))();
  TextColumn get tcpFastOpen => text().withDefault(const Constant(''))();

  /// The provider's page and support links from the response headers (http or https only); '' when it sent none.
  TextColumn get webPageUrl => text().withDefault(const Constant(''))();
  TextColumn get supportUrl => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {id};
}

/// A server, as the core calls it a tunnel. `id` is what the service sees (`t12`): never reused, it becomes a tag and a file
/// name there. `options` is the sing-box options JSON (or the OpenVPN profile text for `protocol == 'openvpn'`): it holds keys
/// and passwords, so the database file is created 0600.
class Servers extends Table {
  /// `t<counter>` from [Meta]: the service turns it into a tag and a file name, and never expects one to come back.
  TextColumn get id => text().customConstraint(
    "NOT NULL CHECK (length(id) BETWEEN 1 AND 32 AND id GLOB '[a-z0-9]*' AND id NOT GLOB '*[^a-z0-9_-]*')",
  )();

  /// Unique ignoring case: the core refuses a snapshot with two servers of one name, and a subscription often has duplicates.
  TextColumn get name => text().customConstraint(
    'NOT NULL COLLATE NOCASE UNIQUE CHECK (length(name) BETWEEN 1 AND 64)',
  )();
  TextColumn get protocol => text().withLength(min: 1, max: 32)();
  TextColumn get options => text()();
  BoolColumn get needsAuth => boolean().withDefault(const Constant(false))();
  BoolColumn get keyEncrypted => boolean().withDefault(const Constant(false))();
  TextColumn get subscriptionId => text().nullable().references(
    Subscriptions,
    #id,
    onDelete: KeyAction.restrict,
  )();

  /// The server this one connects through (a chain).
  TextColumn get via => text().nullable()();

  /// OpenVPN: replaces the profile's remote lines.
  TextColumn get serverOverride => text().withDefault(const Constant(''))();

  /// The two-letter country of its address, `XC` for a CDN, '' for unknown.
  TextColumn get country => text().withDefault(const Constant(''))();
  DateTimeColumn get countryAt => dateTime().nullable()();

  /// The provider's own hash of the options, kept when the user edits a subscription's server.
  TextColumn get originSha => text().nullable()();
  TextColumn get sourceSha => text().withDefault(const Constant(''))();
  TextColumn get warning => text().withDefault(const Constant(''))();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Counters that never go back (server ids are never reused).
class Meta extends Table {
  TextColumn get key => text()();
  IntColumn get value => integer()();
  @override
  Set<Column> get primaryKey => {key};
}

class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

/// A routing rule, which the service and the core call a list. Its entries are not rows: a custom rule is a `RuleSpec` JSON
/// in `builder`, anything downloaded or imported is a file the app keeps (`ListFiles`), because an import can hold hundreds of
/// thousands of lines.
class Rules extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 64)();

  /// A line under the name; the person's own, or the catalog's.
  TextColumn get description => text().withDefault(const Constant(''))();

  /// release | custom | import | ruleset | file
  TextColumn get source => text()();

  /// none | direct | block | tunnel
  TextColumn get action => text()();

  /// action == tunnel only: null is the active server.
  TextColumn get serverId => text().nullable().references(
    Servers,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get builder => text().nullable()();
  TextColumn get url => text().nullable()();
  IntColumn get refreshHours => integer().withDefault(const Constant(0))();
  TextColumn get etag => text().withDefault(const Constant(''))();
  TextColumn get sha256 => text().withDefault(const Constant(''))();
  DateTimeColumn get fetchedAt => dateTime().nullable()();
  DateTimeColumn get checkedAt => dateTime().nullable()();
  TextColumn get lastError => text().withDefault(const Constant(''))();
  IntColumn get entries => integer().withDefault(const Constant(0))();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {profileId, name},
  ];
}

/// What the engine carried in one 5-minute slot, as the service reports it. Merged by taking the larger value, so a slot that
/// was still filling and is sent again never counts twice.
class TrafficBuckets extends Table {
  IntColumn get bucket => integer()();
  IntColumn get directDown => integer()();
  IntColumn get directUp => integer()();
  IntColumn get proxyDown => integer()();
  IntColumn get proxyUp => integer()();
  IntColumn get peakDown => integer()();
  IntColumn get peakUp => integer()();
  @override
  Set<Column> get primaryKey => {bucket};
}

/// A way auto select works on one group of servers (a subscription, or null: the servers with none). The built-in ones are rows too
/// (made when a group first needs them, `builtin`), so the person's choice among them is stored the same way; they are read-only in
/// the UI. `chosen` marks the mode the group's Auto row uses; at most one per group (the repository keeps it so).
class AutoModes extends Table {
  TextColumn get id => text().customConstraint("NOT NULL CHECK (length(id) BETWEEN 1 AND 32 AND id GLOB '[a-z0-9]*' AND id NOT GLOB '*[^a-z0-9_-]*')")();
  TextColumn get groupId => text().nullable().references(Subscriptions, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  BoolColumn get builtin => boolean().withDefault(const Constant(false))();
  BoolColumn get chosen => boolean().withDefault(const Constant(false))();

  /// fastest | stable | first_alive | gaming, or per connection: round_robin | sticky (the core's `AutoSpec.strategy`).
  TextColumn get strategy => text().customConstraint("NOT NULL CHECK (strategy IN ('fastest','stable','first_alive','gaming','round_robin','sticky'))")();

  /// The core's `AutoSpec` numbers; 0 where the core has a default (interval: the strategy's own).
  IntColumn get activeCount => integer().customConstraint('NOT NULL DEFAULT 5 CHECK (active_count BETWEEN 1 AND 16)')();
  IntColumn get toleranceMs => integer().customConstraint('NOT NULL DEFAULT 30 CHECK (tolerance_ms BETWEEN 0 AND 5000)')();
  IntColumn get tolerancePct => integer().customConstraint('NOT NULL DEFAULT 20 CHECK (tolerance_pct BETWEEN 0 AND 100)')();
  IntColumn get minStayS => integer().customConstraint('NOT NULL DEFAULT 60 CHECK (min_stay_s BETWEEN 0 AND 3600)')();
  IntColumn get intervalS => integer().customConstraint('NOT NULL DEFAULT 0 CHECK (interval_s = 0 OR interval_s BETWEEN 30 AND 86400)')();
  IntColumn get jitterWeight => integer().customConstraint('NOT NULL DEFAULT 2 CHECK (jitter_weight BETWEEN 0 AND 5)')();
  IntColumn get maxSwitches => integer().customConstraint('NOT NULL DEFAULT 6 CHECK (max_switches BETWEEN 0 AND 30)')();

  /// sticky: seconds a site keeps its server without being used again; 0 is the core's ten minutes.
  IntColumn get stickyTtlS => integer().customConstraint('NOT NULL DEFAULT 0 CHECK (sticky_ttl_s BETWEEN 0 AND 86400)')();

  /// True: only the servers in [AutoModeServers] are members. Kept apart from those rows, which a subscription's refresh can delete:
  /// a subset that lost every server must not read as "the whole group".
  BoolColumn get hasSubset => boolean().withDefault(const Constant(false))();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

/// The servers of a mode that has a subset.
class AutoModeServers extends Table {
  TextColumn get modeId => text().references(AutoModes, #id, onDelete: KeyAction.cascade)();
  TextColumn get serverId => text().references(Servers, #id, onDelete: KeyAction.cascade)();
  @override
  Set<Column> get primaryKey => {modeId, serverId};
}

@DriftDatabase(
  tables: [Subscriptions, Servers, Profiles, Rules, TrafficBuckets, Meta, AutoModes, AutoModeServers],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// The database in the app's support directory, created 0600: it holds servers' keys and passwords.
  static Future<AppDatabase> open() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'splitroute.db'));
    if (!file.existsSync()) {
      await file.create(recursive: true);
      // Android's app directory is private to the app already.
      if (isDesktop && !isWindows) await Process.run('chmod', ['600', file.path]);
    }
    return AppDatabase(NativeDatabase.createInBackground(file));
  }

  /// The rules the code also keeps, as the schema's own (a NULL group is the servers with no subscription, so it is read as ''):
  /// one chosen mode per group, a name once per group.
  Future<void> _autoModeIndexes() async {
    // A development database made before these indexes may hold what they refuse; make it fit first, so opening never fails on it.
    await customStatement("UPDATE auto_modes SET chosen = 0 WHERE chosen = 1 AND rowid NOT IN (SELECT MIN(rowid) FROM auto_modes WHERE chosen = 1 GROUP BY ifnull(group_id, ''))");
    await customStatement("UPDATE auto_modes SET name = substr(name, 1, 50) || ' ' || rowid WHERE rowid NOT IN (SELECT MIN(rowid) FROM auto_modes GROUP BY ifnull(group_id, ''), lower(name))");
    await customStatement('CREATE INDEX IF NOT EXISTS auto_modes_group ON auto_modes (group_id)');
    await customStatement("CREATE UNIQUE INDEX IF NOT EXISTS auto_modes_chosen ON auto_modes (ifnull(group_id, '')) WHERE chosen");
    await customStatement("CREATE UNIQUE INDEX IF NOT EXISTS auto_modes_name ON auto_modes (ifnull(group_id, ''), lower(name))");
  }

  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _autoModeIndexes();
      await into(profiles).insert(
        ProfilesCompanion.insert(id: 'p1', name: 'Default', position: 0),
      );
    },
    // A newer schema than the app knows is refused by drift itself; a migration is a new `from` branch here, never an edit.
    onUpgrade: (m, from, to) async {
      // A column an earlier development build already added (it ran an upgrade that failed after it, so the version never moved) is
      // not added again: that would stop the database from opening at all.
      Future<void> add(TableInfo<Table, dynamic> table, GeneratedColumn<Object> column) async {
        final cols = await customSelect('PRAGMA table_info("${table.actualTableName}")').get();
        if (!cols.any((r) => r.read<String>('name') == column.name)) await m.addColumn(table, column);
      }

      if (from < 2) await add(rules, rules.description);
      if (from < 4) {
        await add(subscriptions, subscriptions.udpRelay);
        await add(subscriptions, subscriptions.allowInsecure);
        await add(subscriptions, subscriptions.tcpFastOpen);
      }
      if (from < 7) {
        await add(subscriptions, subscriptions.webPageUrl);
        await add(subscriptions, subscriptions.supportUrl);
      }
      if (from < 5) {
        // The per-server DNS choice became one setting (Prefer server DNS); an earlier build of this version added the column.
        final cols = await customSelect('PRAGMA table_info("servers")').get();
        if (cols.any((r) => r.read<String>('name') == 'no_server_dns')) {
          await customStatement('ALTER TABLE "servers" DROP COLUMN "no_server_dns"');
        }
      }
      if (from < 8) {
        // Auto select's modes: two new tables (guarded: a development build may have made them before the version moved).
        Future<bool> has(String t) async => (await customSelect("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?", variables: [Variable<String>(t)]).get()).isNotEmpty;
        if (!await has('auto_modes')) await m.createTable(autoModes);
        if (!await has('auto_mode_servers')) await m.createTable(autoModeServers);
        await _autoModeIndexes();
      }
      if (from < 9) {
        // The per-connection strategies: the CHECK on `strategy` has to change, which SQLite only does by rebuilding the table, and a
        // TTL column joins. Rows are copied by name; the subset rows (a foreign key to it) must survive the rebuild. Drift carries the
        // indexes over; they are made again only where an older build never had them.
        await m.alterTable(TableMigration(autoModes, columnTransformer: {autoModes.stickyTtlS: const Constant<int>(0)}));
        await _autoModeIndexes();
      }
      if (from < 10) {
        // The default route is gone (traffic no rule matches always goes through the proxy): its two profile columns go. Guarded: a
        // database from before version 6 never had them.
        final profileCols = await customSelect('PRAGMA table_info("profiles")').get();
        for (final col in ['final_action', 'final_server_id']) {
          if (profileCols.any((r) => r.read<String>('name') == col)) await customStatement('ALTER TABLE "profiles" DROP COLUMN "$col"');
        }
        // The hash strategy is gone (sticky starts from the same hash): its modes become sticky, then the CHECK is rebuilt without it.
        await customStatement("UPDATE auto_modes SET strategy = 'sticky' WHERE strategy = 'consistent_hash'");
        await m.alterTable(TableMigration(autoModes));
        await _autoModeIndexes();
        // The built-in modes now are Auto Balanced (sticky), Round Robin, Fastest, Failover, Gaming: a group that has its built-ins gets
        // the two new ones and loses Stable. Its choice stays, except a chosen Stable, which moves to Fastest. Custom modes keep their
        // order after the built-ins. The choice among a group's modes is unchanged otherwise.
        await customStatement('UPDATE auto_modes SET position = position + 1 WHERE builtin = 0');
        // A custom mode already named like a new built-in (names are unique per group) is renamed, or the built-in could not be made.
        await customStatement("""
          UPDATE auto_modes SET name = substr(name, 1, 50) || ' (custom)'
          WHERE builtin = 0 AND lower(name) IN ('auto balanced', 'round robin')
            AND EXISTS (SELECT 1 FROM auto_modes b WHERE b.builtin = 1 AND b.group_id IS auto_modes.group_id)
        """);
        await customStatement("""
          INSERT INTO auto_modes (id, group_id, name, builtin, chosen, strategy, position)
          SELECT 'm' || lower(hex(randomblob(8))), g.group_id, n.name, 1, 0, n.strategy, 0
          FROM (SELECT DISTINCT group_id FROM auto_modes WHERE builtin = 1) g
          CROSS JOIN (SELECT 'sticky' AS strategy, 'Auto Balanced' AS name UNION ALL SELECT 'round_robin', 'Round Robin') n
        """);
        // At most one chosen mode per group (a unique index): the chosen Stable is marked (position -1) and unchosen first.
        await customStatement("UPDATE auto_modes SET chosen = 0, position = -1 WHERE builtin = 1 AND strategy = 'stable' AND chosen = 1");
        await customStatement("""
          UPDATE auto_modes SET chosen = 1 WHERE builtin = 1 AND strategy = 'fastest'
            AND EXISTS (SELECT 1 FROM auto_modes s WHERE s.position = -1 AND s.group_id IS auto_modes.group_id)
        """);
        await customStatement("DELETE FROM auto_modes WHERE builtin = 1 AND strategy = 'stable'");
        await customStatement("""
          UPDATE auto_modes SET position = CASE strategy WHEN 'sticky' THEN 0 WHEN 'round_robin' THEN 1 WHEN 'fastest' THEN 2 WHEN 'first_alive' THEN 3 ELSE 4 END
          WHERE builtin = 1
        """);
      }
      if (from < 3) {
        // Names are counted in bytes by the service: one too long for it makes it refuse the whole snapshot. Cut the rows already stored.
        for (final r in await select(servers).get()) {
          if (nameBytes(r.name) > maxNameBytes)
            await (update(servers)..where((t) => t.id.equals(r.id))).write(
              ServersCompanion(name: Value('${capName(r.name, 56)} ${r.id}')),
            );
        }
        for (final r in await select(rules).get()) {
          if (nameBytes(r.name) > maxNameBytes)
            await (update(rules)..where((t) => t.id.equals(r.id))).write(
              RulesCompanion(name: Value('${capName(r.name, 56)} ${r.id}')),
            );
        }
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
