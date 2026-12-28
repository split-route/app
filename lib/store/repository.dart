import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/builtin_rules.dart';
import '../domain/credentials.dart' show splitCredentials;
import '../domain/describe.dart' show needsSignIn;
import '../domain/names.dart';
import '../domain/rule_match.dart';
import '../domain/subscription_sync.dart' show hashOptions;
import '../domain/usage.dart';
import '../domain/warp.dart' show warpServer;
import 'database.dart';
import 'secrets.dart';

/// Why a write was refused, in words the UI can show.
class StoreError implements Exception {
  const StoreError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Every read and write of the app's data. The UI never touches the tables: a rule that must hold (a unique name, an id that
/// never comes back, a server a rule still uses) holds here and in the schema, not in a widget.
///
/// A server's credentials never reach the database: every write of its options keeps them in [secrets] instead
/// ([Secrets.keepCredentials]), and the full options are read back with [Secrets.withCredentials].
class Repository {
  Repository(this.db, this.secrets);
  final AppDatabase db;
  final Secrets secrets;

  // ───────────── servers

  Stream<List<Server>> watchServers() => (db.select(db.servers)..orderBy([(s) => OrderingTerm.asc(s.position)])).watch();
  Future<List<Server>> servers() => (db.select(db.servers)..orderBy([(s) => OrderingTerm.asc(s.position)])).get();

  Future<int> _bump(String key) async {
    final row = await (db.select(db.meta)..where((m) => m.key.equals(key))).getSingleOrNull();
    final next = (row?.value ?? 0) + 1;
    await db.into(db.meta).insertOnConflictUpdate(MetaCompanion.insert(key: key, value: next));
    return next;
  }

  /// A name no other server (or, when adding to a subscription, none at all) has, ignoring case: `Frankfurt`, `Frankfurt 2`, ...
  Future<String> _freeName(String name, {String? except}) async {
    final taken = {
      for (final s in await db.select(db.servers).get())
        if (s.id != except) s.name.toLowerCase()
    };
    final base = capName(name.trim());
    var n = 1, candidate = base;
    while (taken.contains(candidate.toLowerCase())) {
      n++;
      final suffix = ' $n';
      candidate = '${capName(base, maxNameBytes - suffix.length)}$suffix';
    }
    return candidate;
  }

  /// Adds a server. The id is new for good; the name is made unique when it clashes.
  Future<Server> addServer({
    required String name,
    required String protocol,
    required String options,
    bool needsAuth = false,
    bool keyEncrypted = false,
    String? subscriptionId,
    String? viaServerId,
    String sourceHash = '',
    String warning = '',
  }) =>
      db.transaction(() async {
        final id = 't${await _bump('server_id')}';
        final count = await db.servers.count().getSingle();
        final unique = await _freeName(name);
        // Kept before the row is written: a store that refuses them rolls the server back, and what a crash leaves is dropped at the next
        // start (dropOrphanSecrets) or replaced by the next server given this id.
        final stripped = await secrets.keepCredentials(id, protocol, options);
        await db.into(db.servers).insert(ServersCompanion.insert(
              id: id,
              name: unique,
              protocol: protocol,
              options: stripped,
              needsAuth: Value(needsAuth || needsSignIn(protocol, options)),
              keyEncrypted: Value(keyEncrypted),
              subscriptionId: Value(subscriptionId),
              viaServerId: Value(viaServerId),
              sourceHash: Value(sourceHash),
              warning: Value(warning),
              position: count,
            ));
        return (db.select(db.servers)..where((s) => s.id.equals(id))).getSingle();
      });

  /// Adds WARP as a server, unless it is there.
  Future<void> addWarp() => db.transaction(() async {
        final rows = await servers();
        if (rows.any((s) => s.id == warpServer)) return;
        await db.into(db.servers).insert(ServersCompanion.insert(
              id: warpServer,
              name: await _freeName('WARP'),
              protocol: warpServer,
              options: '{}',
              country: const Value('XC'),
              position: rows.length,
            ));
      });

  Future<void> renameServer(String id, String name) => db.transaction(() async {
        await (db.update(db.servers)..where((s) => s.id.equals(id))).write(ServersCompanion(name: Value(await _freeName(name, except: id))));
      });

  Future<void> updateServer(String id, ServersCompanion c) => db.transaction(() async {
        if (c.options.present) {
          final protocol = c.protocol.present
              ? c.protocol.value
              : (await (db.select(db.servers)..where((s) => s.id.equals(id))).getSingle()).protocol;
          c = c.copyWith(
            options: Value(await secrets.keepCredentials(id, protocol, c.options.value)),
            // A certificate or a pre-shared key added or taken away changes whether it signs in with a user name.
            needsAuth: protocol == 'openvpn' ? c.needsAuth : Value(needsSignIn(protocol, c.options.value)),
          );
        }
        await (db.update(db.servers)..where((s) => s.id.equals(id))).write(c);
      });

