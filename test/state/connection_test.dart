import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

Future<void> until(bool Function() ok, {int ms = 3000}) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('timed out');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  late Harness h;
  late ProviderContainer c;

  setUp(() async {
    h = await harness(prefsValues: {'selectedServer': 's1'});
    c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
  });

  test('the switch goes through the sync to the service and the state follows what the service says', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    expect(c.read(connectionProvider).phase, Phase.off);
    c.read(connectionProvider.notifier).toggle();
    await until(() => c.read(connectionProvider).phase == Phase.on);
    expect(h.service.applied!.vpn, isTrue);
    expect(h.service.applied!.selected, 's1');
    expect(h.service.history.where((s) => s.vpn).first.retry, ['*'], reason: 'the user asked: failed servers may be tried again');
    expect(c.read(connectionProvider).since, isNotNull);
    c.read(connectionProvider.notifier).toggle();
    await until(() => c.read(connectionProvider).phase == Phase.off);
    await until(() => h.service.applied!.vpn == false);
    expect(h.service.history.where((s) => s.retry.isNotEmpty), hasLength(1), reason: 'retry goes out once, never with a later change');
  });

  test('a server that needs a sign-in shows as failed with that reason, not as connecting', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.read(prefsProvider.notifier).set(D.selectedServer, 'h2'); // Office OpenVPN, needs auth
    c.read(connectionProvider.notifier).toggle();
    await until(() => c.read(connectionProvider).phase == Phase.failed);
    expect(c.read(connectionProvider).error, 'needs_auth');
  });

  test('a service that is not there is a failure the person can read, and coming back reconnects', () async {
    h.service.down = true;
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.read(connectionProvider.notifier).toggle();
    await until(() => c.read(connectionProvider).error == 'service_down');
    expect(h.service.applied, isNull, reason: 'nothing is pushed before the service answers');
    h.service.down = false;
    c.read(syncProvider.notifier).sync.markDirty();
    await c.read(syncProvider.notifier).sync.poll();
    await until(() => c.read(connectionProvider).phase == Phase.on);
  });

  test('servers and rules come from the store, with the mock content', () async {
    c.listen(serverRowsProvider, (_, _) {});
    c.listen(ruleRowsProvider, (_, _) {});
    c.listen(subscriptionRowsProvider, (_, _) {});
    await until(() => c.read(serverRowsProvider).hasValue && c.read(ruleRowsProvider).hasValue && c.read(subscriptionRowsProvider).hasValue);
    final st = c.read(serversProvider);
    expect(st.servers.length, 15);
    expect(st.servers.firstWhere((s) => s.id == 'a1').cdn, isTrue);
    expect(st.servers.firstWhere((s) => s.id == 's1').flag, '🇩🇪');
    expect(st.servers.firstWhere((s) => s.id == 's1').protocol, 'VLESS · TCP');
    expect(st.subscriptions.map((s) => s.id), ['nord', 'aurora']);
    expect(c.read(rulesProvider).rules.length, 7);
    expect(c.read(rulesProvider).rules.firstWhere((r) => r.id == 'r5').problem, isNotNull);
  });

  test('a server a rule uses can be removed; the rule goes to the active server', () async {
    c.listen(serverRowsProvider, (_, _) {});
    await until(() => c.read(serverRowsProvider).hasValue);
    final n = c.read(serversProvider.notifier);
    n.select('s1');
    expect(await n.remove('s1'), contains('active server')); // the active server is never deleted
    expect(c.read(serversProvider).servers.any((s) => s.id == 's1'), isTrue);
    n.select('s2');
    final why = await n.remove('s1'); // rule "Streaming" tunnels through it
    expect(why, isNull);
    expect(c.read(serversProvider).servers.any((s) => s.id == 's1'), isFalse);
    expect((await c.read(repoProvider).rules('p1')).where((r) => r.name == 'Streaming').single.serverId, isNull);
  });

  test('while Auto is on the connection is judged by the server it moved to, not the saved one', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    await c.read(prefsProvider.notifier).set(D.autoGroup, '-');
    h.service.autoCurrent = 's1';
    c.read(connectionProvider.notifier).toggle();
    await until(() => c.read(connectionProvider).phase == Phase.on);
    // Auto moves to s2: the saved choice s1 now reads disconnected, which must not look like a connection that never comes up.
    h.service.autoCurrent = 's2';
    await c.read(syncProvider.notifier).sync.poll();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(c.read(connectionProvider).phase, Phase.on);
    // And leaving Auto puts the saved choice back in charge.
    await c.read(prefsProvider.notifier).set(D.autoGroup, '');
    h.service.autoCurrent = null;
    await c.read(syncProvider.notifier).sync.poll();
    await until(() => c.read(connectionProvider).phase == Phase.on);
  });
}
