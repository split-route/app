import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../core/platform.dart';
import '../domain/builtin_rules.dart';
import '../domain/names.dart';
import '../domain/releases.dart' show describeRelease;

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
  /// `t<counter>` from [Meta] (WARP's is `warp`): the service turns it into a tag and a file name, and never expects one to come back.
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

  /// The server this one connects through (a chain). Not a foreign key: removing a server checks it itself, and a subscription's
  /// refresh must not be refused for it.
  TextColumn get viaServerId => text().nullable()();

  /// OpenVPN: replaces the profile's remote lines.
  TextColumn get remoteOverride => text().withDefault(const Constant(''))();

  /// The two-letter country of its address, `XC` for a CDN, '' for unknown.
  TextColumn get country => text().withDefault(const Constant(''))();

  /// A subscription's server: the keyed hash of the options as the provider last sent them (`Secrets.hashOptions`), so a refresh
  /// tells a changed server from an unchanged one without keeping the credentials here. '' for a server of the person's own.
  TextColumn get sourceHash => text().withDefault(const Constant(''))();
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

  /// Where traffic no rule matches goes: direct | block | tunnel (the active server, or [finalServerId]).
  TextColumn get finalAction => text().withDefault(const Constant('tunnel'))();
  TextColumn get finalServerId => text().nullable().references(Servers, #id, onDelete: KeyAction.setNull)();
  @override
  Set<Column> get primaryKey => {id};
}

/// A routing rule, which the service and the core call a list. Its entries are not rows: a custom rule is a `RuleSpec` JSON
/// in `spec`, anything downloaded or imported is a file the app keeps (`ListFiles`), because an import can hold hundreds of
/// thousands of lines.
class Rules extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 64)();

  /// release | custom | import | ruleset | file | builtin
  TextColumn get source => text()();

  /// direct | block | tunnel
  TextColumn get action => text()();

  /// Off: kept, and never sent to the service.
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  /// source == builtin: which one (`BuiltinRule`), one of each per profile.
  TextColumn get builtin => text().nullable()();

  /// action == tunnel only: null is the active server.
  TextColumn get serverId => text().nullable().references(
    Servers,
    #id,
    onDelete: KeyAction.restrict,
  )();
  /// source == custom: the rule's `RuleSpec` JSON.
  TextColumn get spec => text().nullable()();

  /// What is downloaded: an import's address; a release list's name; a built-in's release lists, space-separated; a custom rule's
  /// rule-set addresses, one per line.
  TextColumn get url => text().nullable()();
  IntColumn get refreshHours => integer().withDefault(const Constant(0))();
  DateTimeColumn get fetchedAt => dateTime().nullable()();
  DateTimeColumn get checkedAt => dateTime().nullable()();
  TextColumn get lastError => text().withDefault(const Constant(''))();

  /// The lines of its list file, as last counted.
  IntColumn get entryCount => integer().withDefault(const Constant(0))();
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

/// What one app exchanged with one site through one server in a half-hour slot, only while the person has it recorded. Days that are over
/// are one slot, at their noon.
class UsageRows extends Table {
  /// Seconds since 1970 divided by 1800.
  IntColumn get slot => integer()();

  /// The bundle's path on macOS, the package on Android; empty when unknown.
  TextColumn get app => text()();

  /// The main domain; empty when only the address was known, `*` for sites the service folded together.
  TextColumn get site => text()();

  /// A server's id, or `:direct` or `:auto` (no server's id has a colon).
  TextColumn get server => text()();
  IntColumn get up => integer()();
  IntColumn get down => integer()();
  @override
  Set<Column> get primaryKey => {slot, app, site, server};
  @override
  bool get withoutRowId => true;
}

/// A request that the threat protection rule refused, as the service reports it: one app's to one site. Merged by the service's id, so one
/// that is reported again never counts twice. They say which sites were asked for: kept [Repository.threatDays] days, and never in a backup.
class ThreatRows extends Table {
  /// The service's, new for every run of its engine.
  TextColumn get id => text()();

  /// The program's path, the package on Android; empty when unknown.
  TextColumn get app => text()();

  /// The name asked for, or the address when only that is known.
  TextColumn get site => text()();
  IntColumn get port => integer()();

  /// tcp, udp or icmp (a ping), and what the traffic was read as (tls, http, quic, ...), empty when it was not.
  TextColumn get network => text().withDefault(const Constant(''))();
  TextColumn get protocol => text().withDefault(const Constant(''))();