  /// Removes a server. A rule that used it goes to the active server instead (a subscription update removes
  /// servers too, so it can't be refused). Refused while another server goes through it.
  Future<void> removeServer(String id) => db.transaction(() async {
        final through = await (db.select(db.servers)..where((s) => s.viaServerId.equals(id))).get();
        if (through.isNotEmpty) throw StoreError('"${through.first.name}" goes through it.');
        await (db.update(db.rules)..where((r) => r.serverId.equals(id))).write(const RulesCompanion(serverId: Value(null)));
        await (db.delete(db.servers)..where((s) => s.id.equals(id))).go();
      }).then((_) => secrets.removeServer(id));

  // ───────────── subscriptions

  Stream<List<Subscription>> watchSubscriptions() => db.select(db.subscriptions).watch();
  Future<List<Subscription>> subscriptions() => db.select(db.subscriptions).get();

  /// [name] made to fit and not taken by another subscription than [except].
  Future<String> _uniqueSubscriptionName(String name, {String? except}) async {
    final taken = {for (final s in await subscriptions()) if (s.id != except) s.name.toLowerCase()};
    var n = 1, unique = capName(name.trim());
    while (taken.contains(unique.toLowerCase())) {
      final suffix = ' ${++n}';
      unique = '${capName(name.trim(), maxNameBytes - suffix.length)}$suffix';
    }
    return unique;
  }

  Future<void> renameSubscription(String id, String name) async =>
      updateSubscription(id, SubscriptionsCompanion(name: Value(await _uniqueSubscriptionName(name, except: id))));

  Future<Subscription> addSubscription(String name) async {
    final id = 's${await _bump('subscription_id')}';
    final unique = await _uniqueSubscriptionName(name);
    await db.into(db.subscriptions).insert(SubscriptionsCompanion.insert(id: id, name: unique));
    return (db.select(db.subscriptions)..where((s) => s.id.equals(id))).getSingle();
  }

  Future<void> updateSubscription(String id, SubscriptionsCompanion c) => (db.update(db.subscriptions)..where((s) => s.id.equals(id))).write(c);

  /// Removes a subscription and its servers, unless a rule uses one of them.
  Future<void> removeSubscription(String id) => db.transaction(() async {
        final mine = await (db.select(db.servers)..where((s) => s.subscriptionId.equals(id))).get();
        for (final s in mine) {
          await (db.update(db.rules)..where((r) => r.serverId.equals(s.id))).write(const RulesCompanion(serverId: Value(null)));
        }
        await (db.delete(db.servers)..where((s) => s.subscriptionId.equals(id))).go();
        await (db.delete(db.subscriptions)..where((s) => s.id.equals(id))).go();
        return mine;
      }).then((mine) async {
        for (final s in mine) {
          await secrets.removeServer(s.id);
        }
        await secrets.removeSubscription(id);
      });

  /// Moves the credentials of servers saved before they were kept in the secure store there, turns the plain hashes of their options
  /// into keyed ones, and rewrites the file so the old values are not left in its free pages. Safe to run again (an app upgrade:
  /// `AppUpgrader` runs it once). Throws when the secure store refuses.
  Future<void> moveCredentialsToSecrets() async {
    await secrets.ensureHashKey();
    for (final s in await servers()) {
      final hash = s.sourceHash.isNotEmpty && s.sourceHash == hashOptions(s.options) ? secrets.hashOptions(s.options) : s.sourceHash;
      // Only options that still hold credentials are moved. Options already moved hold none, and keeping "none" would delete the ones
      // the store has for the server.
      final stripped = splitCredentials(s.protocol, s.options).parts.isEmpty ? s.options : await secrets.keepCredentials(s.id, s.protocol, s.options);
      if (stripped == s.options && hash == s.sourceHash) continue;
      await (db.update(db.servers)..where((x) => x.id.equals(s.id))).write(ServersCompanion(options: Value(stripped), sourceHash: Value(hash)));
    }
    // Always: a run cut short after its updates leaves nothing to move the next time, but the old values are still in the free pages.
    await db.customStatement('VACUUM');
  }

  /// Drops the secrets of servers and subscriptions that are gone (removed while the store could not be written, or before a crash).
  Future<void> dropOrphanSecrets() async => secrets.retain(
    servers: {for (final s in await servers()) s.id},
    subscriptions: {for (final s in await subscriptions()) s.id},
  );

