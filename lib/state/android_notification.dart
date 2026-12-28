import 'dart:async';

import 'package:flutter/services.dart' show MethodCall, MethodChannel;
import 'package:flutter/widgets.dart' show AppLifecycleListener, AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/platform.dart';
import '../l10n/app_localizations.dart';
import '../link/daemon_link.dart' show LinkState;
import '../link/service_installer.dart';
import '../models/models.dart';
import 'auto_connect.dart';
import 'automation.dart';
import 'connection.dart';
import 'native_events.dart' show l10nFor;
import 'pause.dart';
import 'prefs.dart';
import 'server_risk.dart' show unsafeServersProvider;
import 'servers.dart';
import 'services.dart';

const _core = MethodChannel('splitroute/core');

/// Android: keeps the core alive and the VPN's notification true. Android may end the core's process while the app is in the
/// background; whenever the service can't be reached the core is started again (with no tunnel unless the connection is wanted: the
/// snapshot the sync then pushes brings the tunnel back). The VPN's notification follows the connection. While it is up it says which server, since when (the system's own clock) and
/// the speeds, refreshed every 2 seconds while the screen is on; when the connection ends it is removed. Also carries out the Quick
/// Settings tile's taps, which reach Dart with or without a screen (the engine outlives the screen while the VPN is on). Held by main().
class AndroidNotificationNotifier extends Notifier<void> {
  Timer? _timer;
  String _sent = 'off';
  bool _screenOn = true;
  DateTime _revived = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void build() {
    if (!isAndroid) return;
    ref.onDispose(() => _timer?.cancel());
    ref.listen(
      connectionProvider.select((c) => (c.phase, c.since)),
      (_, _) => _sync(),
      fireImmediately: false,
    );
    ref.listen(
      serversProvider.select((s) => s.selected?.name),
      (_, _) => _sync(),
    );
    // A sign-in needed or refused while the app is not on screen (the tile's attempt): the app is opened, where the shell asks for one.
    ref.listen(signInRequestProvider, (_, id) {
      if (id == null || WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) return;
      final l = l10nFor(ref.read(prefsProvider).get(K.locale));
      final refused = ref.read(signInRequestProvider.notifier).rejected;
      unawaited(
        _core.invokeMethod<void>('openSignIn', {'title': refused ? l.pillSignInRejected : l.signInTitle, 'text': refused ? l.signInRejectedTap : l.signInNote}).catchError((_) {}),
      );
    });
    void ask(String Function(AppL10n) title, String Function(AppL10n) text) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) return;
      final l = l10nFor(ref.read(prefsProvider).get(K.locale));
      unawaited(_core.invokeMethod<void>('openSignIn', {'title': title(l), 'text': text(l)}).catchError((_) {}));
      // The tile may have raised the VPN, and nothing connects until the person has answered.
      _sent = 'on';
      unawaited(_push());
    }

    ref.listen(warpSetupProvider, (_, then) {
      if (then != null) ask((l) => l.warpSetupTitle, (l) => l.warpSetupTap);
    });
    ref.listen(unsafeServersProvider, (_, q) {
      if (q != null) ask((l) => l.riskAskTitle, (l) => l.riskAskTap);
    });
    ref.listen(syncProvider.select((s) => s.link), (_, link) {
      if (link == LinkState.down) unawaited(_revive());
    });
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_revive(force: true)),
    );
    ref.onDispose(_lifecycle.dispose);
    _core.setMethodCallHandler(_onNative);
    ref.onDispose(() => _core.setMethodCallHandler(null));
    unawaited(_ready());
    unawaited(_revive());
  }

  /// Tells the platform Dart can take the tile's taps (one may be waiting), and learns whether the screen is on. Also learns whether the
  /// notification is already up: Dart may start after it (a restart of the Dart side while connected), and an "off" it believes was
  /// already sent would never be, leaving the notification and the tile on after the connection ends.
  Future<void> _ready() async {
    try {
      _screenOn = await _core.invokeMethod<bool>('ready') ?? true;
      ref.read(navButtonsProvider.notifier).set(await _core.invokeMethod<bool>('navButtons') ?? false);
      if (_sent == 'off' && await ServiceInstaller.vpnActive()) _sent = 'on';
    } catch (_) {}
  }

  Future<void> _onNative(MethodCall c) async {
    switch (c.method) {
      case 'navButtons':
        ref.read(navButtonsProvider.notifier).set(c.arguments == true);
      case 'screen':
        _screenOn = c.arguments == true;
        _sync();
      case 'tile' when c.arguments == 'update': // the system's hourly look found a subscription due
        await ref.read(automationProvider.notifier).update();
      case 'tile' when c.arguments == 'revoked': // another app's VPN took over: still wanted, this one would take it back
        await ref.read(prefsProvider.notifier).set(D.vpnOn, false);
      case 'tile' when c.arguments == 'network':
        await ref.read(autoConnectProvider.notifier).check();
      case 'tile' when c.arguments == 'resume': // a pause has ended
        await ref.read(pauseProvider.notifier).due();
      case 'tile' when c.arguments == 'connect':
        final phase = ref.read(connectionProvider).phase;
        if (phase == Phase.off || phase == Phase.failed) {
          ref.read(connectionProvider.notifier).toggle();
        }
      case 'tile' when '${c.arguments}'.startsWith('pause:'):
        await ref.read(pauseProvider.notifier).pause(Duration(minutes: int.parse('${c.arguments}'.substring(6))));
      case 'tile' when c.arguments == 'disconnect':
        if (ref.read(prefsProvider).get(D.vpnOn)) {
          await ref.read(prefsProvider.notifier).set(D.vpnOn, false);
        } else {
          // Up without the app's word (the tile raised it, and the connect never came): only the notification is left to end.
          _sent = 'on';
          await _push();
        }
    }
  }

  late final AppLifecycleListener _lifecycle;

  /// Starts the core when the service can't be reached (not more than once in 10 seconds). On resume the link is asked again first:
  /// the last reading may be from before the app was put away.
  Future<void> _revive({bool force = false}) async {
    if (force) {
      final s = await ref.read(apiProvider).status();
      if (s != null) return;
    } else if (ref.read(syncProvider).link != LinkState.down) {
      return;
    }
    final now = DateTime.now();
    if (now.difference(_revived) < const Duration(seconds: 10)) return;
    _revived = now;
    try {
      await ServiceInstaller.startCore(
        ask: false,
        apiOnly: !ref.read(prefsProvider).get(D.vpnOn),
        vpn: !ref.read(prefsProvider).get(D.proxyMode),
      );
    } catch (_) {}
  }

  void _sync() {
    _timer?.cancel();
    _timer = null;
    final c = ref.read(connectionProvider);
    if (c.phase == Phase.on && _screenOn) {
      _timer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => unawaited(_push()),
      );
    }
    unawaited(_push());
  }

  Future<void> _push() async {
    final c = ref.read(connectionProvider);
    final l = l10nFor(ref.read(prefsProvider).get(K.locale));
    final name = ref.read(serversProvider).selected?.name ?? '';
    var text = '';
    if (c.phase == Phase.on) {
      try {
        final unit = ref.read(prefsProvider).get(K.speedUnit) == 'bytes'
            ? SpeedUnit.bytes
            : SpeedUnit.bits;
        final now = DateTime.now().millisecondsSinceEpoch;
        final r = await ref.read(apiProvider).traffic(sinceSpeedMs: now - 5000);
        double avg(Iterable<num> v) =>
            v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;
        text =
            '↓ ${speedText(avg(r.speeds.map((s) => s.down.toInt())), unit)}   ↑ ${speedText(avg(r.speeds.map((s) => s.up.toInt())), unit)}';
      } catch (_) {
        // The speeds are a nicety: the notification stays with the server and the clock.
      }
    }
    final phase = switch (c.phase) {
      Phase.on => 'on',
      Phase.connecting => 'connecting',
      _ => 'off',
    };
    // "Off" is sent when the connection ends, never while it was not on: choosing a server just before Connect must not take away
    // the notification the start has just raised.
    if (phase == 'off' && _sent == 'off') return;
    _sent = phase;
    try {
      await _core.invokeMethod<void>('notify', {
        'phase': phase,
        'title': c.phase == Phase.on
            ? l.trayConnectedTo(name)
            : l.trayConnecting,
        'text': text,
        'since': c.since?.millisecondsSinceEpoch ?? 0,
        // The notification's Disconnect and the question it asks first.
        if (phase != 'off') ..._stopQuestion(l, on: phase == 'on'),
      });
    } catch (_) {}
  }

  /// What the tile and the notification's Disconnect ask, as the app's button does (toggleConnection): a pause of some length or, last,
  /// the end. Not connected yet, there is nothing to pause.
  Map<String, Object> _stopQuestion(AppL10n l, {required bool on}) => {
        'stopButton': l.disconnect,
        'stopTitle': on ? l.stopTitle : l.confirmDisconnectTitle,
        'stopCancel': l.cancel,
        'stopActions': [if (on) for (final m in pauseChoices) 'pause:$m', 'disconnect'],
        'stopLabels': [if (on) for (final m in pauseChoices) l.pauseFor(m == 60 ? l.hour1 : l.minutesN(m)), l.disconnect],
      };
}

/// Android: whether the navigation bar has buttons (three-button navigation), from the window's tappable insets: the app draws a
/// background behind them. Gesture navigation, and every other platform, is false.
class NavButtonsNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final navButtonsProvider = NotifierProvider<NavButtonsNotifier, bool>(NavButtonsNotifier.new);

final androidNotificationProvider =
    NotifierProvider<AndroidNotificationNotifier, void>(
      AndroidNotificationNotifier.new,
    );