  /// Empty when only the name is known.
  TextColumn get address => text().withDefault(const Constant(''))();
  IntColumn get attempts => integer()();

  /// In milliseconds since 1970, as is [last].
  IntColumn get first => integer()();
  IntColumn get last => integer()();

  /// When the person was told of it; 0: not.
  IntColumn get told => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
}

/// A finished speed or leak test, as JSON (`SpeedRun`, `LeakState`). The person's own address is
/// masked in it.
class TestRuns extends Table {
  /// speed_test | leak_test
  TextColumn get kind => text()();

  /// When it finished, in milliseconds.
  IntColumn get at => integer()();
  TextColumn get result => text()();
  @override
  Set<Column> get primaryKey => {kind, at};
}

/// A way auto select works on one group of servers (a subscription, or null: the servers with none). The built-in ones are rows too
/// (made when a group first needs them, `builtin`), so the person's choice among them is stored the same way; they are read-only in
/// the UI. `chosen` marks the mode the group's Auto row uses; at most one per group (the repository keeps it so).
class AutoModes extends Table {
  TextColumn get id => text().customConstraint("NOT NULL CHECK (length(id) BETWEEN 1 AND 32 AND id GLOB '[a-z0-9]*' AND id NOT GLOB '*[^a-z0-9_-]*')")();
  /// The group: a subscription, or null for the servers with none.
  TextColumn get subscriptionId => text().nullable().references(Subscriptions, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  BoolColumn get builtin => boolean().withDefault(const Constant(false))();
  BoolColumn get chosen => boolean().withDefault(const Constant(false))();

  /// fastest | stable | first_alive | gaming | speed, or per connection: round_robin | sticky (the core's `AutoSpec.strategy`).
  TextColumn get strategy => text().customConstraint("NOT NULL CHECK (strategy IN ('fastest','stable','first_alive','gaming','speed','round_robin','sticky'))")();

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

  /// A two-letter code: only the group's servers that have this [Servers.country] now are members. '' is any.
  TextColumn get country => text().withDefault(const Constant(''))();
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
  tables: [Subscriptions, Servers, Profiles, Rules, TrafficBuckets, Meta, AutoModes, AutoModeServers, TestRuns, UsageRows, ThreatRows],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);
  static const version = 19;

  /// The database in [file], created 0600: it holds what a server needs that is not a secret (its keys and passwords are in
  /// `Secrets`), and the person's rules. Opening is lazy: the first query opens it and runs any migration ([AppUpgrader] does that
  /// behind the upgrade page).
  static Future<AppDatabase> open(File file) async {
    if (!file.existsSync()) {
      await file.create(recursive: true);
      // Android's app directory is private to the app already.
      if (isDesktop && !isWindows) await Process.run('chmod', ['600', file.path]);
    }
    return AppDatabase(NativeDatabase.createInBackground(file));
  }