  // ───────────── profiles and rules

  Stream<List<Profile>> watchProfiles() => (db.select(db.profiles)..orderBy([(p) => OrderingTerm.asc(p.position)])).watch();
  Future<List<Profile>> profiles() => (db.select(db.profiles)..orderBy([(p) => OrderingTerm.asc(p.position)])).get();

  Future<Profile> addProfile(String name) async {
    final id = 'p${await _bump('profile_id') + 1}'; // p1 is the first one, made with the database
    final count = await db.profiles.count().getSingle();
    await db.transaction(() async {
      await db.into(db.profiles).insert(ProfilesCompanion.insert(id: id, name: name.trim(), position: count));
      await db.addBuiltinRules(id);
    });
    return (db.select(db.profiles)..where((p) => p.id.equals(id))).getSingle();
  }

  /// A copy of profile [from] named [name]: its default route and all its rules, in their order. Also gives which rule each copy is of,
  /// for the caller to copy the rules' files.
  Future<(Profile, Map<String, String>)> copyProfile(String from, String name) => db.transaction(() async {
        final id = 'p${await _bump('profile_id') + 1}';
        final src = await (db.select(db.profiles)..where((p) => p.id.equals(from))).getSingle();
        final p = src.copyWith(id: id, name: capName(name.trim()), position: await db.profiles.count().getSingle());
        await db.into(db.profiles).insert(p);
        final copies = <String, String>{};
        for (final r in await rules(from)) {
          final b = BuiltinRule.values.where((b) => b.name == r.builtin).firstOrNull;
          final to = b == null ? 'r${await _bump('rule_id')}' : b.idIn(id);
          await db.into(db.rules).insert(r.copyWith(id: to, profileId: id));
          copies[r.id] = to;
        }
        return (p, copies);
      });

  /// Points every profile's country rule at [urls] (its rule-sets, one a line). Each is due for download at once: its copy is the last
  /// country's.
  Future<void> setCountryEverywhere(String urls) => (db.update(db.rules)..where((r) => r.builtin.equals(BuiltinRule.country.name)))
      .write(RulesCompanion(url: Value(urls), checkedAt: const Value(null), lastError: const Value('')));

  Future<void> renameProfile(String id, String name) => (db.update(db.profiles)..where((p) => p.id.equals(id))).write(ProfilesCompanion(name: Value(name.trim())));

  /// Removes a profile and its rules. The last one can't go.
  Future<void> removeProfile(String id) => db.transaction(() async {
        if (await db.profiles.count().getSingle() < 2) throw const StoreError("The last profile can't be removed.");
        await (db.delete(db.profiles)..where((p) => p.id.equals(id))).go();
      });

  Stream<List<Rule>> watchRules(String profileId) =>
      (db.select(db.rules)..where((r) => r.profileId.equals(profileId))..orderBy([(r) => OrderingTerm.asc(r.position)])).watch();
  Future<List<Rule>> rules(String profileId) =>
      (db.select(db.rules)..where((r) => r.profileId.equals(profileId))..orderBy([(r) => OrderingTerm.asc(r.position)])).get();

  /// Where traffic no rule of [profileId] matches goes.
  Future<void> setFinalRoute(String profileId, String action, String? serverId) =>
      (db.update(db.profiles)..where((p) => p.id.equals(profileId))).write(ProfilesCompanion(finalAction: Value(action), finalServerId: Value(action == 'tunnel' ? serverId : null)));

  /// Puts [profileId]'s rules in the order of [ids] (the rules it names; Block IPv6 stays first, where it applies).
  Future<void> reorderRules(String profileId, List<String> ids) => db.transaction(() async {
        final rows = await rules(profileId);
        final pinned = [for (final r in rows) if (r.builtin == 'ipv6') r.id];
        final rest = [for (final id in ids) if (!pinned.contains(id) && rows.any((r) => r.id == id)) id];
        final order = [...pinned, ...rest, for (final r in rows) if (!pinned.contains(r.id) && !rest.contains(r.id)) r.id];
        for (final (i, id) in order.indexed) {
          await (db.update(db.rules)..where((r) => r.id.equals(id))).write(RulesCompanion(position: Value(i)));
        }
      });

  /// Turns a built-in rule that is a setting ([BuiltinRule.isSetting]) on or off in every profile. On, it blocks, wherever it was pointed.
  Future<void> setBuiltinEverywhere(BuiltinRule b, {required bool enabled}) => (db.update(db.rules)..where((r) => r.builtin.equals(b.name)))
      .write(enabled ? RulesCompanion(enabled: const Value(true), action: Value(b.action), serverId: const Value(null)) : const RulesCompanion(enabled: Value(false)));

