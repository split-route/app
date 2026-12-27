import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/auto_connect.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/auto_connect.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

const NetworkNow home = (kind: 'wifi', key: 'aa:00', name: '', id: 'h'), cafe = (kind: 'wifi', key: 'cc:00', name: '', id: 'c');

Future<(FakeNative, ProviderContainer)> setup(NetworkNow now, [Map<String, Object> prefs = const {}]) async {
  final native = FakeNative()..now = now;
  final h = await harness(
    prefsValues: {'selectedServer': 's1', 'autoConnect': true, 'trustedNetworks': encodeTrusted(const [(name: 'Home', keys: ['aa:00'])]), ...prefs},
    native: native,
  );
  final c = ProviderContainer(overrides: [...h.overrides]);
  addTearDown(c.dispose);
  for (final p in [syncProvider, connectionProvider, autoConnectProvider]) {
    c.listen(p, (_, _) {});
  }
  await c.read(autoConnectProvider.notifier).check();
  return (native, c);
}

void main() {
  Future<void> move(FakeNative native, ProviderContainer c, NetworkNow to) async {
    native.now = to;
    native.networkEvents.add(to.id);
    await Future<void>.delayed(Duration.zero);
    await c.read(autoConnectProvider.notifier).check();
  }

  bool on(ProviderContainer c) => c.read(prefsProvider).get(D.vpnOn);

  test('it connects away from home, disconnects there, and says so', () async {
    final (native, c) = await setup(cafe);
    expect(on(c), isTrue);
    await move(native, c, home);
    expect(on(c), isFalse);
    expect(native.notices, hasLength(1));
    await move(native, c, cafe);
    expect(on(c), isTrue);
  });

  test("the person's own choice holds until the network changes, also over a restart of the app", () async {
    final (native, c) = await setup(cafe);
    await c.read(prefsProvider.notifier).set(D.vpnOn, false);
    await move(native, c, cafe);
    expect(on(c), isFalse);
    await move(native, c, home);
    await c.read(prefsProvider.notifier).set(D.vpnOn, true);
    await move(native, c, home);
    expect(on(c), isTrue);

    final (_, again) = await setup(cafe, {'autoNetwork': networkStay(cafe, trusted: false)});
    expect(on(again), isFalse);
  });

  test('the kill switch keeps it on at home; off, the setting does nothing', () async {
    final (_, c) = await setup(home, {'vpnOn': true, 'killSwitch': true});
    expect(on(c), isTrue);
    final (_, off) = await setup(cafe, {'autoConnect': false});
    expect(on(off), isFalse);
    await off.read(prefsProvider.notifier).set(K.autoConnect, true);
    await off.read(autoConnectProvider.notifier).check();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(on(off), isTrue, reason: 'turned on, it acts on the network the device is on');
  });

  test('trusting the network the device is on disconnects at once', () async {
    final (_, c) = await setup(cafe);
    expect(on(c), isTrue);
    await c.read(prefsProvider.notifier).set(K.trustedNetworks, encodeTrusted(addTrusted(const [], 'Cafe', cafe.key)));
    await c.read(autoConnectProvider.notifier).check();
    expect(on(c), isFalse);
  });

  test('"Always on" leaves it off on a trusted network', () async {
    final (native, c) = await setup(home, {'alwaysOn': true});
    expect(await c.read(autoConnectProvider.notifier).keepsOff(), isTrue);
    native.now = cafe;
    expect(await c.read(autoConnectProvider.notifier).keepsOff(), isFalse);
  });

  test("another app's VPN is left alone, without a notice; once it is gone the network is looked at again", () async {
    final (native, c) = await setup(home);
    native.otherVpnUp = true;
    await move(native, c, cafe);
    expect(on(c), isFalse);
    expect(native.notices, isEmpty);
    native.otherVpnUp = false;
    await move(native, c, cafe);
    expect(on(c), isTrue);
  });
}
