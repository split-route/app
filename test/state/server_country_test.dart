import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/services.dart';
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
    c.listen(syncProvider, (_, _) {});
    c.listen(serversProvider, (_, _) {});
    final repo = c.read(repoProvider);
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
      if (DateTime.now().isAfter(end))
        fail('the exit country was never written');
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    h.service.countriesGate!.complete();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(await country(), 'NL');
  });
}