  /// Puts [profileId]'s own rules in the order an older service applied them (block, then direct, then tunnel; each kind in its own
  /// order), after the built-in ones, which keep theirs.
  Future<void> orderOwnRulesByAction(String profileId) async {
    final rows = await rules(profileId);
    final own = [for (final r in rows) if (r.builtin == null) r];
    final sorted = own.indexed.toList()..sort((a, b) => actionTier(a.$2.action) != actionTier(b.$2.action) ? actionTier(a.$2.action) - actionTier(b.$2.action) : a.$1 - b.$1);
    await reorderRules(profileId, [for (final r in rows) if (r.builtin != null) r.id, for (final (_, r) in sorted) r.id]);
  }

  /// Where a new rule goes among [have] by its [action]: block, then direct, then tunnel. It follows the last of its kind, else of a kind
  /// before it, else it goes ahead of the kinds after it. The others stay where the person has them.
  /// One that names its targets (see [namesTargets]) goes among those ahead of the built-in rules: after them, a site of the country rule
  /// sent through the VPN would never be asked about. Any other goes after the built-in ones.
  static int _placeFor(String action, List<Rule> have, {required bool names}) {
    final first = have.indexWhere((r) => r.builtin != null && r.builtin != 'ipv6'), tier = actionTier(action);
    final from = names ? 0 : first + 1, to = names && first >= 0 ? first : have.length;
    for (var t = tier; t >= 0; t--) {
      final i = to <= from ? -1 : have.lastIndexWhere((r) => r.builtin == null && actionTier(r.action) == t, to - 1);
      if (i >= from) return i + 1;
    }
    final later = have.indexWhere((r) => r.builtin == null, from);
    return later < 0 || later > to ? to : later;
  }

  /// Adds a rule at its place by [action] (see [_placeFor]).
  Future<Rule> addRule({
    required String profileId,
    required String name,
    required String source,
    required String action,
    String? serverId,
    String? spec,
    String? url,
    bool enabled = true,
    int entryCount = 0,
  }) =>
      db.transaction(() async {
        final have = await rules(profileId);
        final taken = {for (final r in have) r.name.toLowerCase()};
        name = capName(name.trim());
        if (taken.contains(name.toLowerCase())) throw StoreError('A rule named "$name" exists.');
        final id = 'r${await _bump('rule_id')}';
        await db.into(db.rules).insert(RulesCompanion.insert(
              id: id,
              profileId: profileId,
              name: name,
              source: source,
              action: action,
              serverId: Value(serverId),
              spec: Value(spec),
              url: Value(url),
              enabled: Value(enabled),
              entryCount: Value(entryCount),
              position: have.isEmpty ? 0 : have.last.position + 1, // after the last: positions may have gaps
            ));
        final names = source == 'custom' && spec != null && namesTargets(jsonDecode(spec) as Map<String, dynamic>, [?url]);
        final at = _placeFor(action, have, names: names);
        if (at < have.length) await reorderRules(profileId, [for (final r in have) r.id]..insert(at, id));
        return (db.select(db.rules)..where((r) => r.id.equals(id))).getSingle();
      });

  Future<void> updateRule(String id, RulesCompanion c) => (db.update(db.rules)..where((r) => r.id.equals(id))).write(c);

  /// Adds [fields] (values by field) to a custom rule, in one step with reading what it has.
  Future<void> addToRule(String id, Map<String, List<String>> fields) => db.transaction(() async {
        final r = await (db.select(db.rules)..where((r) => r.id.equals(id))).getSingleOrNull();
        if (r?.spec == null) throw StoreError('The rule is gone.');
        final spec = jsonDecode(r!.spec!) as Map<String, dynamic>;
        var added = 0;
        for (final MapEntry(key: field, value: values) in fields.entries) {
          final have = [...?spec[field] as List?], fresh = [for (final v in values) if (!have.contains(v)) v];
          if (fresh.isEmpty) continue;
          spec[field] = [...have, ...fresh];
          added += fresh.length;
        }
        if (added > 0) await updateRule(id, RulesCompanion(spec: Value(jsonEncode(spec)), entryCount: Value(r.entryCount + added)));
      });

  /// Removes a rule of the person's own; a built-in one stays (it can be turned off).
  Future<void> removeRule(String id) => (db.delete(db.rules)..where((r) => r.id.equals(id) & r.builtin.isNull())).go();

  // ───────────── traffic

