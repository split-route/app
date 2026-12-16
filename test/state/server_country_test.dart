import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/net/http.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/store/database.dart' show Server, ServersCompanion;
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';
import 'connection_test.dart' show until;

void main() {
  test('an address lookup that finishes after a test keeps the exit country the test found', () async {
    final h = await harness();
    final c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
    h.service.countriesGate = Completer<void>();
    h.service.countries['s1'] = 'XC';
    final repo = c.read(repoProvider);
    await repo.updateServer('s1', const ServersCompanion(country: Value(''))); // no flag yet: the lookup asks for it
    c.listen(syncProvider, (_, _) {});
    c.listen(serversProvider, (_, _) {});
    Future<String> country() async =>
        (await repo.servers()).firstWhere((s) => s.id == 's1').country;

    await until(
      () => h.service.countriesAsked > 0,
    ); // the address lookup is running
    h.service.exits['s1'] = pb.ExitInfo(
      ip: '2a01:4f8::1',
      country: 'NL',
    ); // a test finished meanwhile
    final end = DateTime.now().add(const Duration(seconds: 5));
    while (await country() != 'NL') {
      if (DateTime.now().isAfter(end)) {
        fail('the exit country was never written');
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    h.service.countriesGate!.complete();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(await country(), 'NL');
  });

  test('a subscription update that changes a server keeps its saved flag', () async {
    final h = await harness();
    final c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
    await c.read(secretsProvider).saveSubscriptionUrl('nord', 'https://sub.example/x');
    final repo = c.read(repoProvider);
    final before = (await repo.servers()).firstWhere((s) => s.id == 's1');
    expect(before.country, 'DE');
    final node = pb.Node(name: before.name, protocol: before.protocol, options: utf8.encode('{"type":"vless","uuid":"new"}'));
    await c.read(serversProvider.notifier).updateSubscription('nord', first: (res: FetchResult(200, Uint8List(0), const {}), parsed: pb.Nodes(nodes: [node])));
    final after = (await repo.servers()).firstWhere((s) => s.id == 's1');
    expect(repo.secrets.withCredentials(after.id, after.protocol, after.options), contains('new'), reason: 'the server was updated');
    expect(after.country, 'DE');
  });

  test('the address lookup asks only for servers with no flag, once, and never changes a saved one', () async {
    final h = await harness();
    final c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
    final repo = c.read(repoProvider);
    await repo.updateServer('s2', const ServersCompanion(country: Value('')));
    h.service.countries.addAll({'s1': 'XC', 's2': 'NL'});
    final asked = <String>[];
    h.service.onCountries = asked.addAll;
    c.listen(syncProvider, (_, _) {});
    c.listen(serversProvider, (_, _) {});
    String of(List<Server> rows, String id) => rows.firstWhere((s) => s.id == id).country;

    await until(() => asked.contains('s2'));
    final end = DateTime.now().add(const Duration(seconds: 3));
    while (of(await repo.servers(), 's2') != 'NL') {
      if (DateTime.now().isAfter(end)) fail('the empty flag was not filled');
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(asked, isNot(contains('s1')), reason: 's1 has a saved flag (DE): never asked');
    expect(of(await repo.servers(), 's1'), 'DE');
    await repo.updateServer('s2', const ServersCompanion(country: Value('')));
    await c.read(serversProvider.notifier).test(ids: ['s1']); // another snapshot push runs the lookup again
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(asked.where((id) => id == 's2'), hasLength(1), reason: 'once per run');
  });
}
