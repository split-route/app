import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/builtin_rules.dart';
import '../state/prefs.dart' show D;
import 'database.dart';
import 'repository.dart';
import 'secrets.dart';

/// One piece of one-time work a release does on the person's data at the first start after an update: moving values between stores,
/// rewriting preferences, anything a schema migration can not do. The database schema itself is drift's (`AppDatabase.migration`);
/// [AppUpgrader] runs it first.
///
/// An upgrade must be safe to run again: the app may be ended halfway, and it is then run again from the start.
class AppUpgrade {
  const AppUpgrade(this.id, this.run, {this.required = true});

  /// What records it as done. Never changed and never reused once released.
  final String id;
  final Future<void> Function(AppUpgradeContext c) run;

  /// False: a failure is logged, the app opens anyway, and the next start tries again (the secure store may be locked now). Nothing
  /// after it may depend on it.
  final bool required;
}

/// What an upgrade works on.
class AppUpgradeContext {
  const AppUpgradeContext({required this.db, required this.repo, required this.prefs});
  final AppDatabase db;
  final Repository repo;
  final SharedPreferences prefs;
}

/// Every upgrade, oldest first. Append only: an id that shipped stays here (a person may skip versions) until no supported version
/// can still need it.
final appUpgrades = <AppUpgrade>[
  // The default route and routing's off switch are gone.
  AppUpgrade('0.8-drop-default-route-prefs', (c) async {
    for (final k in const ['finalAction', 'finalServer', 'routingOn']) {
      await c.prefs.remove(k);
    }
  }),
  // Credentials saved before they were kept in the secure store. Optional: a locked keychain must not keep the app from opening.
  AppUpgrade('0.8-credentials-to-secure-store', (c) => c.repo.moveCredentialsToSecrets(), required: false),
  // Block IPv6 moved from the advanced settings into every profile's rules: each takes the setting's value (it was on by default).
  // Only a database the schema upgrade marked (one from before) has a setting to take; a new one keeps the rule off.
  AppUpgrade('0.9-block-ipv6-to-rules', (c) async {
    final marked = (await c.db.customSelect("SELECT 1 FROM meta WHERE key = 'ipv6_from_setting'").get()).isNotEmpty;
    if (marked) await c.repo.setBuiltinEverywhere(BuiltinRule.ipv6, enabled: c.prefs.getBool('blockIpv6') ?? true);
    await c.prefs.remove('blockIpv6');
    await c.db.customStatement("DELETE FROM meta WHERE key = 'ipv6_from_setting'");
  }),
  // The speed and leak tests are rows of the database.
  AppUpgrade('0.15-test-runs-to-database', (c) => c.repo.moveTestRuns(), required: false),
  // Threat protection was turned on in the profiles the person already had: Home says so once.
  AppUpgrade('0.22-say-threat-protection', (c) async {
    final added = (await c.db.customSelect("SELECT 1 FROM meta WHERE key = 'threats_added'").get()).isNotEmpty;
    if (added) await c.prefs.setBool(D.threatsNew.name, true);
    await c.db.customStatement("DELETE FROM meta WHERE key = 'threats_added'");
  }, required: false),
];

/// Brings the person's data up to this version: the database schema, then each [AppUpgrade] not done yet. `main` shows the upgrade
/// page while it runs, when it takes long enough to be seen.
class AppUpgrader {
  AppUpgrader({required this.prefs, required this.secrets, required this.openDatabase, List<AppUpgrade>? upgrades})
    : upgrades = upgrades ?? appUpgrades;

  final SharedPreferences prefs;
  final Secrets secrets;
  final Future<AppDatabase> Function() openDatabase;
  final List<AppUpgrade> upgrades;

  /// The ids of the upgrades done, in the preferences. Losing them only runs the upgrades again, which each is safe to do.
  static const doneKey = 'appUpgradesDone';

  /// Opens the database (its schema migration runs here, in one transaction) and runs every upgrade not done yet, returning the open
  /// database. On a failure the database is closed (drift refuses one whose migration failed) and the error thrown; [run] may be
  /// called again.
  Future<AppDatabase> run() async {
    final db = await openDatabase();
    try {
      await db.customSelect('SELECT 1').get();
      final repo = Repository(db, secrets);
      final done = {...?prefs.getStringList(doneKey)};
      for (final u in upgrades) {
        if (done.contains(u.id)) continue;
        try {
          await u.run(AppUpgradeContext(db: db, repo: repo, prefs: prefs));
        } catch (e) {
          if (u.required) rethrow;
          debugPrint('upgrade ${u.id} failed, tried again at the next start: $e');
          continue;
        }
        done.add(u.id);
        await prefs.setStringList(doneKey, [...done]);
      }
      return db;
    } catch (_) {
      await db.close();
      rethrow;
    }
  }
}