  /// Merges buckets from the service: each field takes the larger value, so a slot that was still filling and is sent again
  /// never counts twice.
  Future<void> mergeTraffic(Iterable<TrafficBucketsCompanion> buckets) => db.transaction(() async {
        for (final b in buckets) {
          final old = await (db.select(db.trafficBuckets)..where((t) => t.bucket.equals(b.bucket.value))).getSingleOrNull();
          int hi(int? a, int c) => a == null || c > a ? c : a;
          await db.into(db.trafficBuckets).insertOnConflictUpdate(TrafficBucketsCompanion.insert(
                bucket: Value(b.bucket.value),
                directDown: hi(old?.directDown, b.directDown.value),
                directUp: hi(old?.directUp, b.directUp.value),
                proxyDown: hi(old?.proxyDown, b.proxyDown.value),
                proxyUp: hi(old?.proxyUp, b.proxyUp.value),
                peakDown: hi(old?.peakDown, b.peakDown.value),
                peakUp: hi(old?.peakUp, b.peakUp.value),
              ));
        }
      });

  Future<List<TrafficBucket>> trafficSince(int bucket) =>
      (db.select(db.trafficBuckets)..where((t) => t.bucket.isBiggerOrEqualValue(bucket))..orderBy([(t) => OrderingTerm.asc(t.bucket)])).get();

  Future<int?> newestBucket() async {
    final m = db.trafficBuckets.bucket.max();
    return (db.selectOnly(db.trafficBuckets)..addColumns([m])).map((r) => r.read(m)).getSingle();
  }

  Future<void> resetTraffic() => db.delete(db.trafficBuckets).go();

  /// Drops what is older than the service keeps (92 days), so the table stays small.
  Future<void> pruneTraffic(int oldestBucket) => (db.delete(db.trafficBuckets)..where((t) => t.bucket.isSmallerThanValue(oldestBucket))).go();

  // ───────────── usage by app, site and server

  /// Merges the service's entries like [mergeTraffic], then folds each day before the newest entry's into one slot. An entry of a day that
  /// is folded already is an answer that came late or twice: it is in the sum, so it is left out.
  Future<void> mergeUsage(List<UsageRow> rows) => db.transaction(() async {
        final had = await newestUsage();
        final folded = had == null ? 0 : _usageDay(had);
        await db.batch((b) {
          for (final r in rows.where((r) => r.slot >= folded)) {
            b.customStatement(
              'INSERT INTO usage_rows (slot, app, site, server, up, down) VALUES (?, ?, ?, ?, ?, ?) '
              'ON CONFLICT DO UPDATE SET up = max(up, excluded.up), down = max(down, excluded.down)',
              [r.slot, r.app, r.site, r.server, r.up, r.down],
            );
          }
        });
        final newest = await newestUsage();
        if (newest == null) return;
        final old = await db.customSelect('SELECT DISTINCT slot FROM usage_rows WHERE slot < ?', variables: [Variable(_usageDay(newest))]).map((r) => r.read<int>('slot')).get();
        for (final day in {for (final s in old) if (_usageDay(s, hour: 12) != s) _usageDay(s)}) {
          final range = [_usageDay(day, hour: 12), day, _usageDay(day, days: 1)];
          await db.customStatement(
            'INSERT INTO usage_rows (slot, app, site, server, up, down) '
            'SELECT ?1, app, site, server, sum(up), sum(down) FROM usage_rows WHERE slot >= ?2 AND slot < ?3 AND slot != ?1 GROUP BY app, site, server '
            'ON CONFLICT DO UPDATE SET up = up + excluded.up, down = down + excluded.down',
            range,
          );
          await db.customStatement('DELETE FROM usage_rows WHERE slot >= ?2 AND slot < ?3 AND slot != ?1', range);
        }
      });

  /// The slot the local day of [slot] starts in, or the one at [hour] of it, or [days] after it. A folded day is kept at noon: it stays the
  /// same day when the device moves to another time zone.
  static int _usageDay(int slot, {int hour = 0, int days = 0}) {
    // By the slot's end: in a time zone a quarter of an hour off, a day starts in the middle of one.
    final t = DateTime.fromMillisecondsSinceEpoch((slot + 1) * usageSlotMs - 1);
    return usageSlotOf(DateTime(t.year, t.month, t.day + days, hour));
  }

  /// In SQL: the site is an address (see [isUsageAddress]). No name ends in a digit or has a colon.
  static const _isAddress = "(site LIKE '%:%' OR (site != '' AND site NOT GLOB '*[^0-9.]*'))";

  /// The [usageListMax] most used, the most first: what each app, site or server ([by]) carried since [slot]. What has no name is one, with
  /// an empty key. [find] is a part of the key, in lower case.
  Future<List<UsageTotal>> usageSince(int slot, UsageBy by, {String find = ''}) {
    final key = by == UsageBy.site ? "CASE WHEN $_isAddress THEN '' ELSE site END" : by.name;
    return _usage(key, 'slot >= ?${find.isEmpty ? '' : ' AND instr(lower($key), ?) > 0'}', [Variable(slot), if (find.isNotEmpty) Variable(find)]);
  }

