import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/usage.dart';
import 'package:splitroute/store/database.dart';
import 'package:splitroute/store/repository.dart';
import 'package:splitroute/store/secrets.dart';

void main() {
  late AppDatabase db;
  late Repository repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = Repository(db, Secrets(File('${Directory.systemTemp.createTempSync('repo').path}/secrets.json')));
  });
  tearDown(() => db.close());

  /// A profile's rules of the person's own (every profile also has the built-in ones).
  Future<List<Rule>> own(String profileId) async => [for (final r in await repo.rules(profileId)) if (r.builtin == null) r];

  Future<Server> add(String name, {String? sub, String? via}) => repo.addServer(name: name, protocol: 'vless', options: '{}', subscriptionId: sub, viaServerId: via);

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

  test('test runs: the last fifty of each kind, and those of the secure store move in once', () async {
    final file = File('${Directory.systemTemp.createTempSync('repo').path}/secrets.json')
      ..writeAsStringSync(jsonEncode({'speed_test': '[{"at":3,"x":"new"},{"at":2}]', 'leak_test': '{"at":9}', 'proxy.password': 'p'}));
    final secrets = Secrets(file);
    final r = Repository(db, secrets);
    await r.moveTestRuns();
    await r.moveTestRuns();
    expect(await r.testRuns('speed_test'), ['{"at":3,"x":"new"}', '{"at":2}']);
    expect(await r.testRuns('leak_test'), ['{"at":9}']);
    expect((secrets.tests('speed_test'), secrets.tests('leak_test'), secrets.proxyPassword), ('', '', 'p'));

    for (var i = 10; i < 70; i++) {
      await r.addTestRun('speed_test', i, '$i');
    }
    final kept = await r.testRuns('speed_test');
    expect((kept.length, kept.first, kept.last), (50, '69', '20'));
    expect(await r.testRuns('leak_test'), hasLength(1), reason: 'each kind has its own');
    await r.addTestRun('speed_test', 5, 'clock set back');
    expect(await r.testRuns('speed_test'), allOf(hasLength(50), contains('clock set back'), isNot(contains('20'))));
    await r.deleteTestRuns('speed_test', at: 40);
    await r.updateTestRun('speed_test', 40, 'gone');
    expect(await r.testRuns('speed_test'), allOf(hasLength(49), isNot(contains('gone'))));
    await r.deleteTestRuns('speed_test');
    expect(await r.testRuns('speed_test'), isEmpty);
    expect(await r.testRuns('leak_test'), hasLength(1));
  });

  test('removing a server sends what used it to the active one', () async {
    final srv = await add('Exit');
    await repo.addRule(profileId: 'p1', name: 'R', source: 'custom', action: 'tunnel', serverId: srv.id);
    await repo.removeServer(srv.id);
    expect((await own('p1')).single.serverId, isNull);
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

  test('a server another goes through cannot be removed; one a rule uses can, and the rule goes to the active server', () async {
    final a = await add('A');
    final b = await add('B', via: a.id);
    await repo.addRule(profileId: 'p1', name: 'R', source: 'release', action: 'tunnel', serverId: b.id);
    await expectLater(repo.removeServer(a.id), throwsA(isA<StoreError>().having((e) => e.message, 'message', contains('"B" goes through'))));
    await repo.removeServer(b.id);
    expect((await own('p1')).single.serverId, isNull);
  });

  test('removing a subscription removes its servers, and a rule that used one goes to the active server', () async {
    final sub = await repo.addSubscription('Nord');
    final s1 = await add('N1', sub: sub.id);
    await add('N2', sub: sub.id);
    final keep = await add('Mine');
    final rule = await repo.addRule(profileId: 'p1', name: 'R', source: 'release', action: 'tunnel', serverId: s1.id);
    await repo.removeSubscription(sub.id);
    expect((await own('p1')).single.serverId, isNull);
    expect(rule.id, isNotEmpty);
    expect((await repo.servers()).map((s) => s.id), [keep.id]);
    expect(await repo.subscriptions(), isEmpty);
  });

  test('rules: names are unique within a profile, profiles keep their own, the last profile stays', () async {
    await repo.addRule(profileId: 'p1', name: 'Ads', source: 'release', action: 'block');
    await expectLater(repo.addRule(profileId: 'p1', name: 'ads', source: 'release', action: 'block'), throwsA(isA<StoreError>()));
    final work = await repo.addProfile('Work');
    await repo.addRule(profileId: work.id, name: 'Ads', source: 'release', action: 'direct');
    expect(await own('p1'), hasLength(1));
    expect(await own(work.id), hasLength(1));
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

  test('usage counts a slot sent twice once, folds the days that are over, and adds up by app, site or server', () async {
    final day = DateTime(2026, 3, 10), next = DateTime(2026, 3, 11);
    UsageRow row(DateTime at, String app, String site, String server, int down) => UsageRow(slot: usageSlotOf(at), app: app, site: site, server: server, up: 1, down: down);
    final morning = row(day.add(const Duration(hours: 9)), 'a', 'x.com', 's1', 100);
    await repo.mergeUsage([row(day, 'a', 'x.com', 's1', 10), morning, row(day.add(const Duration(hours: 23, minutes: 30)), 'b', 'x.com', usageDirect, 5)]);
    await repo.mergeUsage([row(day.add(const Duration(hours: 23, minutes: 30)), 'b', 'x.com', usageDirect, 7)]); // still filling
    expect(await db.select(db.usageRows).get(), hasLength(3));
    await repo.mergeUsage([row(next, 'a', 'y.com', 's1', 1000)]);
    await repo.mergeUsage([morning, row(next, 'a', 'y.com', 's1', 1000)]); // an answer asked for before the day was folded
    final noon = usageSlotOf(DateTime(2026, 3, 10, 12));
    expect({for (final r in await db.select(db.usageRows).get()) (r.slot, r.app, r.site, r.down)}, {
      (noon, 'a', 'x.com', 110),
      (noon, 'b', 'x.com', 7),
      (usageSlotOf(next), 'a', 'y.com', 1000),
    });
    Future<List<(String, int)>> by(UsageBy b, DateTime from) async => [for (final t in await repo.usageSince(usageSlotOf(from), b)) (t.key, t.down)];
    expect(await by(UsageBy.app, day), [('a', 1110), ('b', 7)]);
    expect(await by(UsageBy.site, day), [('y.com', 1000), ('x.com', 117)]);
    expect(await by(UsageBy.server, next), [('s1', 1000)]);
    Future<List<(String, int)>> within(DateTime from, UsageBy of, String key, UsageBy b) async => [for (final t in await repo.usageWithin(usageSlotOf(from), of, key, b)) (t.key, t.down)];
    expect(await within(day, UsageBy.app, 'a', UsageBy.site), [('y.com', 1000), ('x.com', 110)]);
    expect(await within(next, UsageBy.app, 'a', UsageBy.site), [('y.com', 1000)]);
    expect(await within(day, UsageBy.site, 'x.com', UsageBy.app), [('a', 110), ('b', 7)]);
    // What has no name is one site, and its addresses are apart within it and within an app.
    await repo.mergeUsage([
      for (final (site, down) in [('192.0.2.1', 30), ('2001:db8::1', 20), ('', 4), ('1.fm', 3), ('*', 2)])
        UsageRow(slot: usageSlotOf(next), app: 'c', site: site, server: 's1', up: 0, down: down),
    ]);
    expect(await by(UsageBy.site, next), [('y.com', 1000), ('', 54), ('1.fm', 3), ('*', 2)]);
    expect(await within(next, UsageBy.site, '', UsageBy.site), [('192.0.2.1', 30), ('2001:db8::1', 20), ('', 4)]);
    expect(await within(next, UsageBy.site, '', UsageBy.app), [('c', 54)]);
    expect(await within(next, UsageBy.app, 'c', UsageBy.site), [('192.0.2.1', 30), ('2001:db8::1', 20), ('', 4), ('1.fm', 3), ('*', 2)]);
    await repo.pruneUsage(usageSlotOf(next));
    expect((await by(UsageBy.site, day)).first, ('y.com', 1000));
    expect(await by(UsageBy.site, day), hasLength(4));
    // The lists have only the most used; a search and one's own total reach the rest.
    await repo.mergeUsage([
      for (var i = 0; i < usageListMax + 10; i++) UsageRow(slot: usageSlotOf(next), app: 'many', site: 'S$i.com', server: 's1', up: 0, down: 100000 - i),
    ]);
    const least = 'S${usageListMax + 9}.com';
    expect(await by(UsageBy.site, next), hasLength(usageListMax));
    expect(await within(next, UsageBy.app, 'many', UsageBy.site), hasLength(usageListMax));
    expect([for (final t in await repo.usageSince(usageSlotOf(next), UsageBy.site)) t.key], isNot(contains(least)));
    expect([for (final t in await repo.usageSince(usageSlotOf(next), UsageBy.site, find: least.toLowerCase())) t.key], [least]);
    expect((await repo.usageTotal(usageSlotOf(next), UsageBy.site, least)).down, 100000 - usageListMax - 9);
    expect((await repo.usageTotal(usageSlotOf(next), UsageBy.site, '')).down, 54);
    expect((await repo.usageTotal(usageSlotOf(next), UsageBy.site, 'gone.com')).total, 0);
    await repo.clearUsage();
    expect(await repo.newestUsage(), isNull);
  });

  group('auto modes', () {
    test('built-in modes are made once per group, the first is chosen, and a custom one can be chosen, changed and removed', () async {
      await repo.ensureAutoModes(null);
      await repo.ensureAutoModes(null);
      var modes = await repo.autoModes();
      expect(modes.length, 6);
      expect(modes.where((m) => m.mode.chosen).single.mode.strategy, 'sticky');
      final id = await repo.saveAutoMode(groupId: null, name: 'Mine', strategy: 'stable', activeCount: 3);
      await repo.chooseAutoMode(id);
      modes = await repo.autoModes();
      expect(modes.where((m) => m.mode.chosen).single.mode.id, id);
      await repo.saveAutoMode(id: id, groupId: null, name: 'Mine 2', strategy: 'gaming');
      expect((await repo.autoModes()).firstWhere((m) => m.mode.id == id).mode.name, 'Mine 2');
      await repo.removeAutoMode(id);
      modes = await repo.autoModes();
      expect(modes.length, 6);
      expect(modes.where((m) => m.mode.chosen).single.mode.strategy, 'sticky');
    });

    test('a built-in mode is read-only, names are unique per group, a subset follows its servers', () async {
      await repo.ensureAutoModes(null);
      final built = (await repo.autoModes()).first.mode;
      expect(() => repo.saveAutoMode(id: built.id, groupId: null, name: 'X', strategy: 'fastest'), throwsA(isA<StoreError>()));
      expect(() => repo.removeAutoMode(built.id), throwsA(isA<StoreError>()));
      await repo.saveAutoMode(groupId: null, name: 'A', strategy: 'fastest');
      expect(() => repo.saveAutoMode(groupId: null, name: 'a', strategy: 'fastest'), throwsA(isA<StoreError>()));
      final s = await add('S1');
      final id = await repo.saveAutoMode(groupId: null, name: 'Sub', strategy: 'fastest', servers: {s.id});
      expect((await repo.autoModes()).firstWhere((m) => m.mode.id == id).servers, {s.id});
      await repo.removeServer(s.id);
      final m = (await repo.autoModes()).firstWhere((m) => m.mode.id == id);
      expect(m.servers, isEmpty);
      expect(m.mode.hasSubset, isTrue); // a subset that lost every server is not "the whole group"
    });

    test('removing a subscription removes its modes', () async {
      final sub = await repo.addSubscription('Sub');
      await repo.ensureAutoModes(sub.id);
      await repo.removeSubscription(sub.id);
      expect((await repo.autoModes()).where((m) => m.mode.subscriptionId == sub.id), isEmpty);
    });
  });

  test('a copied profile has the same rules, order, switches and default route, and is its own', () async {
    final srv = await add('S');
    final a = await repo.addRule(profileId: 'p1', name: 'A', source: 'custom', action: 'direct', spec: '{}');
    final b = await repo.addRule(profileId: 'p1', name: 'B', source: 'import', action: 'tunnel', serverId: srv.id, url: 'https://x.example/l', enabled: false);
    await repo.reorderRules('p1', [b.id, a.id]);
    await repo.setFinalRoute('p1', 'tunnel', srv.id);
    final (copy, ids) = await repo.copyProfile('p1', 'Default copy');
    expect((copy.name, copy.finalAction, copy.finalServerId, copy.position), ('Default copy', 'tunnel', srv.id, 1));
    final from = await repo.rules('p1'), to = await repo.rules(copy.id);
    expect([for (final r in to) r.copyWith(id: '', profileId: '')], [for (final r in from) r.copyWith(id: '', profileId: '')]);
    expect([for (final r in from) ids[r.id]], [for (final r in to) r.id]);
    expect({for (final r in to) r.id}.intersection({for (final r in from) r.id}), isEmpty);
    await repo.removeRule(ids[a.id]!);
    expect(await own('p1'), hasLength(2));
    expect((await repo.addProfile('Next')).id, isNot(copy.id));
  });

  test('a new rule goes with its kind: block, direct, tunnel; what the person put elsewhere stays there', () async {
    var n = 0;
    Future<String> rule(String action) async => (await repo.addRule(profileId: 'p1', name: '$action ${n++}', source: 'custom', action: action)).name;
    Future<List<String>> names() async => [for (final r in await own('p1')) r.name];
    await rule('tunnel');
    await rule('direct');
    await rule('block');
    await rule('tunnel');
    await rule('direct');
    await rule('block');
    expect(await names(), ['block 2', 'block 5', 'direct 1', 'direct 4', 'tunnel 0', 'tunnel 3']);

    // An exception dragged above everything, and one ahead of the direct ones: new rules go under both.
    final ids = {for (final r in await repo.rules('p1')) r.name: r.id};
    final rest = [for (final r in await repo.rules('p1')) if (!{'tunnel 0', 'tunnel 3'}.contains(r.name)) r.id];
    rest.insert(rest.indexOf(ids['block 5']!) + 1, ids['tunnel 3']!);
    await repo.reorderRules('p1', [ids['tunnel 0']!, ...rest]);
    await rule('block');
    await rule('tunnel');
    expect(await names(), ['tunnel 0', 'block 2', 'block 5', 'block 6', 'tunnel 3', 'tunnel 7', 'direct 1', 'direct 4']);

    // Only the exception is there: the first block does not go above it.
    for (final r in await own('p1')) {
      if (r.name != 'tunnel 0') await repo.removeRule(r.id);
    }
    await rule('block');
    expect(await names(), ['tunnel 0', 'block 8']);
    final all = await repo.rules('p1');
    expect({for (final r in all) r.position}.length, all.length);
    expect(all.first.builtin, 'ipv6');
  });

  test('a rule that names sites goes ahead of the built-in rules, by its action; a list goes after them', () async {
    Future<void> rule(String name, String action, {String spec = '{"domain_suffix":["x.example"]}', String? url}) =>
        repo.addRule(profileId: 'p1', name: name, source: 'custom', action: action, spec: spec, url: url);
    await rule('list', 'block', spec: '{}', url: 'https://x.example/a.srs');
    await rule('port', 'direct', spec: '{"port":[443]}');
    await rule('proxy', 'tunnel');
    await rule('direct', 'direct');
    await rule('block', 'block');
    await rule('direct 2', 'direct');
    await rule('both', 'tunnel', spec: '{"mode":"and","domain":["x.example"],"port":[443]}');
    await rule('not', 'tunnel', spec: '{"invert":true,"domain":["x.example"]}');
    final all = [for (final r in await repo.rules('p1')) if (r.builtin == null) r.name else '-${r.builtin}'];
    expect(all.take(7), ['-ipv6', 'block', 'direct', 'direct 2', 'proxy', 'both', '-threats']);
    expect(all.skip(all.length - 3), ['list', 'port', 'not']);
  });

  test('every profile has the built-in rules once, Block IPv6 first, and its own rules after them in the order dragged', () async {
    final work = await repo.addProfile('Work');
    for (final p in ['p1', work.id]) {
      final rules = await repo.rules(p);
      expect(rules.first.builtin, 'ipv6');
      expect([for (final r in rules) r.builtin], containsAll(['ipv6', 'threats', 'lan', 'ads', 'country']));
      expect({for (final r in rules) r.position}.length, rules.length, reason: 'no two rules share a place');
      expect([for (final r in rules) if (r.builtin != null) r.enabled], [for (final r in rules) if (r.builtin != null) const {'threats', 'lan', 'country'}.contains(r.builtin)]);
    }
    final a = await repo.addRule(profileId: 'p1', name: 'A', source: 'custom', action: 'direct');
    final b = await repo.addRule(profileId: 'p1', name: 'B', source: 'custom', action: 'block');
    var ids = [for (final r in await repo.rules('p1')) r.id];
    expect(ids.sublist(ids.length - 2), [b.id, a.id], reason: 'after the built-in ones, block before direct');
    // Dragged: B to the top. Block IPv6 stays first wherever it is sent.
    await repo.reorderRules('p1', [b.id, 'p1-ipv6', ...ids.where((id) => id != b.id && id != 'p1-ipv6')]);
    ids = [for (final r in await repo.rules('p1')) r.id];
    expect(ids.take(2), ['p1-ipv6', b.id]);
    // A built-in one is never removed.
    await repo.removeRule('p1-lan');
    expect(ids, contains('p1-lan'));
    expect([for (final r in await repo.rules('p1')) r.id], contains('p1-lan'));
  });

  test('the final route is per profile, Proxy until changed, and a server it names going away sends it to the active one', () async {
    var p = (await repo.profiles()).single;
    expect([p.finalAction, p.finalServerId], ['tunnel', null]);
    final srv = await add('Exit');
    await repo.setFinalRoute('p1', 'tunnel', srv.id);
    await repo.setFinalRoute((await repo.addProfile('Work')).id, 'direct', srv.id);
    final work = (await repo.profiles()).last;
    expect([work.finalAction, work.finalServerId], ['direct', null], reason: 'only a tunnel names a server');
    await db.customStatement('PRAGMA foreign_keys = ON');
    await repo.removeServer(srv.id);
    p = (await repo.profiles()).first;
    expect([p.finalAction, p.finalServerId], ['tunnel', null]);
  });
}
