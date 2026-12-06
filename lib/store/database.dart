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

  /// The default route: what traffic no rule of the profile matches does. `direct`, `block` or `tunnel`.
  TextColumn get finalAction => text().withDefault(const Constant('tunnel'))();

  /// The server of the default route when the action is `tunnel`; '' is the selected server.
  TextColumn get finalServerId => text().withDefault(const Constant(''))();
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

@DriftDatabase(
  tables: [Subscriptions, Servers, Profiles, Rules, TrafficBuckets, Meta],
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

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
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
      if (from < 6) {
        // The default route moved from one setting into each profile (the app carries the old setting over at start).
        await add(profiles, profiles.finalAction);
        await add(profiles, profiles.finalServerId);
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