  /// What [key], one of [of], carried since [slot], by the apps, sites or servers ([by]) it was with; the [usageListMax] most used. Here the
  /// addresses of what has no name are apart; the empty site as [key] is all of them.
  Future<List<UsageTotal>> usageWithin(int slot, UsageBy of, String key, UsageBy by) {
    final (where, variables) = _usageOf(slot, of, key);
    return _usage(by.name, where, variables);
  }

  /// What [key], one of [of], carried since [slot], in all.
  Future<UsageTotal> usageTotal(int slot, UsageBy of, String key) async {
    final (where, variables) = _usageOf(slot, of, key);
    final sum = (await _usage("''", where, variables)).firstOrNull;
    return UsageTotal(key, up: sum?.up ?? 0, down: sum?.down ?? 0);
  }

  (String, List<Variable>) _usageOf(int slot, UsageBy of, String key) => of == UsageBy.site && key.isEmpty
      ? ("slot >= ? AND (site = '' OR $_isAddress)", [Variable(slot)])
      : ('slot >= ? AND ${of.name} = ?', [Variable(slot), Variable(key)]);

  Future<List<UsageTotal>> _usage(String key, String where, List<Variable> variables) => db
      .customSelect(
        'SELECT $key AS k, sum(up) AS u, sum(down) AS d FROM usage_rows WHERE $where GROUP BY k ORDER BY sum(up) + sum(down) DESC, k LIMIT $usageListMax',
        variables: variables,
      )
      .map((r) => UsageTotal(r.read<String>('k'), up: r.read<int>('u'), down: r.read<int>('d')))
      .get();

  Future<int?> newestUsage() async {
    final m = db.usageRows.slot.max();
    return (db.selectOnly(db.usageRows)..addColumns([m])).map((r) => r.read(m)).getSingle();
  }

  Future<void> clearUsage() => db.delete(db.usageRows).go();
  Future<void> pruneUsage(int oldestSlot) => (db.delete(db.usageRows)..where((t) => t.slot.isSmallerThanValue(oldestSlot))).go();

  // ───────────── blocked threats

  static const threatDays = 30;

  Stream<List<ThreatRow>> watchThreats() => (db.select(db.threatRows)..orderBy([(t) => OrderingTerm.desc(t.last)])).watch();
  Future<List<ThreatRow>> threats() => (db.select(db.threatRows)..orderBy([(t) => OrderingTerm.desc(t.last)])).get();

  /// Keeps [rows], each in place of what was known of it (but when the person was told), and drops what is before [oldest].
  Future<void> saveThreats(List<ThreatRowsCompanion> rows, int oldest) => db.transaction(() async {
    for (final r in rows) {
      await db.into(db.threatRows).insert(r, onConflict: DoUpdate((_) => ThreatRowsCompanion(attempts: r.attempts, last: r.last)));
    }
    await (db.delete(db.threatRows)..where((t) => t.last.isSmallerThanValue(oldest))).go();
  });
  Future<void> threatsTold(Iterable<String> ids, int at) => (db.update(db.threatRows)..where((t) => t.id.isIn(ids))).write(ThreatRowsCompanion(told: Value(at)));
  Future<void> clearThreats() => db.delete(db.threatRows).go();

  // ───────────── speed and leak tests

  static const mostTestRuns = 50;

  /// The results of [kind], the newest first.
  Future<List<String>> testRuns(String kind) =>
      (db.select(db.testRuns)..where((t) => t.kind.equals(kind))..orderBy([(t) => OrderingTerm.desc(t.at)])).map((t) => t.result).get();

  /// Keeps one and drops the oldest others over [mostTestRuns]; never the new one, whose time is the lowest after a clock set back.
  Future<void> addTestRun(String kind, int at, String result) => db.transaction(() async {
    await db.into(db.testRuns).insertOnConflictUpdate(TestRunsCompanion.insert(kind: kind, at: at, result: result));
    final old = await (db.select(db.testRuns)..where((t) => t.kind.equals(kind) & t.at.equals(at).not())..orderBy([(t) => OrderingTerm.desc(t.at)])..limit(1, offset: mostTestRuns - 1)).getSingleOrNull();
    if (old != null) await (db.delete(db.testRuns)..where((t) => t.kind.equals(kind) & t.at.isSmallerOrEqualValue(old.at) & t.at.equals(at).not())).go();
  });

