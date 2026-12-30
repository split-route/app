import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/core/platform.dart' show isAndroid;
import 'package:splitroute/domain/deep_link.dart';
import 'package:splitroute/link/daemon_link.dart' show LinkState;
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/commands.dart';
import 'package:splitroute/state/notices.dart';
import 'package:splitroute/state/pause.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/risk_watch.dart';
import 'package:splitroute/state/security.dart';
import 'package:splitroute/state/server_risk.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/state/updates.dart';
import 'package:splitroute/store/database.dart' show ServersCompanion, TrafficBucketsCompanion;

import '../support/harness.dart';

Future<void> until(bool Function() ok, {int ms = 3000}) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('timed out');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

const _plain = '{"type":"trojan","server":"a.example","tls":{"enabled":false}}';
const _insecure = '{"type":"trojan","server":"a.example","tls":{"enabled":true,"insecure":true}}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Harness h;
  late ProviderContainer c;

  Future<void> set(String id, String options) async {
    await (h.db.update(h.db.servers)..where((s) => s.id.equals(id))).write(ServersCompanion(options: Value(options)));
    await until(() => (c.read(serverRowsProvider).value ?? const []).any((s) => s.id == id && s.options == options));
  }

  setUp(() async {
    h = await harness(prefsValues: {'selectedServer': 's1', 'locale': 'en'});
    c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(serverRowsProvider, (_, _) {});
    c.listen(pauseProvider, (_, _) {});
    c.listen(commandsProvider, (_, _) {});
  });

  Phase phase() => c.read(connectionProvider).phase;
  UnsafeServers unsafe() => c.read(unsafeServersProvider.notifier);
  void toggle() => c.read(connectionProvider.notifier).toggle();

  test('the first connect asks; a no leaves the VPN off, a yes connects and is remembered until the risks change', () async {
    await set('s1', _plain);
    toggle();
    expect(c.read(unsafeServersProvider)!.servers.keys, ['s1']);
    expect(c.read(prefsProvider).get(D.vpnOn), isFalse);
    await unsafe().answer(false);
    expect(c.read(unsafeServersProvider), isNull);
    expect(c.read(prefsProvider).get(D.vpnOn), isFalse);

    toggle();
    await unsafe().answer(true);
    await until(() => phase() == Phase.on);
    toggle();
    await until(() => phase() == Phase.off);
    toggle();
    expect(c.read(unsafeServersProvider), isNull, reason: 'agreed to already');
    await until(() => phase() == Phase.on);
    toggle();
    await until(() => phase() == Phase.off);

    await set('s1', _insecure);
    toggle();
    expect(c.read(unsafeServersProvider), isNotNull, reason: 'something else is wrong with it now');
  });

  test('choosing one while connected asks before anything goes through it; while off, connecting does', () async {
    await set('s2', _insecure);
    final servers = c.read(serversProvider.notifier);
    await servers.select('s2');
    expect(c.read(unsafeServersProvider), isNull);
    expect(c.read(prefsProvider).get(D.selectedServer), 's2');
    await servers.select('s1');
    toggle();
    await until(() => phase() == Phase.on);
    await servers.select('s2');
    expect(c.read(unsafeServersProvider), isNotNull);
    expect(c.read(prefsProvider).get(D.selectedServer), 's1');
    await unsafe().answer(true);
    await until(() => c.read(prefsProvider).get(D.selectedServer) == 's2');
  });

  test('Auto asks once for all it can move to', () async {
    await set('s2', _insecure);
    await set('s4', _plain);
    await set('a2', _plain); // another group's
    await c.read(serversProvider.notifier).selectAuto('nord');
    toggle();
    expect(c.read(unsafeServersProvider)!.servers.keys, unorderedEquals(['s2', 's4']));
    await unsafe().answer(true);
    await until(() => c.read(prefsProvider).get(D.vpnOn));
    expect(unsafe().open(['s2', 's4', 'a2']).keys, ['a2']);
  });

  test('what connects by itself does not ask', () async {
    await set('s1', _plain);
    expect(await c.read(connectionProvider.notifier).connectByItself(), isTrue);
    expect(c.read(unsafeServersProvider), isNull);
    await until(() => phase() == Phase.on);
  });

  test('a command and a test say that the app is asking, and do not wait', () async {
    await set('s1', _plain);
    final said = await c.read(commandsProvider.notifier).run((action: AppAction.connect, name: '', minutes: 0)).timeout(const Duration(seconds: 5));
    expect(said, contains('not safe'));
    await unsafe().answer(false);
    await c.read(serversProvider.notifier).test(serverId: 's2').timeout(const Duration(seconds: 2));
    expect(c.read(unsafeServersProvider), isNotNull);
    expect(c.read(serversProvider).testing, isEmpty);
  });

  group('the person is told of a server in use that is not safe', () {
    List<NoticeText> told() => [for (final n in c.read(noticesProvider)) if (n.notice == Notice.unsafeServer) n];
    Future<void> rest() => Future<void>.delayed(const Duration(milliseconds: 100));
    Future<void> connect() async {
      expect(await c.read(connectionProvider.notifier).connectByItself(), isTrue);
      await until(() => phase() == Phase.on);
    }

    test('when it changes under the connection, once, and again for something else', () async {
      c.listen(riskWatchProvider, (_, _) {});
      await connect();
      await set('s2', _plain);
      await rest();
      expect(told(), isEmpty, reason: 'not the one in use');
      await set('s1', _plain);
      await until(() => told().isNotEmpty);
      expect(told().single.body, contains('not encrypted'));

      c.read(noticesProvider.notifier).shown(Notice.unsafeServer);
      c.invalidate(riskWatchProvider); // as after a restart
      await rest();
      expect(told(), isEmpty);
      await set('s1', _insecure);
      await until(() => told().isNotEmpty);
      await set('s1', '{"type":"trojan","server":"a.example","tls":{"enabled":true}}');
      await until(() => told().isEmpty);
    });

    test('when the app connected by itself, which does not ask', () async {
      await set('s1', _plain);
      c.listen(riskWatchProvider, (_, _) {});
      await rest();
      expect(told(), isEmpty, reason: 'nothing goes through it yet');
      await connect();
      await until(() => told().isNotEmpty);
    });

    test('not of one they agreed to, nor with the notices off', () async {
      await set('s1', _plain);
      c.listen(riskWatchProvider, (_, _) {});
      toggle();
      await unsafe().answer(true);
      await until(() => phase() == Phase.on);
      await rest();
      expect(told(), isEmpty);
      await c.read(prefsProvider.notifier).set(K.riskNotice, false);
      await set('s1', _insecure);
      await rest();
      expect(told(), isEmpty);
      await c.read(prefsProvider.notifier).set(K.riskNotice, true);
      await until(() => told().isNotEmpty);
    });
  });

  test('the security check follows the setup', () async {
    c.listen(securityProvider, (_, _) {});
    int? count(SecurityCheck k) => c.read(securityProvider).firstWhere((r) => r.check == k).count;
    await set('s1', _plain);
    await until(() => count(SecurityCheck.servers) == 1);
    await c.read(secretsProvider).saveSubscriptionUrl('nord', 'http://a.example/sub');
    await until(() => count(SecurityCheck.subscriptions) == 1);
    expect(count(SecurityCheck.killSwitch), 1);
    expect(count(SecurityCheck.threats), 1, reason: 'the rule is on, but its lists were never downloaded');
    await c.read(prefsProvider.notifier).set(K.killSwitch, true);
    expect(count(SecurityCheck.killSwitch), 0);
    expect(count(SecurityCheck.proxy), isNull, reason: 'it is not shared, so it needs no login');
    await c.read(prefsProvider.notifier).set(D.proxyShare, true);
    await c.read(prefsProvider.notifier).set(D.proxyAuth, false);
    expect(count(SecurityCheck.proxy), 1);
    await c.read(prefsProvider.notifier).set(D.proxyMode, true);
    expect(count(SecurityCheck.killSwitch), isNull, reason: 'the local proxy has no tunnel to guard');
  });

  test('the security check says nothing of what it could not look at', () async {
    c.listen(securityProvider, (_, _) {});
    bool has(SecurityCheck k) => c.read(securityProvider).any((r) => r.check == k);
    expect(c.read(updateProvider).checked, isFalse);
    expect(has(SecurityCheck.app), isFalse);
    expect(c.read(syncProvider).link, isNot(LinkState.up));
    expect(has(SecurityCheck.service), isFalse);
    await until(() => c.read(syncProvider).link == LinkState.up);
    expect(has(SecurityCheck.service), !isAndroid);
  });

  test('Block IPv6 and threat protection are one switch for every profile, a new one too', () async {
    c.listen(rulesProvider, (_, _) {});
    final n = c.read(rulesProvider.notifier), first = c.read(prefsProvider).get(D.profile);
    Future<(bool, bool, String)> of(String p) async {
      final rows = await h.db.select(h.db.rules).get();
      final threats = rows.firstWhere((r) => r.id == '$p-threats');
      return (rows.firstWhere((r) => r.id == '$p-ipv6').enabled, threats.enabled, threats.action);
    }

    await (h.db.delete(h.db.profiles)..where((p) => p.id.isNotValue(first))).go(); // the seeded one has the id a new one gets
    await n.setEnabled('$first-ipv6', true);
    await n.setEnabled('$first-threats', false);
    await n.addProfile('Work');
    final work = c.read(prefsProvider).get(D.profile);
    expect(work, isNot(first));
    expect(await of(work), (true, false, 'block'));
    await n.setAction('$first-threats', RuleAction.direct);
    await n.setEnabled('$work-ipv6', false);
    await n.setEnabled('$work-threats', true);
    expect([await of(first), await of(work)], [(false, true, 'block'), (false, true, 'block')]);
    // The downloads it started end (offline) before the test does.
    await until(() {
      final rules = c.read(rulesProvider).rules;
      return rules.any((r) => r.id == '$work-threats' && r.problem != null) && rules.every((r) => r.progress == null);
    });
  });

  test('DNS bypass is off until it is turned on, and reaches the service', () async {
    toggle();
    await until(() => h.service.applied?.vpn ?? false);
    expect(h.service.applied!.blockDnsBypass, isFalse);
    unawaited(c.read(prefsProvider.notifier).set(K.blockDnsBypass, true));
    await until(() => h.service.applied!.blockDnsBypass);
  });

  test('statistics older than three months go, with the recording off and no service to ask', () async {
    h.service.down = true;
    await c.read(prefsProvider.notifier).set(K.statistics, false);
    int bucket(int days) => DateTime.now().subtract(Duration(days: days)).millisecondsSinceEpoch ~/ 300000;
    await h.repo.mergeTraffic([
      for (final days in [100, 80])
        TrafficBucketsCompanion(bucket: Value(bucket(days)), directDown: const Value(1), directUp: const Value(1), proxyDown: const Value(1), proxyUp: const Value(1), peakDown: const Value(1), peakUp: const Value(1)),
    ]);
    c.listen(trafficLogProvider, (_, _) {});
    var left = <int>[];
    for (var i = 0; i < 50 && left.length != 1; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      left = [for (final b in await h.repo.trafficSince(0)) b.bucket];
    }
    expect(left, [bucket(80)]);
  });
}
