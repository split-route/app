import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';
import '../domain/auto_connect.dart';
import 'background.dart';
import 'connection.dart';
import 'native_events.dart' show l10nFor;
import 'prefs.dart';
import 'services.dart';

/// Connects on a network the person doesn't trust and disconnects on one they do. It acts once per stay on a network, so what the person
/// does by hand holds until the network changes. Held by main(); on Android the system side also starts the app for it (WatchService).
class AutoConnectNotifier extends Notifier<void> {
  @override
  void build() {
    final native = ref.read(nativeProvider);
    final sub = native.network.listen((_) => unawaited(check()));
    ref.onDispose(sub.cancel);
    ref.listen(prefsProvider.select((p) => p.get(K.autoConnect)), (was, on) {
      if (on || was != null) unawaited(native.watchChanged());
      // Turned on now, it acts on the network the device is on, whatever was decided for it before.
      if (was != null) unawaited(_again());
    }, fireImmediately: true);
    ref.listen(prefsProvider.select((p) => p.get(K.autoConnectMobile)), (_, _) => unawaited(_again()));
    ref.listen(prefsProvider.select((p) => p.get(K.trustedNetworks)), (_, _) => unawaited(check()));
    unawaited(check());
  }

  Future<void> _again() async {
    await ref.read(prefsProvider.notifier).set(D.autoNetwork, '');
    await check();
  }

  bool _trusted(NetworkNow n) => isTrusted(parseTrusted(ref.read(prefsProvider).get(K.trustedNetworks)), n);

  /// Whether auto-connect keeps the VPN off here: "Always on" then leaves it off too.
  Future<bool> keepsOff() async => ref.read(prefsProvider).get(K.autoConnect) && _trusted(await ref.read(nativeProvider).networkNow());

  Future<void>? _running;
  bool _more = false;

  /// One at a time; a change that comes while one runs is looked at after it.
  Future<void> check() {
    if (_running != null) _more = true;
    return _running ??= _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _more = false;
      await _check();
    } while (_more && ref.mounted);
  }

  Future<void> _check() async {
    Prefs p() => ref.read(prefsProvider);
    // The Mac's hourly update runs out of sight for a minute: it leaves the connection alone.
    if (!p().get(K.autoConnect) || (isDesktop && ref.read(backgroundProvider))) return;
    if (p().get(D.pausedUntil) != 0) return; // the person said how long it stays off
    final native = ref.read(nativeProvider);
    var n = await native.networkNow();
    // Just joined, the address may not be known yet: a trusted network must not connect for that.
    for (var i = 0; i < 3 && n.kind == 'wifi' && n.key.isEmpty; i++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!ref.mounted) return;
      n = await native.networkNow();
    }
    if (!ref.mounted || n.kind.isEmpty) return;
    final trusted = _trusted(n), stay = networkStay(n, trusted: trusted);
    if (!p().get(K.autoConnect) || stay == p().get(D.autoNetwork)) return;
    final wants = autoConnectWants(n, trusted: trusted, mobile: p().get(K.autoConnectMobile), holdOn: p().get(K.killSwitch) && !p().get(D.proxyMode));
    // Another app's VPN is the person's own choice: it is neither ended nor complained about, and this network is looked at again later.
    if (wants == true && !p().get(D.proxyMode) && await native.otherVpn()) return;
    if (!ref.mounted) return;
    final prefs = ref.read(prefsProvider.notifier);
    await prefs.set(D.autoNetwork, stay);
    if (wants == null || wants == p().get(D.vpnOn)) return;
    final l = l10nFor(p().get(K.locale));
    if (wants) {
      if (!await ref.read(connectionProvider.notifier).connectByItself()) await native.notify(l.autoConnectFailed, l.autoConnectFailedTap);
    } else {
      await prefs.set(D.vpnOn, false);
      await native.notify(l.autoConnectOff, l.autoConnectOffDesc);
    }
  }
}

final autoConnectProvider = NotifierProvider<AutoConnectNotifier, void>(AutoConnectNotifier.new);