  /// Nothing when it was deleted since.
  Future<void> updateTestRun(String kind, int at, String result) =>
      (db.update(db.testRuns)..where((t) => t.kind.equals(kind) & t.at.equals(at))).write(TestRunsCompanion(result: Value(result)));

  /// Deletes the one of [at], or without it all of [kind].
  Future<void> deleteTestRuns(String kind, {int? at}) => (db.delete(db.testRuns)..where((t) => at == null ? t.kind.equals(kind) : t.kind.equals(kind) & t.at.equals(at))).go();

  /// Moves what a development build kept in the secure store.
  Future<void> moveTestRuns() async {
    if (!secrets.persistent) throw const StoreError('The secure store could not be opened.'); // the next start tries again
    for (final kind in const ['speed_test', 'leak_test']) {
      final text = secrets.tests(kind);
      if (text.isEmpty) continue;
      try {
        final j = jsonDecode(text);
        for (final r in j is List ? j : [j]) {
          if (r case {'at': final int at}) await addTestRun(kind, at, jsonEncode(r));
        }
      } on FormatException {
        // Not a result: only removed.
      }
      await secrets.dropTests(kind);
    }
  }

  // ───────────── auto select modes

  /// The built-in modes every group has, in the order the Auto row lists them (the first is chosen at first). Their names are shown
  /// from the app's own strings, so the stored name is only a fallback.
  static const builtinModes = <({String strategy, String name})>[
    (strategy: 'sticky', name: 'Auto Balanced'),
    (strategy: 'round_robin', name: 'Round Robin'),
    (strategy: 'fastest', name: 'Fastest'),
    (strategy: 'first_alive', name: 'Failover'),
    (strategy: 'gaming', name: 'Gaming'),
    (strategy: 'speed', name: 'Highest Speed'),
  ];

  /// Every mode with its servers (the subset), by group.
  Stream<List<AutoModeWithServers>> watchAutoModes() {
    final q = db.select(db.autoModes).join([leftOuterJoin(db.autoModeServers, db.autoModeServers.modeId.equalsExp(db.autoModes.id))])
      ..orderBy([OrderingTerm.asc(db.autoModes.position)]);
    return q.watch().map(_groupModes);
  }

  Future<List<AutoModeWithServers>> autoModes() async {
    final q = db.select(db.autoModes).join([leftOuterJoin(db.autoModeServers, db.autoModeServers.modeId.equalsExp(db.autoModes.id))])
      ..orderBy([OrderingTerm.asc(db.autoModes.position)]);
    return _groupModes(await q.get());
  }

  List<AutoModeWithServers> _groupModes(List<TypedResult> rows) {
    final modes = <String, AutoMode>{};
    final servers = <String, Set<String>>{};
    for (final r in rows) {
      final m = r.readTable(db.autoModes);
      modes[m.id] = m;
      final s = r.readTableOrNull(db.autoModeServers);
      (servers[m.id] ??= {}).addAll([?s?.serverId]);
    }
    return [for (final m in modes.values) AutoModeWithServers(m, servers[m.id] ?? const {})];
  }

  /// Makes the built-in modes of a group when it has none yet (the first is chosen). Safe to call again.
  Future<void> ensureAutoModes(String? groupId) => db.transaction(() async {
        final has = await (db.select(db.autoModes)..where((m) => groupId == null ? m.subscriptionId.isNull() : m.subscriptionId.equals(groupId))).get();
        if (has.isNotEmpty) return;
        for (var i = 0; i < builtinModes.length; i++) {
          final b = builtinModes[i];
          await db.into(db.autoModes).insert(AutoModesCompanion.insert(
                id: 'm${await _bump('automode')}',
                subscriptionId: Value(groupId),
                name: b.name,
                builtin: const Value(true),
                chosen: Value(i == 0),
                strategy: b.strategy,
                activeCount: Value(5),
                toleranceMs: Value(30),
                tolerancePct: Value(20),
                minStayS: Value(60),
                intervalS: Value(0),
                jitterWeight: Value(2),
                maxSwitches: Value(6),
                position: i,
              ));
        }
      });

  /// The mode a group's Auto row uses from now on.
  Future<void> chooseAutoMode(String id) => db.transaction(() async {
        final m = await (db.select(db.autoModes)..where((x) => x.id.equals(id))).getSingleOrNull();
        if (m == null) throw const StoreError('That mode no longer exists.');
        final same = db.update(db.autoModes)..where((x) => m.subscriptionId == null ? x.subscriptionId.isNull() : x.subscriptionId.equals(m.subscriptionId!));
        await same.write(const AutoModesCompanion(chosen: Value(false)));
        await (db.update(db.autoModes)..where((x) => x.id.equals(id))).write(const AutoModesCompanion(chosen: Value(true)));
      });

