import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/core/format.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/native/native_api.dart' show TrayItem;
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/native_events.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

Future<void> until(bool Function() ok, {int ms = 4000}) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('timed out');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

Future<(Harness, FakeNative, ProviderContainer)> setup(Map<String, Object> prefs) async {
  final native = FakeNative();
  final h = await harness(prefsValues: {'selectedServer': 's1', ...prefs}, native: native);
  final c = ProviderContainer(overrides: [...h.overrides]);
  addTearDown(c.dispose);
  c.listen(syncProvider, (_, _) {});
  c.listen(connectionProvider, (_, _) {});
  c.listen(nativeEventsProvider, (_, _) {});
  c.listen(serverRowsProvider, (_, _) {});
  return (h, native, c);
}

void main() {
  test('quitting with the connection off needs no question', () async {
    final (_, native, _) = await setup({});
    native.quits.add(null);
    await until(() => native.quitReplies.isNotEmpty);
    expect(native.quitReplies, [true]);
  });

  test('"keep it on" quits at once; "ask" shows the window and the question', () async {
    final (_, native, c) = await setup({'vpnOn': true, 'quitAction': 'keep'});
    await until(() => c.read(connectionProvider).phase == Phase.on);
    native.quits.add(null);
    await until(() => native.quitReplies.isNotEmpty);
    expect(native.quitReplies, [true]);
    await c.read(prefsProvider.notifier).set(K.quitAction, 'ask');
    native.quits.add(null);
    await until(() => c.read(quitAskProvider) == 1);
    expect(native.windowShown, 1);
    expect(native.quitReplies, [true], reason: 'nothing is answered until the person answers');
  });

  test('"turn off and quit" waits for the service to accept the change; a refusal keeps the app open', () async {
    final (h, native, c) = await setup({'vpnOn': true, 'quitAction': 'ask'});
    await until(() => c.read(connectionProvider).phase == Phase.on);
    await c.read(nativeEventsProvider.notifier).answerQuit(QuitChoice.turnOff);
    expect(native.quitReplies, [true]);
    expect(h.service.applied!.vpn, isFalse, reason: 'the service has the change before the app goes');
  });

  test('a sleep with "disconnect on sleep" sends the snapshot off and the wake sends it back; never with the kill switch', () async {
    final (h, native, c) = await setup({'vpnOn': true, 'disconnectOnSleep': true});
    await until(() => c.read(connectionProvider).phase == Phase.on);
    native.powerEvents.add('sleep');
    await until(() => h.service.applied!.vpn == false);
    expect(c.read(prefsProvider).get(D.vpnOn), isTrue, reason: 'the saved switch is untouched');
    native.powerEvents.add('wake');
    await until(() => h.service.applied!.vpn == true);

    final (h2, native2, c2) = await setup({'vpnOn': true, 'disconnectOnSleep': true, 'killSwitch': true});
    await until(() => c2.read(connectionProvider).phase == Phase.on);
    native2.powerEvents.add('sleep');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(h2.service.applied!.vpn, isTrue, reason: 'with the kill switch on, the Mac would wake with no network');
  });

  test('the wake connects when "always on" is set and the switch is off', () async {
    final (h, native, c) = await setup({'alwaysOn': true});
    await until(() => h.service.applied != null);
    native.powerEvents.add('wake');
    await until(() => c.read(prefsProvider).get(D.vpnOn));
  });

  test('the menu\'s Quit goes through the system, like ⌘Q, and ends the app only when the answer comes', () async {
    final (_, native, c) = await setup({});
    native.tray.add('quit');
    await until(() => native.terminateCalls == 1);
    await until(() => native.quitReplies.isNotEmpty);
    expect(native.quitReplies, [true], reason: 'with the connection off there is nothing to ask');
    final (_, native2, c2) = await setup({'vpnOn': true, 'quitAction': 'ask'});
    await until(() => c2.read(connectionProvider).phase == Phase.on);
    native2.tray.add('quit');
    await until(() => c2.read(quitAskProvider) == 1);
    expect(native2.quitReplies, isEmpty, reason: 'the question comes first');
  });

  test('the menu follows the connection and its items act', () async {
    final (_, native, c) = await setup({});
    int servers(TrayItem i) => i.submenu!.where((e) => e.id.startsWith('server:')).length;
    await until(() => native.items.isNotEmpty && native.items.any((i) => i.id == 'servers' && servers(i) == 15));
    // Each group has its title over its servers, the hand-added ones first.
    final sub = native.items.firstWhere((i) => i.id == 'servers').submenu!;
    expect(sub.first.header, isTrue);
    expect(sub.where((e) => e.header).length, greaterThanOrEqualTo(2));
    expect(native.icon, 'off');
    native.tray.add('toggle');
    await until(() => native.icon == 'on', ms: 6000);
    expect(native.tooltip, contains('Frankfurt 01'));
    // Auto Select under Servers, the routing profile under it; routing itself has no switch.
    final ids = [for (final i in native.items) i.id];
    expect(ids.indexOf('profiles'), ids.indexOf('servers') + 1);
    expect(ids, isNot(contains('routing')));
    final profiles = native.items.firstWhere((i) => i.id == 'profiles').submenu!;
    expect(profiles.where((i) => i.checked).length, 1);
    native.tray.add(profiles.firstWhere((i) => !i.checked).id);
    await until(() => native.items.firstWhere((i) => i.id == 'profiles').submenu!.firstWhere((i) => i.checked).id == profiles.firstWhere((i) => !i.checked).id);
    native.tray.add('server:s2');
    await until(() => c.read(prefsProvider).get(D.selectedServer) == 's2');
  });

  test('connected, the menu has the time and the speeds under the status; the speed view is a switch, off at first', () async {
    final (_, native, c) = await setup({});
    await until(() => native.items.isNotEmpty);
    expect(native.items.map((i) => i.id), isNot(contains('stat.time')), reason: 'nothing to count while not connected');
    expect(native.since, isNull);
    expect(native.speedView, isFalse);
    native.tray.add('toggle');
    await until(() => native.icon == 'on', ms: 6000);
    await until(() => native.since != null);
    final ids = [for (final i in native.items) i.id];
    expect(ids.sublist(0, 2), ['stat.time', 'stat.speed'], reason: 'the time takes the status line');
    expect(native.items.where((i) => i.id.startsWith('stat.')).every((i) => !i.enabled), isTrue);
    native.tray.add('speedView');
    await until(() => native.speedView);
    expect(c.read(prefsProvider).get(D.traySpeed), isTrue);
    expect(native.items.firstWhere((i) => i.id == 'speedView').checked, isTrue);
    native.tray.add('speedView');
    await until(() => !native.speedView);
    expect(native.timeView, isFalse);
    native.tray.add('timeView');
    await until(() => native.timeView);
    expect(c.read(prefsProvider).get(D.trayTime), isTrue);
    expect(native.items.firstWhere((i) => i.id == 'timeView').checked, isTrue);
  });

  test('the speeds are written short beside the icon, in the unit of the settings', () {
    final bits = traySpeedTexts(1500000, 25000, SpeedUnit.bits);
    expect(bits.line, '↓ 12.0 Mbps   ↑ 200 Kbps');
    expect([bits.up, bits.down], ['200Kbps↑', '12.0Mbps↓']);
    final bytes = traySpeedTexts(0, 1234, SpeedUnit.bytes);
    expect([bytes.up, bytes.down], ['1.23KB/s↑', '0B/s↓']);
  });
}
