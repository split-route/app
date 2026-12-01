import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/store/database.dart';
import 'package:splitroute/store/repository.dart';

void main() {
  late AppDatabase db;
  late Repository repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = Repository(db);
  });
  tearDown(() => db.close());

  Future<Server> add(String name, {String? sub, String? via}) => repo.addServer(name: name, protocol: 'vless', options: '{}', subscriptionId: sub, via: via);

  test('server ids never come back and match what the service accepts', () async {
    final a = await add('A');
    final b = await add('B');
    expect([a.id, b.id], ['t1', 't2']);
    await repo.removeServer(b.id);
    expect((await add('C')).id, 't3');
    for (final s in await repo.servers()) {
      expect(RegExp(r'^[a-z0-9][a-z0-9_-]{0,31}$').hasMatch(s.id), isTrue);
    }
  });

  test('names are unique ignoring case: a duplicate gets a number', () async {
    expect((await add('Frankfurt')).name, 'Frankfurt');
    expect((await add('frankfurt')).name, 'frankfurt 2');
    expect((await add('FRANKFURT')).name, 'FRANKFURT 3');
    final long = 'x' * 64;
    await add(long);
    expect((await add(long)).name.length, lessThanOrEqualTo(64));
    // The schema holds the line too, not only the repository.
    expect(
      () => db.into(db.servers).insert(ServersCompanion.insert(id: 'zz', name: 'FrankFURT', protocol: 'vless', options: '{}', position: 9)),
      throwsA(isA<Exception>()),
    );
  });

  test('a bad id is refused by the schema', () async {
    for (final id in ['T1', 'a b', '-x', 'a/../b', '']) {
      await expectLater(
        db.into(db.servers).insert(ServersCompanion.insert(id: id, name: 'n$id', protocol: 'vless', options: '{}', position: 0)),
        throwsA(isA<Exception>()),
        reason: id,
      );
    }
  });

  test('a server a rule uses, or another goes through, cannot be removed', () async {
    final a = await add('A');
    final b = await add('B', via: a.id);
    await repo.addRule(profileId: 'p1', name: 'R', source: 'release', action: 'tunnel', serverId: b.id);
    await expectLater(repo.removeServer(a.id), throwsA(isA<StoreError>().having((e) => e.message, 'message', contains('"B" goes through'))));
    await expectLater(repo.removeServer(b.id), throwsA(isA<StoreError>().having((e) => e.message, 'message', contains('rule "R"'))));
  });

  test('removing a subscription removes its servers unless a rule uses one', () async {
    final sub = await repo.addSubscription('Nord');
    final s1 = await add('N1', sub: sub.id);
    await add('N2', sub: sub.id);
    final keep = await add('Mine');
    final rule = await repo.addRule(profileId: 'p1', name: 'R', source: 'release', action: 'tunnel', serverId: s1.id);
    await expectLater(repo.removeSubscription(sub.id), throwsA(isA<StoreError>()));
    expect(await repo.servers(), hasLength(3), reason: 'a refused removal leaves everything');
    await repo.removeRule(rule.id);
    await repo.removeSubscription(sub.id);
    expect((await repo.servers()).map((s) => s.id), [keep.id]);
    expect(await repo.subscriptions(), isEmpty);
  });

  test('rules: names are unique within a profile, profiles keep their own, the last profile stays', () async {
    await repo.addRule(profileId: 'p1', name: 'Ads', source: 'release', action: 'block');
    await expectLater(repo.addRule(profileId: 'p1', name: 'ads', source: 'release', action: 'block'), throwsA(isA<StoreError>()));
    final work = await repo.addProfile('Work');
    await repo.addRule(profileId: work.id, name: 'Ads', source: 'release', action: 'direct');
    expect(await repo.rules('p1'), hasLength(1));
    expect(await repo.rules(work.id), hasLength(1));
    await repo.removeProfile(work.id);
    expect(await repo.rules(work.id), isEmpty, reason: 'its rules went with it');
    await expectLater(repo.removeProfile('p1'), throwsA(isA<StoreError>()));
  });

  test('traffic merges by the larger value, so a slot sent twice counts once', () async {
    TrafficBucketsCompanion b(int bucket, int down, int peak) => TrafficBucketsCompanion.insert(
        bucket: Value(bucket), directDown: down, directUp: 0, proxyDown: down * 2, proxyUp: 0, peakDown: peak, peakUp: 0);
    await repo.mergeTraffic([b(10, 100, 5)]);
    await repo.mergeTraffic([b(10, 150, 3), b(11, 7, 1)]); // the slot grew; its peak never goes down
    final all = await repo.trafficSince(0);
    expect([for (final t in all) (t.bucket, t.directDown, t.peakDown)], [(10, 150, 5), (11, 7, 1)]);
    expect(await repo.newestBucket(), 11);
    await repo.pruneTraffic(11);
    expect(await repo.trafficSince(0), hasLength(1));
    await repo.resetTraffic();
    expect(await repo.newestBucket(), isNull);
  });
}