  /// Adds or changes a custom mode. A built-in one is never changed. [servers] is the subset (null or empty: the whole group), [country] the one
  /// its servers must be in (empty: any).
  Future<String> saveAutoMode({
    String? id,
    required String? groupId,
    required String name,
    required String strategy,
    int activeCount = 5,
    int toleranceMs = 30,
    int tolerancePct = 20,
    int minStayS = 60,
    int intervalS = 0,
    int jitterWeight = 2,
    int maxSwitches = 6,
    int stickyTtlS = 0,
    Set<String>? servers,
    String country = '',
  }) =>
      db.transaction(() async {
        await ensureAutoModes(groupId);
        final clean = name.trim();
        if (clean.isEmpty || clean.length > 64) throw const StoreError('A mode needs a name of 1 to 64 characters.');
        final others = await (db.select(db.autoModes)..where((m) => groupId == null ? m.subscriptionId.isNull() : m.subscriptionId.equals(groupId))).get();
        if (others.any((m) => m.id != id && m.name.toLowerCase() == clean.toLowerCase())) throw const StoreError('Another mode of this group has that name.');
        final subset = servers != null && servers.isNotEmpty;
        if (subset) {
          final inGroup = {
            for (final s in await (db.select(db.servers)..where((x) => groupId == null ? x.subscriptionId.isNull() : x.subscriptionId.equals(groupId))).get()) s.id
          };
          if (!inGroup.containsAll(servers)) throw const StoreError('A mode can only use servers of its own group.');
        }
        String modeId;
        if (id == null) {
          modeId = 'm${await _bump('automode')}';
          await db.into(db.autoModes).insert(AutoModesCompanion.insert(
                id: modeId,
                subscriptionId: Value(groupId),
                name: clean,
                strategy: strategy,
                activeCount: Value(activeCount),
                toleranceMs: Value(toleranceMs),
                tolerancePct: Value(tolerancePct),
                minStayS: Value(minStayS),
                intervalS: Value(intervalS),
                jitterWeight: Value(jitterWeight),
                maxSwitches: Value(maxSwitches),
                stickyTtlS: Value(stickyTtlS),
                hasSubset: Value(subset),
                country: Value(country),
                position: others.length,
              ));
        } else {
          modeId = id;
          final row = others.where((m) => m.id == id).firstOrNull;
          if (row == null) throw const StoreError('That mode no longer exists.');
          if (row.builtin) throw const StoreError('A built-in mode can only be copied.');
          await (db.update(db.autoModes)..where((m) => m.id.equals(id))).write(AutoModesCompanion(
            name: Value(clean),
            strategy: Value(strategy),
            activeCount: Value(activeCount),
            toleranceMs: Value(toleranceMs),
            tolerancePct: Value(tolerancePct),
            minStayS: Value(minStayS),
            intervalS: Value(intervalS),
            jitterWeight: Value(jitterWeight),
            maxSwitches: Value(maxSwitches),
            stickyTtlS: Value(stickyTtlS),
            hasSubset: Value(subset),
            country: Value(country),
          ));
        }
        await (db.delete(db.autoModeServers)..where((s) => s.modeId.equals(modeId))).go();
        if (subset) {
          for (final s in servers) {
            await db.into(db.autoModeServers).insert(AutoModeServersCompanion.insert(modeId: modeId, serverId: s));
          }
        }
        return modeId;
      });

  /// Removes a custom mode. If it was the chosen one, the group's first built-in mode is chosen instead.
  Future<void> removeAutoMode(String id) => db.transaction(() async {
        final m = await (db.select(db.autoModes)..where((x) => x.id.equals(id))).getSingleOrNull();
        if (m == null) return;
        if (m.builtin) throw const StoreError('A built-in mode cannot be removed.');
        await (db.delete(db.autoModes)..where((x) => x.id.equals(id))).go();
        if (m.chosen) {
          final first = await (db.select(db.autoModes)
                ..where((x) => (m.subscriptionId == null ? x.subscriptionId.isNull() : x.subscriptionId.equals(m.subscriptionId!)) & x.builtin.equals(true))
                ..orderBy([(x) => OrderingTerm.asc(x.position)])
                ..limit(1))
              .getSingleOrNull();
          if (first != null) await chooseAutoMode(first.id);
        }
      });
}

/// A mode and the ids of its subset (empty unless `hasSubset`; a subset whose servers were all removed stays a subset).
class AutoModeWithServers {
  const AutoModeWithServers(this.mode, this.servers);
  final AutoMode mode;
  final Set<String> servers;
}
