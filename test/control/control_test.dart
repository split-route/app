import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dart_mcp/stdio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/control/action.dart';
import 'package:splitroute/control/approvals.dart';
import 'package:splitroute/control/control.dart';
import 'package:splitroute/control/server.dart';
import 'package:splitroute/control/settings.dart';
import 'package:splitroute/control/undo.dart';
import 'package:splitroute/domain/snapshot_builder.dart' show Secret;
import 'package:splitroute/link/daemon_link.dart' show LinkState;
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/backup.dart' show supportDirProvider;
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/store/database.dart' show ThreatRowsCompanion;
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Harness h;
  late FakeNative native;
  late ProviderContainer c;
  late List<Ask> asked;
  bool? answer;

  Future<Object?> call(String name, [Args args = const {}]) => c.read(controlProvider).call(name, args, client: 'test');
  Future<Object?> result(String name, [Args args = const {}]) async => ((await call(name, args))! as Map)['result'];
  T pref<T>(PrefKey<T> k) => c.read(prefsProvider).get(k);

  setUp(() async {
    native = FakeNative();
    h = await harness(prefsValues: {'selectedServer': 's1', 'locale': 'en'}, native: native);
    c = ProviderContainer(overrides: h.overrides);
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    asked = [];
    answer = true;
    c.listen(approvalsProvider, (_, a) {
      if (a == null) return;
      asked.add(a.ask);
      if (answer case final yes?) c.read(approvalsProvider.notifier).answer(a, yes);
    });
    await c.read(syncProvider.notifier).sync.poll();
    expect(c.read(syncProvider).link, LinkState.up);
  });

  test('every action has a schema of its own name, and every setting reads back what it takes', () async {
    expect({for (final a in controlActions) a.name}.length, controlActions.length);
    for (final a in controlActions) {
      expect(jsonDecode(jsonEncode(a.schema)), isA<Map<String, dynamic>>(), reason: a.name);
      expect(a.properties.keys, containsAll(a.required), reason: a.name);
    }
    expect({for (final s in controlSettings) s.key}.length, controlSettings.length);
    final ref = c.read(Provider((ref) => ref));
    for (final s in controlSettings.where((s) => !s.secret && s.key != 'launch_at_login')) {
      expect(() => s.check(ref, s.get(ref)!), returnsNormally, reason: s.key);
    }
  });

  test('blocked threats are private: they say which sites were asked for', () async {
    await expectLater(call('list_threats'), throwsA(isA<ControlError>()));
    await c.read(prefsProvider.notifier).set(K.controlPrivate, true);
    final now = DateTime.now().millisecondsSinceEpoch;
    await h.db.into(h.db.threatRows).insert(ThreatRowsCompanion.insert(id: 'a', app: '/usr/bin/curl', site: 'bad.example', port: 443, attempts: 3, first: now - 5, last: now));
    final got = (await call('list_threats'))! as List;
    expect(got.single, allOf(containsPair('site', 'bad.example'), containsPair('attempts', 3), containsPair('browser', false)));
  });

  test('connect needs no question; disconnect asks, and a no leaves it on', () async {
    await call('connect');
    expect(c.read(connectionProvider).phase, Phase.on);
    expect(asked, isEmpty);
    answer = false;
    await expectLater(call('disconnect'), throwsA(isA<ControlError>()));
    expect(native.windowShown, 1, reason: 'the question needs the window');
    expect(c.read(connectionProvider).phase, Phase.on);
    answer = true;
    await call('disconnect');
    expect(asked.last.kind, AskKind.disconnect);
    expect(c.read(connectionProvider).phase, Phase.off);
  });

  test('what was changed is undone unless it is kept, and a change of the person stays', () async {
    final name = (await h.repo.servers()).firstWhere((s) => s.id == 's2').name;
    await call('use_server', {'server': name.toUpperCase(), 'revert_after': 60});
    expect(pref(D.selectedServer), 's2');
    expect(c.read(undoProvider).at, isNotNull);
    await call('undo_changes');
    expect(pref(D.selectedServer), 's1');

    await call('use_server', {'server': 's2', 'revert_after': 60});
    await call('keep_changes');
    await call('undo_changes');
    expect(pref(D.selectedServer), 's2');

    await call('use_server', {'server': 's1', 'revert_after': 60});
    await c.read(prefsProvider.notifier).set(D.selectedServer, 's3');
    await call('undo_changes');
    expect(pref(D.selectedServer), 's3');
  });

  test('what the person approved stays, and so does a connection; a change nobody was asked about waits', () async {
    await call('connect');
    expect(c.read(undoProvider).at, isNull, reason: 'the VPN must not go off by itself');
    expect(await call('use_server', {'server': 's2'}), isNot(contains('undone_unless_kept')));
    expect(asked, hasLength(1));
    expect(c.read(undoProvider).at, isNull);
    expect(await call('add_rule', {'name': 'Ads', 'action': 'block', 'match': {'domain_suffix': ['ads.example']}}), contains('undone_unless_kept'));
    expect(asked, hasLength(1));
    expect(c.read(undoProvider).at, isNotNull);
  });

  test('the time runs out by itself, and status says so', () async {
    await c.read(prefsProvider.notifier).set(K.killSwitch, true);
    await call('set_settings', {'values': {'kill_switch': false}, 'revert_after': 1});
    expect(asked.single.details, ['kill_switch: true → false']);
    expect(pref(K.killSwitch), isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(pref(K.killSwitch), isTrue);
    expect((await call('status'))! as Map, contains('last_undone_at'));
  });

  test('rules: block is added without a question, direct asks; a refused one adds nothing', () async {
    final id = ((await result('add_rule', {'name': 'Ads', 'action': 'block', 'match': {'domain_suffix': ['ads.example']}, 'position': 1, 'revert_after': 0}))! as Map)['id']! as String;
    expect(asked, isEmpty);
    expect(((await call('get_rule', {'rule': 'ads'}))! as Map)['match'], {'domain_suffix': ['ads.example']});
    answer = false;
    final before = (await h.repo.rules('p1')).length;
    await expectLater(call('add_rule', {'name': 'Bank', 'action': 'direct', 'match': {'domain_suffix': ['bank.example']}}), throwsA(isA<ControlError>()));
    expect((await h.repo.rules('p1')).length, before);
    expect(asked.single.details, contains('domain_suffix: bank.example'));
    answer = true;
    await call('edit_rule', {'rule': id, 'action': 'direct', 'revert_after': 60});
    expect((await h.repo.rules('p1')).firstWhere((r) => r.id == id).action, 'direct');
    await call('undo_changes');
    expect((await h.repo.rules('p1')).firstWhere((r) => r.id == id).action, 'block');
    await call('remove_rule', {'rule': id});
    expect((await h.repo.rules('p1')).any((r) => r.id == id), isFalse);
  });

  test('a new rule goes by its action and says what it is ahead of; a rule can be moved, and moved back', () async {
    Future<List<String>> own() async => [for (final r in await h.repo.rules('p1')) if (r.name.startsWith('My ')) r.name];
    Future<Map<Object?, Object?>> add(String name, String action) async => (await result('add_rule', {'name': name, 'action': action, 'match': {'domain_suffix': ['x.example']}, 'revert_after': 0}))! as Map;
    await add('My direct', 'direct');
    expect((await add('My block', 'block'))['asked_before'], contains('My direct'));
    expect(await own(), ['My block', 'My direct']);
    final before = [for (final r in await h.repo.rules('p1')) r.id];
    asked.clear();
    await call('move_rule', {'rule': 'my direct', 'position': 2, 'revert_after': 60});
    expect(asked.single.details, ['position: 2']);
    expect((await h.repo.rules('p1'))[1].name, 'My direct');
    await call('undo_changes');
    expect([for (final r in await h.repo.rules('p1')) r.id], before);
  });

  test('settings are all or none, and refuse what the pages refuse', () async {
    await expectLater(call('set_settings', {'values': {'dns_cache': false, 'tun_mtu': 5}}), throwsA(isA<ControlError>()));
    expect(pref(K.dnsCache), K.dnsCache.def);
    for (final bad in [
      {'control': true},
      {'control_private': true},
      {'test_url': 'https://u:p@x.example/'},
      {'dns_servers': ['ftp|1.1.1.1']},
      {'dns_servers': ['1.1.1.1\n8.8.8.8']},
      {'proxy_password': 'short'},
      {'proxy_port': 80},
      {'shortcut_toggle': 'k'},
      {'theme': null},
    ]) {
      await expectLater(call('set_settings', {'values': bad}), throwsA(isA<ControlError>()), reason: '$bad');
    }
    expect(asked, isEmpty);
    await call('set_settings', {'values': {'tun_mtu': 1400, if (Platform.isMacOS) 'shortcut_toggle': 'cmd+opt+k'}, 'revert_after': 0});
    expect(pref(K.tunMtu), 1400);
    expect(h.service.applied!.tun.mtu, 1400, reason: 'the answer comes once the service has it');
  });

  test('the proxy opens to the network with a login, whatever order was given', () async {
    await call('set_settings', {'values': {'proxy_lan': true}});
    expect(pref(D.proxyAuth), isTrue);
    expect(c.read(secretsProvider).proxyPassword, isNotEmpty);
    expect(asked.single.kind, AskKind.settings);
  });

  test('no answer holds a secret', () async {
    final secrets = c.read(secretsProvider);
    await secrets.setProxyPassword('Sup3rSecretProxy');
    await secrets.saveServer('h2', const Secret(username: 'me', password: 'Sup3rSecretServer'));
    for (final s in await h.repo.subscriptions()) {
      await secrets.saveSubscriptionUrl(s.id, 'https://sub.example/Sup3rSecretToken');
    }
    final seen = StringBuffer();
    for (final name in ['status', 'list_servers', 'list_subscriptions', 'list_settings', 'list_rules', 'warp_status']) {
      seen.write(jsonEncode(await call(name)));
    }
    for (final s in await h.repo.servers()) {
      seen.write(jsonEncode(await call('get_server', {'server': s.id})));
    }
    expect('$seen', isNot(contains('Sup3rSecret')));
  });

  test('a server file is added by its path, and nothing in it comes back', () async {
    final dir = Directory.systemTemp.createTempSync('sr');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/Office.ovpn')..writeAsStringSync('client\nremote vpn.example 1194\n<key>\nSup3rSecretKey\n</key>\n<auth-user-pass>\noffice-user\nSup3rPassword\n</auth-user-pass>\n');
    final answer = (await result('add_server_file', {'path': file.path}))! as Map;
    final row = (answer['added'] as List).single as Map;
    expect((row['name'], row['protocol']), ('Office', 'openvpn'));
    expect('$answer ${await call('get_server', {'server': row['id']})}', isNot(contains('Sup3r')));
    final s = h.repo.secrets.serverSecret(row['id']! as String)!;
    expect((s.username, s.password), ('office-user', 'Sup3rPassword'), reason: 'the sign-in in the file is saved, not asked for');

    final other = File('${dir.path}/id_rsa')..writeAsStringSync('Sup3rSecretKey');
    final link = Link('${dir.path}/x.conf')..createSync(other.path);
    final junk = File('${dir.path}/junk.txt')..writeAsStringSync('Sup3rSecretKey');
    for (final path in [other.path, link.path, junk.path, dir.path, '${dir.path}/none.ovpn', 'Office.ovpn']) {
      await expectLater(call('add_server_file', {'path': path}), throwsA(isA<ControlError>().having((e) => e.message, 'message', isNot(contains('Sup3r')))), reason: path);
    }
  });

  test('what was visited needs its own switch', () async {
    for (final a in controlActions.where((a) => a.private)) {
      await expectLater(call(a.name, a.name == 'close_connections' ? {'ids': ['1']} : const {}), throwsA(isA<ControlError>()), reason: a.name);
    }
    await c.read(prefsProvider.notifier).set(K.controlPrivate, true);
    h.service.logLines = ['one', 'two'];
    expect(await call('logs', {'lines': 1}), 'INFO two');

    final now = DateTime.now().millisecondsSinceEpoch;
    h.service.logLines = ['\x1B[31mERROR\x1B[0m[0001] endpoint/openvpn-client[t-s2]: old', 'INFO[0002] outbound/vless[t-s2]: hello', for (var i = 0; i < 3; i++) '\x1B[31mERROR\x1B[0m[0003] outbound/vless[t-s2]: reset', 'ERROR[0004] outbound/vless[t-s22]: other'];
    h.service.logTimes = [now - 3600000, now, now, now, now, now];
    Future<List<String>> logs(Args a) async => (await call('logs', a))!.toString().split('\n');
    expect(await logs({'server': 's2', 'level': 'error', 'minutes': 5}), [endsWith('ERROR outbound/vless[t-s2]: reset (x3)')]);
    expect(await logs({'server': 's2'}), hasLength(3), reason: 's22 is another server');
    expect((await logs(const {})).join(), isNot(contains('\x1B')));
    expect(await logs({'find': 'nowhere'}), ['No line matches.']);
  });

  test('a server says whether it was tried, and what to do when it was not', () async {
    await call('connect');
    final id = ((await result('add_openvpn_server', {'name': 'Work', 'profile': 'client\nremote a.example 1194\nremote b.example 1194\nredirect-gateway def1\nauth-user-pass\n<ca>\nCERT\n</ca>\n'}))! as Map);
    expect((id['engine_accepts'], id['test'], id['credentials_saved']), (true, 'not_tested', false));
    expect((id['notes'] as List).single, contains('redirect-gateway'));
    Future<Map<Object?, Object?>> test(pb.TestResult r) async {
      h.service.results[id['id']! as String] = r;
      return ((await call('test_servers', {'servers': ['Work']}))! as List).single as Map;
    }

    expect(await test(pb.TestResult(error: 'Not loaded', detail: 'it has no sign-in yet')), allOf(containsPair('test', 'not_tested'), containsPair('next', contains('sign_in_server')), isNot(contains('latency_ms'))));
    await call('sign_in_server', {'server': 'Work', 'username': 'u', 'password': 'p'});
    expect(await test(pb.TestResult(error: 'Not loaded')), containsPair('next', contains('older than the app')));
    expect(await test(pb.TestResult(error: 'Failed', detail: 'refused by the server')), allOf(containsPair('test', 'failed'), containsPair('test_error', 'Failed: refused by the server')));
    expect(await test(pb.TestResult(error: 'Timeout')), containsPair('test', 'timeout'));
    expect(await test(pb.TestResult(ms: 90)), allOf(containsPair('test', 'ok'), containsPair('latency_ms', 90), isNot(contains('test_error'))));

    final short = (await call('get_server', {'server': 'Work'}))! as Map;
    expect(short['remotes'], {'count': 2, 'first': ['a.example 1194', 'b.example 1194']});
    expect(short['options'], ['client', 'redirect-gateway def1', 'auth-user-pass']);
    expect(((await call('get_server', {'server': 'Work', 'full': true}))! as Map)['options'], contains('CERT'));
    expect(((await call('list_servers', {'find': 'work'}))! as List), hasLength(1));
  });

  test('use_server says whether the server came up', () async {
    expect(await result('use_server', {'server': 's2'}), containsPair('state', 'not_connected'));
    await call('connect');
    expect(await result('use_server', {'server': 's1'}), allOf(containsPair('state', 'connected'), isNot(contains('next'))));
    h.service.trouble = ('failed', 'no route');
    expect(await result('use_server', {'server': 's3'}), allOf(containsPair('state', 'failed'), containsPair('error', 'no route')));
  });

  test('the kill switch says what it does now', () async {
    Future<Object?> now() async => (((await call('status'))! as Map)['kill_switch'] as Map)['now'];
    expect(await now(), 'not_active');
    await c.read(prefsProvider.notifier).set(K.killSwitch, true);
    await call('connect');
    await c.read(syncProvider.notifier).sync.flush();
    expect(await now(), 'only_the_vpn_gets_out');
  });

  test('a no and no answer are told apart', () async {
    Future<Object?> why(Answer a) => c.read(controlProvider).call('pause', const {}, client: 'x', askThere: (_) async => a).then<Object?>((_) => null, onError: (Object e) => '$e');
    expect(await why(Answer.no), startsWith('declined:'));
    expect(await why(Answer.late), allOf(startsWith('timed_out:'), contains('call it again')));
    expect(await why(Answer.closed), startsWith('dismissed:'));
    expect(asked, isEmpty);
    expect(jsonEncode(await call('recent_changes')), allOf(contains('pause: declined by the person'), contains('pause: not answered')));
  });

  test('recent_changes says what is gone and who did it', () async {
    final names = {for (final s in await h.repo.servers()) s.id: s.name};
    await call('status');
    await pumpEventQueue();
    Future<List<(Object?, Object?)>> log() async => [for (final e in (await call('recent_changes'))! as List) ((e as Map)['by'], e['what'])];
    expect(await log(), isEmpty, reason: 'what was there from the start is no change');
    await call('remove_servers', {'servers': ['s3']});
    expect((await log()).first, ('test, remove_servers', 'server removed: ${names['s3']} (s3)'));
    await h.repo.removeServer('s2');
    await call('undo_changes'); // any change looks first at what happened before it
    expect((await log()).first, ('the person or the app', 'server removed: ${names['s2']} (s2)'));
    await call('add_rule', {'name': 'Ads', 'action': 'block', 'match': {'domain_suffix': ['ads.example']}, 'revert_after': 0});
    expect((await log()).first.$2, startsWith('rule added: Ads'));
    await call('use_profile', {'profile': 'p2'});
    expect([for (final (_, what) in await log()) what], isNot(contains(startsWith('rule removed'))), reason: 'another profile has other rules');
  });

  test('questions come one at a time, and one whose program left is a no', () async {
    answer = null;
    final gone = Completer<void>();
    final n = c.read(approvalsProvider.notifier);
    final a = n.ask('a', const Ask(AskKind.disconnect)), b = n.ask('b', const Ask(AskKind.pause), gone: gone.future);
    await pumpEventQueue();
    expect(c.read(approvalsProvider)!.client, 'a');
    gone.complete();
    expect(await b, Answer.gone);
    n.answer(c.read(approvalsProvider)!, false);
    expect(await a, Answer.no);
    await pumpEventQueue();
    expect(c.read(approvalsProvider), isNull);
  });

  test('a program talks MCP over the socket, which is there only while the switch is on', () async {
    // Short: a socket's path has a limit, and the system's temporary folder is long.
    final dir = Directory('/tmp').createTempSync('sr');
    addTearDown(() => dir.deleteSync(recursive: true));
    final c = ProviderContainer(overrides: [...h.overrides, supportDirProvider.overrideWithValue(dir)]);
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    c.listen(controlServerProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(File(controlSocket(dir)).parent.existsSync(), isFalse);
    await c.read(prefsProvider.notifier).set(K.control, true);
    for (var i = 0; i < 50 && FileSystemEntity.typeSync(controlSocket(dir)) == FileSystemEntityType.notFound; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(c.read(controlServerProvider), isNull);
    expect(FileStat.statSync('${dir.path}/control').mode & 0x3f, 0, reason: 'nobody else may enter the folder');

    final s = await Socket.connect(InternetAddress(controlSocket(dir), type: InternetAddressType.unix), 0);
    addTearDown(s.destroy);
    final lines = StreamIterator(s.cast<List<int>>().transform(utf8.decoder).transform(const LineSplitter()));
    var id = 0;
    Future<Map<String, dynamic>> ask(String method, Map<String, Object?> params) async {
      s.writeln(jsonEncode({'jsonrpc': '2.0', 'id': ++id, 'method': method, 'params': params}));
      while (await lines.moveNext()) {
        final m = jsonDecode(lines.current) as Map<String, dynamic>;
        if (m['id'] == id) return m['result'] as Map<String, dynamic>;
      }
      throw StateError('closed');
    }

    final hello = await ask('initialize', {'protocolVersion': '2025-06-18', 'capabilities': <String, Object?>{}, 'clientInfo': {'name': 'x', 'version': '1'}});
    expect((hello['serverInfo'] as Map)['name'], 'splitroute');
    s.writeln(jsonEncode({'jsonrpc': '2.0', 'method': 'notifications/initialized'}));
    expect((await ask('tools/list', {}))['tools'], hasLength(controlActions.length));
    expect((await ask('tools/call', {'name': 'status', 'arguments': <String, Object?>{}}))['isError'], isNot(true));
    for (final bad in [
      {'name': 'add_rule', 'arguments': {'action': 'nowhere'}},
      {'name': 'pause', 'arguments': {'minutes': '5'}},
      {'name': 'status', 'arguments': {'more': 1}},
      {'name': 'use_server', 'arguments': {'server': 'no such server'}},
    ]) {
      expect((await ask('tools/call', bad))['isError'], isTrue, reason: '$bad');
    }
    await c.read(prefsProvider.notifier).set(K.control, false);
    expect(await lines.moveNext(), isFalse, reason: 'turning it off ends the ones that are open');
  });

  test('a program that can show a question asks the person itself; one that can not leaves it to the app', () async {
    final dir = Directory('/tmp').createTempSync('sr');
    addTearDown(() => dir.deleteSync(recursive: true));
    final server = await ServerSocket.bind(InternetAddress('${dir.path}/s', type: InternetAddressType.unix), 0);
    addTearDown(server.close);
    server.listen((s) => ControlMcp(stdioChannel(input: s, output: s), c.read(controlProvider)));

    /// Asks for a disconnect; the question that came, and whether it was refused.
    Future<(String?, bool)> disconnect(Object? can, Map<String, Object?> reply) async {
      final s = await Socket.connect(server.address, 0);
      addTearDown(s.destroy);
      void send(Map<String, Object?> m) => s.writeln(jsonEncode({'jsonrpc': '2.0', ...m}));
      send({'id': 1, 'method': 'initialize', 'params': {'protocolVersion': '2025-06-18', 'capabilities': {'elicitation': ?can}, 'clientInfo': {'name': 'x', 'version': '1'}}});
      String? question;
      await for (final line in s.cast<List<int>>().transform(utf8.decoder).transform(const LineSplitter())) {
        final m = jsonDecode(line) as Map<String, dynamic>;
        if (m['method'] == 'elicitation/create') {
          question = (m['params'] as Map)['message'] as String;
          send({'id': m['id'], ...reply});
        } else if (m['id'] == 1) {
          send({'method': 'notifications/initialized'});
          send({'id': 2, 'method': 'tools/call', 'params': {'name': 'disconnect', 'arguments': <String, Object?>{}}});
        } else if (m['id'] == 2) {
          return (question, (m['result'] as Map)['isError'] == true);
        }
      }
      throw StateError('closed');
    }

    await call('connect');
    answer = false; // what the app's own question would get
    for (final action in ['decline', 'cancel']) {
      final (question, refused) = await disconnect(<String, Object?>{}, {'result': {'action': action}});
      expect(question, isNotEmpty);
      expect(refused, isTrue, reason: action);
    }
    expect(asked, isEmpty);
    expect(native.windowShown, 0);
    for (final can in [null, {'url': <String, Object?>{}}]) {
      expect(await disconnect(can, const {}), (null, true), reason: '$can');
    }
    expect(asked, hasLength(2), reason: 'the app asked');
    await disconnect({'form': <String, Object?>{}}, {'error': {'code': -32601, 'message': 'no'}});
    expect(asked, hasLength(3), reason: 'it said it could, and could not');
    expect(c.read(connectionProvider).phase, Phase.on);
    final (_, refused) = await disconnect({'form': <String, Object?>{}}, {'result': {'action': 'accept', 'content': <String, Object?>{}}});
    expect(refused, isFalse);
    expect(asked, hasLength(3));
    expect(c.read(connectionProvider).phase, Phase.off);
  });
}
