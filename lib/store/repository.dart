import 'package:drift/drift.dart';

import '../domain/names.dart';
import 'database.dart';

/// Why a write was refused, in words the UI can show.
class StoreError implements Exception {
  const StoreError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Every read and write of the app's data. The UI never touches the tables: a rule that must hold (a unique name, an id that
/// never comes back, a server a rule still uses) holds here and in the schema, not in a widget.
class Repository {
  Repository(this.db);
  final AppDatabase db;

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
    String? via,
    String sourceSha = '',
    String warning = '',
  }) =>
      db.transaction(() async {
        final id = 't${await _bump('server_id')}';
        final count = await db.servers.count().getSingle();
        final unique = await _freeName(name);
        await db.into(db.servers).insert(ServersCompanion.insert(
              id: id,
              name: unique,
              protocol: protocol,
              options: options,
              needsAuth: Value(needsAuth),
              keyEncrypted: Value(keyEncrypted),
              subscriptionId: Value(subscriptionId),
              via: Value(via),
              sourceSha: Value(sourceSha),
              warning: Value(warning),
              position: count,
            ));
        return (db.select(db.servers)..where((s) => s.id.equals(id))).getSingle();
      });

  Future<void> renameServer(String id, String name) => db.transaction(() async {
        await (db.update(db.servers)..where((s) => s.id.equals(id))).write(ServersCompanion(name: Value(await _freeName(name, except: id))));
      });

  Future<void> updateServer(String id, ServersCompanion c) => (db.update(db.servers)..where((s) => s.id.equals(id))).write(c);

  /// Removes a server. A rule or a default route that used it goes to the active server instead (a subscription update removes
  /// servers too, so it can't be refused). Refused while another server goes through it.
  Future<void> removeServer(String id) => db.transaction(() async {
        final through = await (db.select(db.servers)..where((s) => s.via.equals(id))).get();
        if (through.isNotEmpty) throw StoreError('"${through.first.name}" goes through it.');
        await (db.update(db.rules)..where((r) => r.serverId.equals(id))).write(const RulesCompanion(serverId: Value(null)));
        await (db.update(db.profiles)..where((p) => p.finalServerId.equals(id))).write(const ProfilesCompanion(finalServerId: Value('')));
        await (db.delete(db.servers)..where((s) => s.id.equals(id))).go();
      });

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
          await (db.update(db.profiles)..where((p) => p.finalServerId.equals(s.id))).write(const ProfilesCompanion(finalServerId: Value('')));
        }
        await (db.delete(db.servers)..where((s) => s.subscriptionId.equals(id))).go();
        await (db.delete(db.subscriptions)..where((s) => s.id.equals(id))).go();
      });

  // ───────────── profiles and rules

  Stream<List<Profile>> watchProfiles() => (db.select(db.profiles)..orderBy([(p) => OrderingTerm.asc(p.position)])).watch();
  Future<List<Profile>> profiles() => (db.select(db.profiles)..orderBy([(p) => OrderingTerm.asc(p.position)])).get();

  Future<Profile> addProfile(String name) async {
    final id = 'p${await _bump('profile_id') + 1}'; // p1 is the first one, made with the database
    final count = await db.profiles.count().getSingle();
    await db.into(db.profiles).insert(ProfilesCompanion.insert(id: id, name: name.trim(), position: count));
    return (db.select(db.profiles)..where((p) => p.id.equals(id))).getSingle();
  }

  /// The default route of a profile.
  Future<void> setProfileDefault(String id, String action, String serverId) =>
      (db.update(db.profiles)..where((p) => p.id.equals(id))).write(ProfilesCompanion(finalAction: Value(action), finalServerId: Value(serverId)));

  /// Carries the old global default route into every profile (it was one setting before it was one per profile).
  Future<void> setProfileDefaultForAll(String action, String serverId) =>
      db.update(db.profiles).write(ProfilesCompanion(finalAction: Value(action), finalServerId: Value(serverId)));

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

  Future<Rule> addRule({
    required String profileId,
    required String name,
    required String source,
    required String action,
    String? serverId,
    String? builder,
    String? url,
    String description = '',
    int entries = 0,
  }) =>
      db.transaction(() async {
        final taken = {for (final r in await rules(profileId)) r.name.toLowerCase()};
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
              builder: Value(builder),
              url: Value(url),
              description: Value(description),
              entries: Value(entries),
              position: taken.length,
            ));
        return (db.select(db.rules)..where((r) => r.id.equals(id))).getSingle();
      });

  Future<void> updateRule(String id, RulesCompanion c) => (db.update(db.rules)..where((r) => r.id.equals(id))).write(c);
  Future<void> removeRule(String id) => (db.delete(db.rules)..where((r) => r.id.equals(id))).go();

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
}
