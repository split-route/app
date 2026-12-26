import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/deep_link.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/commands.dart';
import 'package:splitroute/state/pause.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Harness h;
  late ProviderContainer c;
  late CommandsNotifier commands;

  AppCommand cmd(AppAction a, {String name = '', int minutes = 15}) => (action: a, name: name, minutes: minutes);

  setUp(() async {
    h = await harness(prefsValues: {'selectedServer': 's1', 'locale': 'en'});
    c = ProviderContainer(overrides: h.overrides);
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(serverRowsProvider, (_, _) {});
    c.listen(profileRowsProvider, (_, _) {});
    c.listen(pauseProvider, (_, _) {});
    c.listen(commandsProvider, (_, _) {});
    commands = c.read(commandsProvider.notifier);
  });

  test('connect answers once the connection is up; toggle and disconnect turn it off', () async {
    expect(await commands.run(cmd(AppAction.connect)), isNull);
    expect(c.read(connectionProvider).phase, Phase.on);
    expect(commands.status()['connected'], isTrue);
    expect(await commands.run(cmd(AppAction.connect)), isNull, reason: 'on already: it stays on');
    expect(c.read(connectionProvider).phase, Phase.on);
    expect(await commands.run(cmd(AppAction.toggle)), isNull);
    expect(c.read(connectionProvider).phase, Phase.off);
    expect(await commands.run(cmd(AppAction.toggle)), isNull);
    expect(await commands.run(cmd(AppAction.disconnect)), isNull);
    expect(h.service.applied!.vpn, isFalse);
  });

  test('a connection that fails says why', () async {
    await c.read(prefsProvider.notifier).set(D.selectedServer, 'h2'); // needs a sign-in, none saved
    expect(await commands.run(cmd(AppAction.connect)), isNotNull);
  });

  test('a pause needs a connection, and disconnect ends it for good', () async {
    expect(await commands.run(cmd(AppAction.pause)), 'Not connected');
    await commands.run(cmd(AppAction.connect));
    expect(await commands.run(cmd(AppAction.pause, minutes: 30)), isNull);
    expect(c.read(pauseProvider), isNotNull);
    expect(commands.asks(cmd(AppAction.disconnect)), isTrue, reason: 'it would keep the VPN from coming back');
    await commands.run(cmd(AppAction.disconnect));
    expect(c.read(pauseProvider), isNull);
  });

  test('a server and a profile are found by name, whatever the case', () async {
    final server = (await c.read(serverRowsProvider.future)).firstWhere((s) => s.id != 's1' && !s.needsAuth);
    expect(await commands.run(cmd(AppAction.server, name: server.name.toUpperCase())), isNull);
    expect(c.read(prefsProvider).get(D.selectedServer), server.id);
    final profile = (await c.read(profileRowsProvider.future)).last;
    expect(await commands.run(cmd(AppAction.profile, name: profile.name)), isNull);
    expect(c.read(prefsProvider).get(D.profile), profile.id);
    expect(await commands.run(cmd(AppAction.server, name: 'nowhere')), isNotNull);
    expect(c.read(prefsProvider).get(D.selectedServer), server.id);
  });

  test('a link asks before it takes the protection away or moves the traffic, and only then', () async {
    bool asks(AppAction a) => commands.asks(cmd(a, name: 'x'));
    expect([asks(AppAction.disconnect), asks(AppAction.toggle), asks(AppAction.connect), asks(AppAction.server), asks(AppAction.profile)], [false, false, false, true, true]);
    await commands.run(cmd(AppAction.connect));
    expect([asks(AppAction.disconnect), asks(AppAction.toggle), asks(AppAction.pause), asks(AppAction.updateSubs), asks(AppAction.test)], [true, true, true, false, false]);
  });
}
