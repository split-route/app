import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/snapshot_builder.dart' show Secret;
import 'package:splitroute/domain/warp.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/state/warp.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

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

  test('.local names are asked of the local network unless the person turned that off', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.read(connectionProvider.notifier).toggle();
    await until(() => h.service.applied?.vpn == true);
    expect(h.service.applied!.dns.mdns, isTrue);
    await c.read(prefsProvider.notifier).set(K.mdns, false);
    await until(() => !h.service.applied!.dns.mdns);
  });

  test('a server that needs a sign-in shows as failed with that reason, not as connecting', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    unawaited(c.read(prefsProvider.notifier).set(D.selectedServer, 'h2')); // Office OpenVPN, needs auth
    c.read(connectionProvider.notifier).toggle();
    await until(() => c.read(connectionProvider).phase == Phase.failed);
    expect(c.read(connectionProvider).error, 'needs_auth');
  });

  test('no sign-in asks for one when connecting; one not remembered lasts that connection only', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(signInRequestProvider, (_, _) {});
    unawaited(c.read(prefsProvider.notifier).set(D.selectedServer, 'h2')); // Office OpenVPN, needs auth, none saved
    c.read(connectionProvider.notifier).toggle();
    await until(() => c.read(signInRequestProvider) == 'h2');
    expect(c.read(signInRequestProvider.notifier).rejected, isFalse);
    c.read(signInRequestProvider.notifier).clear();

    await c.read(secretsProvider).saveServer('h2', const Secret(username: 'u', password: 'p'), remember: false);
    c.read(connectionProvider.notifier).retry();
    await until(() => c.read(connectionProvider).phase == Phase.on);

    c.read(connectionProvider.notifier).toggle(); // off
    await until(() => c.read(connectionProvider).phase == Phase.off);
    c.read(connectionProvider.notifier).toggle(); // on again: asked again
    await until(() => c.read(signInRequestProvider) == 'h2');
    expect(c.read(secretsProvider).serverSecret('h2'), isNull);
  });

  test('a refusal the person did not start (a reconnect) asks too, in the OpenVPN wording of an older service', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(signInRequestProvider, (_, _) {});
    await c.read(secretsProvider).saveServer('h2', const Secret(username: 'u', password: 'old'));
    h.service
      ..refusedPassword = 'old'
      ..refusedError = 'authentication failed: terminal (auth-retry none)';
    unawaited(c.read(prefsProvider.notifier).set(D.selectedServer, 'h2'));
    unawaited(c.read(prefsProvider.notifier).set(D.vpnOn, true)); // no attempt of the person's
    await until(() => c.read(signInRequestProvider) == 'h2');
    expect(c.read(connectionProvider).error, 'auth_refused');
  });

  test('a refused sign-in asks for a new one after each attempt of the person, and the saved one stays', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(signInRequestProvider, (_, _) {});
    await c.read(secretsProvider).saveServer('h2', const Secret(username: 'u', password: 'old'));
    h.service.refusedPassword = 'old';
    unawaited(c.read(prefsProvider.notifier).set(D.selectedServer, 'h2'));
    c.read(connectionProvider.notifier).toggle();
    await until(() => c.read(signInRequestProvider) == 'h2');
    expect(c.read(connectionProvider).error, 'auth_refused');
    c.read(signInRequestProvider.notifier).clear();

    // Not asked for: a status read later says the same, and nothing asks again.
    c.read(syncProvider.notifier).sync.markDirty();
    await c.read(syncProvider.notifier).sync.poll();
    expect(c.read(signInRequestProvider), isNull);
    expect(c.read(secretsProvider).serverSecret('h2')?.password, 'old', reason: 'kept: the account may be fixed on the server');

    // Retry with the same sign-in, still refused: asked again.
    c.read(connectionProvider.notifier).retry();
    await until(() => c.read(signInRequestProvider) == 'h2');
    c.read(signInRequestProvider.notifier).clear();

    // Fixed on the server's side: Retry sends the same sign-in and connects.
    h.service.refusedPassword = null;
    c.read(connectionProvider.notifier).retry();
    await until(() => c.read(connectionProvider).phase == Phase.on);
    expect(h.service.applied!.tunnels.firstWhere((t) => t.id == 'h2').password, 'old');
    expect(c.read(signInRequestProvider), isNull);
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

  test('a service that goes quiet is waited for before it is called gone', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.read(connectionProvider.notifier).toggle();
    await until(() => c.read(connectionProvider).phase == Phase.on);
    final sync = c.read(syncProvider.notifier).sync;
    h.service.down = true;
    await sync.poll();
    final since = sync.state.downSince;
    await sync.poll();
    expect(since, isNotNull);
    expect(sync.state.downSince, since, reason: 'the wait ends: it is counted from the first silence');
    expect(c.read(connectionProvider).phase, Phase.connecting);
    h.service.down = false;
    await sync.poll();
    expect(sync.state.downSince, isNull);
    await until(() => c.read(connectionProvider).phase == Phase.on);
  });

  test('nothing gets through WARP: it is not called connected, and a deleted device is replaced with the same key', () async {
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(warpRepairProvider, (_, _) {});
    await c.read(secretsProvider).setWarpAccount(const WarpAccount(id: 'dead', token: 'old', type: 'unlimited', tunnel: 'masque', keys: [1], license: 'aaaaaaaa-bbbbbbbb-cccccccc'));
    h.service.warpState = pb.WarpStatus(state: 'connecting');
    final sync = c.read(syncProvider.notifier).sync;
    ConnectionState conn() => c.read(connectionProvider);
    c.read(connectionProvider.notifier).toggle();
    await until(() => h.service.applied?.vpn ?? false);
    await sync.poll();
    expect((conn().phase, conn().error), (Phase.connecting, null));
    h.service.warpState = pb.WarpStatus(state: 'up');
    await sync.poll();
    await until(() => conn().phase == Phase.on);
    // Turned on or changed while connected: not connected until it works. Nothing gets through for another reason: said.
    for (final (state, why, phase, error) in [
      ('connecting', '', Phase.connecting, null),
      ('unknown', 'no_internet', Phase.connecting, 'no_internet'),
      ('unknown', '', Phase.on, null), // an older service says no reason
    ]) {
      h.service.warpState = pb.WarpStatus(state: state, error: why);
      await sync.poll();
      expect((conn().phase, conn().error), (phase, error), reason: '$state $why');
    }
    // Down, on an account Cloudflare knows: said, and nothing is replaced.
    h.service.warpState = pb.WarpStatus(state: 'down', error: 'x');
    await sync.poll();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((conn().phase, conn().error, h.service.warpAsked.length), (Phase.connecting, 'warp_down', 0));
    Future<void> up() async {
      h.service.warpState = pb.WarpStatus(state: 'up');
      await sync.poll();
      await until(() => conn().phase == Phase.on);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    // Its keys refused: the same device gets new ones.
    await up();
    h.service.warpState = pb.WarpStatus(state: 'down', error: 'remote error: tls: unknown certificate');
    await sync.poll();
    await until(() => h.service.warpAsked.isNotEmpty && c.read(warpProvider) == null);
    expect(h.service.warpAsked, ['dead/old/masque/']);
    h.service.warpAsked.clear();
    await up();
    h.service.warpGone = 'dead';
    h.service.warpState = pb.WarpStatus(state: 'down', error: 'x');
    await sync.poll();
    await until(() => c.read(secretsProvider).warpAccount?.id != 'dead' && c.read(warpProvider) == null);
    expect(h.service.warpAsked.last, '//masque/aaaaaaaa-bbbbbbbb-cccccccc');
    expect(c.read(secretsProvider).warpAccount?.license, 'aaaaaaaa-bbbbbbbb-cccccccc');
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
    expect(c.read(rulesProvider).rules.where((r) => r.builtin == null).length, 7);
    expect(c.read(rulesProvider).rules.firstWhere((r) => r.id == 'r5').problem, isNotNull);
  });

  test('a server a rule uses can be removed; the rule goes to the active server', () async {
    c.listen(serverRowsProvider, (_, _) {});
    await until(() => c.read(serverRowsProvider).hasValue);
    final n = c.read(serversProvider.notifier);
    unawaited(n.select('s1'));
    expect(await n.remove('s1'), contains('active server')); // the active server is never deleted
    expect(c.read(serversProvider).servers.any((s) => s.id == 's1'), isTrue);
    unawaited(n.select('s2'));
    final why = await n.remove('s1'); // rule "Streaming" tunnels through it
    expect(why, isNull);
    await until(() => !c.read(serversProvider).servers.any((s) => s.id == 's1'));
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