  @override
  int get schemaVersion => version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _autoModeIndexes();
      await _builtinIndex();
      await into(profiles).insert(ProfilesCompanion.insert(id: 'p1', name: 'Default', position: 0));
      await addBuiltinRules('p1');
    },
    // A newer schema than the app knows is refused by drift itself; a migration is a new `from` branch in [_upgrade], never an edit.
    //
    // Drift does not wrap an upgrade in a transaction: an app ended halfway would leave a database it can neither open as the old version
    // nor as the new one. The whole upgrade is one transaction, the version included (`user_version` is part of it), so it either happens
    // or did not. Foreign keys are off throughout (a table rebuild drops the old table, which would cascade; they can not be switched
    // inside a transaction) and checked before the commit; `beforeOpen` turns them on.
    onUpgrade: (m, from, to) async {
      await customStatement('PRAGMA foreign_keys = OFF');
      await transaction(() async {
        Future<int> broken() async => (await customSelect('PRAGMA foreign_key_check').get()).length;
        // Only what the upgrade itself broke stops it: a row that already pointed at nothing must not keep the app from opening forever.
        final before = await broken();
        await _upgrade(m, from);
        if (await broken() > before) throw StateError('the upgrade from version $from left rows whose foreign key points at nothing');
        await customStatement('PRAGMA user_version = $to');
      });
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // A built-in rule a newer app has (or one this system now offers) is added to every profile; a no-op once they have them all.
      await transaction(() async {
        // Only development builds had this one. Any other the app does not know is a newer version's, kept for when the person is back on it.
        await (delete(rules)..where((r) => r.builtin.equals('dns'))).go();
        for (final p in await select(profiles).get()) {
          await addBuiltinRules(p.id, fresh: false);
        }
      });
    },
  );

  Future<bool> _hasTable(String table) async =>
      (await customSelect("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?", variables: [Variable<String>(table)]).get())
          .isNotEmpty;

  Future<bool> _hasColumn(String table, String column) async =>
      (await customSelect('PRAGMA table_info("$table")').get()).any((r) => r.read<String>('name') == column);

  /// The rules the code also keeps, as the schema's own (a NULL group is the servers with no subscription, so it is read as ''):
  /// one chosen mode per group, a name once per group.
  Future<void> _autoModeIndexes() async {
    // A development database made before these indexes may hold what they refuse; make it fit first, so opening never fails on it.
    await customStatement("UPDATE auto_modes SET chosen = 0 WHERE chosen = 1 AND rowid NOT IN (SELECT MIN(rowid) FROM auto_modes WHERE chosen = 1 GROUP BY ifnull(subscription_id, ''))");
    await customStatement("UPDATE auto_modes SET name = substr(name, 1, 50) || ' ' || rowid WHERE rowid NOT IN (SELECT MIN(rowid) FROM auto_modes GROUP BY ifnull(subscription_id, ''), lower(name))");
    await customStatement('CREATE INDEX IF NOT EXISTS auto_modes_group ON auto_modes (subscription_id)');
    await customStatement("CREATE UNIQUE INDEX IF NOT EXISTS auto_modes_chosen ON auto_modes (ifnull(subscription_id, '')) WHERE chosen");
    await customStatement("CREATE UNIQUE INDEX IF NOT EXISTS auto_modes_name ON auto_modes (ifnull(subscription_id, ''), lower(name))");
  }

  /// One built-in rule of each kind per profile.
  Future<void> _builtinIndex() => customStatement('CREATE UNIQUE INDEX IF NOT EXISTS rules_builtin ON rules (profile_id, builtin) WHERE builtin IS NOT NULL');

  /// Gives [profileId] the built-in rules it does not have, before its own rules, each as a new profile starts it ([fresh]) or, for a
  /// profile that already routes ([fresh] false), so that nothing routes differently: the LAN direct (the service always kept it so), the
  /// rest off. Threat protection is on in those too, and noted in [Meta], for the app to say so once.
  /// [ipv6] is the Block IPv6 rule's state (the setting it replaces).
  Future<void> addBuiltinRules(String profileId, {bool fresh = true, bool? ipv6}) async {
    final have = {for (final r in await (select(rules)..where((r) => r.profileId.equals(profileId))).get()) ?r.builtin};
    final add = [for (final b in BuiltinRule.values) if (b.offered && !have.contains(b.name)) b];
    if (add.isEmpty) return;
    // A rule of the person's own named like a built-in is renamed (names are unique per profile).
    for (final b in add) {
      await _freeName(b.storedName, profileId);
    }
    // Each goes right after the built-in before it in the enum's order (first when there is none), so a rule a newer app adds lands
    // where a new profile would have it, before the person's own.
    for (final b in add) {
      final before = BuiltinRule.values.take(b.index).map((x) => x.name).toList();
      // Threat protection goes ahead of the other built-in rules, but after the person's own ahead of those: they are its exceptions.
      final first = b != BuiltinRule.threats
          ? null
          : (await customSelect(
              "SELECT MIN(position) AS p FROM rules WHERE profile_id = ? AND builtin IS NOT NULL AND builtin <> 'ipv6'",
              variables: [Variable<String>(profileId)],
            ).getSingle()).read<int?>('p');
      final at = first ?? (before.isEmpty
          ? 0
          : (await customSelect(
                      'SELECT MAX(position) + 1 AS p FROM rules WHERE profile_id = ? AND builtin IN (${List.filled(before.length, '?').join(',')})',
                      variables: [Variable<String>(profileId), for (final n in before) Variable<String>(n)],
                    ).getSingle())
                  .read<int?>('p') ??
              0);
      await customStatement('UPDATE rules SET position = position + 1 WHERE profile_id = ? AND position >= ?', [profileId, at]);
      await into(rules).insert(RulesCompanion.insert(
        id: b.idIn(profileId),
        profileId: profileId,
        name: b.storedName,
        source: 'builtin',
        builtin: Value(b.name),
        action: b.action,
        enabled: Value(b == BuiltinRule.ipv6 ? (ipv6 ?? b.on) : (fresh ? b.on : b == BuiltinRule.lan || b == BuiltinRule.threats)),
        url: Value(b.ruleSets?.join('\n')),
        entryCount: Value(b.entries),
        position: at,
      ));
    }
    if (!fresh && add.contains(BuiltinRule.threats)) await customStatement("INSERT OR REPLACE INTO meta (key, value) VALUES ('threats_added', 1)");
    await _renumber(profileId);
  }

  /// Renames the rules of the person's own that are named [name] (in [profileId], or in every profile), which a built-in rule takes.
  Future<void> _freeName(String name, [String? profileId]) async {
    final rows = await customSelect('SELECT id, profile_id, name, builtin FROM rules').get();
    for (final r in rows) {
      final profile = r.read<String>('profile_id'), own = r.read<String>('name');
      if (r.readNullable<String>('builtin') != null || own.toLowerCase() != name.toLowerCase() || (profileId != null && profile != profileId)) continue;
      // Another can have the new name already, and two of one name would keep the database from opening.
      final taken = {for (final x in rows) if (x.read<String>('profile_id') == profile) x.read<String>('name').toLowerCase()};
      var free = '${capName(own, 52)} (own)';
      for (var n = 2; taken.contains(free.toLowerCase()); n++) {
        free = '${capName(own, 52)} (own $n)';
      }
      await customStatement('UPDATE rules SET name = ? WHERE id = ?', [free, r.read<String>('id')]);
    }
  }

  /// Moves the ads rule up to where a new profile has it, right after threat protection (first of the built-in ones where that is still to
  /// be added: it goes ahead of them). Only past built-in rules: with one of the person's own between, or after the country rule, the order
  /// is theirs.
  Future<void> _adsUp(String profileId) async {
    final rows = await customSelect(
      "SELECT id, builtin FROM rules WHERE profile_id = ? ORDER BY builtin IS NOT 'ipv6', position, rowid",
      variables: [Variable<String>(profileId)],
    ).get();
    final kinds = [for (final r in rows) r.readNullable<String>('builtin')];
    final ads = kinds.indexOf('ads'), threats = kinds.indexOf('threats');
    final to = threats >= 0 ? threats + 1 : kinds.indexWhere((k) => k != null && k != 'ipv6');
    if (ads <= to || kinds.sublist(to, ads).any((k) => k == null || k == 'country')) return;
    final ids = [for (final r in rows) r.read<String>('id')];
    ids.insert(to, ids.removeAt(ads));
    for (final (i, id) in ids.indexed) {
      await customStatement('UPDATE rules SET position = ? WHERE id = ?', [i, id]);
    }
  }

  /// Numbers [profileId]'s rules 0, 1, 2... in their order, Block IPv6 first (it applies before any rule).
  Future<void> _renumber(String profileId) async {
    final ids = await customSelect(
      "SELECT id FROM rules WHERE profile_id = ? ORDER BY builtin IS NOT 'ipv6', position, rowid",
      variables: [Variable<String>(profileId)],
    ).get();
    for (final (i, r) in ids.indexed) {
      await customStatement('UPDATE rules SET position = ? WHERE id = ?', [i, r.read<String>('id')]);
    }
  }

  /// Every step from [from] to [schemaVersion], inside the upgrade's transaction.
  Future<void> _upgrade(Migrator m, int from) async {
    // A column an earlier development build already added (it ran an upgrade that failed after it, so the version never moved) is not
    // added again: that would stop the database from opening at all.
    Future<void> add(TableInfo<Table, dynamic> table, GeneratedColumn<Object> column) async {
      if (!await _hasColumn(table.actualTableName, column.name)) await m.addColumn(table, column);
    }

    Future<void> drop(String table, String column) async {
      if (await _hasColumn(table, column)) await customStatement('ALTER TABLE "$table" DROP COLUMN "$column"');
    }

    // Version 11 renamed columns and dropped some no code read. It runs first, not in its place: the older steps below (a table
    // rebuild copies columns by today's names, a raw statement names them) are written against today's schema.
    if (from < 11) {
      for (final (table, old, now) in const [
        ('servers', 'via', 'via_server_id'),
        ('servers', 'server_override', 'remote_override'),
        ('servers', 'source_sha', 'source_hash'),
        ('rules', 'builder', 'spec'),
        ('rules', 'entries', 'entry_count'),
        ('auto_modes', 'group_id', 'subscription_id'),
      ]) {
        if (await _hasColumn(table, old)) await customStatement('ALTER TABLE "$table" RENAME COLUMN "$old" TO "$now"');
      }
      await drop('servers', 'origin_sha');
      await drop('servers', 'country_at');
      await drop('rules', 'etag');
      await drop('rules', 'sha256');
      // The credentials' one-time move is an app upgrade now (`AppUpgrader`), which keeps its own record.
      await customStatement("DELETE FROM meta WHERE key = 'credentials_moved'");
    }
    // Version 2 added rules.description, which version 12 dropped: a database that old skips both.
    if (from < 4) {
      await add(subscriptions, subscriptions.udpRelay);
      await add(subscriptions, subscriptions.allowInsecure);
      await add(subscriptions, subscriptions.tcpFastOpen);
    }
    if (from < 7) {
      await add(subscriptions, subscriptions.webPageUrl);
      await add(subscriptions, subscriptions.supportUrl);
    }
    // The per-server DNS choice became one setting (Prefer server DNS); an earlier build of this version added the column.
    if (from < 5) await drop('servers', 'no_server_dns');
    if (from < 8) {
      // Auto select's modes: two new tables (guarded: a development build may have made them before the version moved).
      if (!await _hasTable('auto_modes')) await m.createTable(autoModes);
      if (!await _hasTable('auto_mode_servers')) await m.createTable(autoModeServers);
      await _autoModeIndexes();
    }
    // Here and not last: the table rebuilds below copy every column of today's schema.
    if (from < 17) await add(autoModes, autoModes.country);
    if (from < 9) {
      // The per-connection strategies: the CHECK on `strategy` has to change, which SQLite only does by rebuilding the table, and a TTL
      // column joins. Rows are copied by name; the subset rows (a foreign key to it) must survive the rebuild. Drift carries the indexes
      // over; they are made again only where an older build never had them.
      await m.alterTable(TableMigration(autoModes, columnTransformer: {autoModes.stickyTtlS: const Constant<int>(0)}));
      await _autoModeIndexes();
    }
    if (from < 10) {
      // The default route is gone (traffic no rule matches always goes through the proxy): its two profile columns go. Guarded: a
      // database from before version 6 never had them.
      await drop('profiles', 'final_action');
      await drop('profiles', 'final_server_id');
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
          AND EXISTS (SELECT 1 FROM auto_modes b WHERE b.builtin = 1 AND b.subscription_id IS auto_modes.subscription_id)
      """);
      await customStatement("""
        INSERT INTO auto_modes (id, subscription_id, name, builtin, chosen, strategy, position)
        SELECT 'm' || lower(hex(randomblob(8))), g.subscription_id, n.name, 1, 0, n.strategy, 0
        FROM (SELECT DISTINCT subscription_id FROM auto_modes WHERE builtin = 1) g
        CROSS JOIN (SELECT 'sticky' AS strategy, 'Auto Balanced' AS name UNION ALL SELECT 'round_robin', 'Round Robin') n
      """);
      // At most one chosen mode per group (a unique index): the chosen Stable is marked (position -1) and unchosen first.
      await customStatement("UPDATE auto_modes SET chosen = 0, position = -1 WHERE builtin = 1 AND strategy = 'stable' AND chosen = 1");
      await customStatement("""
        UPDATE auto_modes SET chosen = 1 WHERE builtin = 1 AND strategy = 'fastest'
          AND EXISTS (SELECT 1 FROM auto_modes s WHERE s.position = -1 AND s.subscription_id IS auto_modes.subscription_id)
      """);
      await customStatement("DELETE FROM auto_modes WHERE builtin = 1 AND strategy = 'stable'");
      await customStatement("""
        UPDATE auto_modes SET position = CASE strategy WHEN 'sticky' THEN 0 WHEN 'round_robin' THEN 1 WHEN 'fastest' THEN 2 WHEN 'first_alive' THEN 3 ELSE 4 END
        WHERE builtin = 1
      """);
    }
    if (from < 12) {
      // Rules apply in the person's order, can be turned off, and every profile has the built-in ones and its own default route.
      await add(rules, rules.enabled);
      await add(rules, rules.builtin);
      await add(profiles, profiles.finalAction);
      await add(profiles, profiles.finalServerId);
      await drop('rules', 'description');
      await _builtinIndex();
      // "No action" is a rule turned off now; it keeps the action its list suggests.
      for (final r in await customSelect("SELECT id, source, url FROM rules WHERE action = 'none'").get()) {
        final url = r.readNullable<String>('url');
        final action = r.read<String>('source') == 'release' && url != null ? describeRelease(url).action : 'tunnel';
        await customStatement('UPDATE rules SET enabled = 0, action = ? WHERE id = ?', [action, r.read<String>('id')]);
      }
      // The service applied block lists, then direct, then tunnel ones; the order on the screen is now the order they apply in, so it
      // becomes that order once (each kind keeps its own order), and nothing routes differently.
      await customStatement('''
        UPDATE rules SET position = (
          SELECT COUNT(*) FROM rules o WHERE o.profile_id = rules.profile_id AND (
            CASE o.action WHEN 'block' THEN 0 WHEN 'direct' THEN 1 ELSE 2 END < CASE rules.action WHEN 'block' THEN 0 WHEN 'direct' THEN 1 ELSE 2 END
            OR (o.action = rules.action AND (o.position < rules.position OR (o.position = rules.position AND o.id < rules.id)))))
      ''');
      for (final p in await customSelect('SELECT id FROM profiles').get()) {
        await addBuiltinRules(p.read<String>('id'), fresh: false);
      }
      // Block IPv6 was a setting (on by default), which the database cannot read: an app upgrade copies it into the rules. Only a
      // database from before has a setting to copy; a new one starts with the rule off.
      await customStatement("INSERT OR REPLACE INTO meta (key, value) VALUES ('ipv6_from_setting', 1)");
    }
    if (from < 13) {
      // Auto's Highest Speed: the CHECK on `strategy` is rebuilt with it, and a group that has its built-in modes gets it after them. The
      // choices and the subsets stay.
      await m.alterTable(TableMigration(autoModes));
      await _autoModeIndexes();
      // OR IGNORE: a group holding both names already keeps its own and goes without the built-in, rather than a database that can't open.
      await customStatement("""
        UPDATE OR IGNORE auto_modes SET name = substr(name, 1, 50) || ' (custom)'
        WHERE builtin = 0 AND lower(name) = 'highest speed'
          AND EXISTS (SELECT 1 FROM auto_modes b WHERE b.builtin = 1 AND b.subscription_id IS auto_modes.subscription_id)
      """);
      const groups = 'SELECT subscription_id, MAX(position) AS last FROM auto_modes WHERE builtin = 1 GROUP BY subscription_id';
      await customStatement('''
        UPDATE auto_modes SET position = position + 1 WHERE builtin = 0
          AND EXISTS (SELECT 1 FROM auto_modes b WHERE b.builtin = 1 AND b.subscription_id IS auto_modes.subscription_id)
      ''');
      await customStatement("""
        INSERT OR IGNORE INTO auto_modes (id, subscription_id, name, builtin, chosen, strategy, position)
        SELECT 'm' || lower(hex(randomblob(8))), g.subscription_id, 'Highest Speed', 1, 0, 'speed', g.last + 1 FROM ($groups) g
      """);
      // OpenConnect servers were never marked as signing in, so a saved sign-in was not sent.
      await customStatement("UPDATE servers SET needs_auth = 1 WHERE protocol = 'openconnect' AND instr(options, 'client_certificate') = 0");
    }
    if (from < 18) {
      if (!await _hasTable('threat_rows')) await m.createTable(threatRows);
      // Malware and phishing are a rule of their own now (added below, with the built-in rules a profile lacks), so the ads rule's name is
      // about ads. A rule of the person's own with that name is renamed: names are unique per profile.
      await _freeName(BuiltinRule.ads.storedName);
      await customStatement("UPDATE rules SET name = ? WHERE builtin = 'ads'", [BuiltinRule.ads.storedName]);
    }
    if (from < 19) {
      for (final c in [threatRows.network, threatRows.protocol, threatRows.address]) {
        await add(threatRows, c);
      }
      for (final p in await customSelect('SELECT id FROM profiles').get()) {
        await _adsUp(p.read<String>('id'));
      }
    }
    if (from < 16 && !await _hasTable('usage_rows')) await m.createTable(usageRows);
    if (from < 14 && !await _hasTable('test_runs')) await m.createTable(testRuns);
    if (from < 3) {
      // Names are counted in bytes by the service: one too long for it makes it refuse the whole snapshot. Cut the rows already stored.
      for (final table in ['servers', 'rules']) {
        for (final r in await customSelect('SELECT id, name FROM "$table"').get()) {
          final id = r.read<String>('id'), name = r.read<String>('name');
          if (nameBytes(name) > maxNameBytes) {
            await customStatement('UPDATE "$table" SET name = ? WHERE id = ?', ['${capName(name, 56)} $id', id]);
          }
        }
      }
    }
    // Version 15 changed nothing: a development build moved databases to it, and an older version can't open those.
  }
}
