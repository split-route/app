import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/platform.dart';
import '../link/daemon_link.dart' show LinkState;
import '../link/service_installer.dart';
import '../models/models.dart';
import 'connection.dart';
import 'native_events.dart' show l10nFor;
import 'prefs.dart';
import 'servers.dart';
import 'services.dart';

const _core = MethodChannel('splitroute/core');

/// Android: keeps the core alive and the VPN's notification true. Android may end the core's process while the app is in the
/// background; whenever the service can't be reached the core is started again (with no tunnel unless the connection is wanted: the
/// snapshot the sync then pushes brings the tunnel back). The VPN's notification follows the connection. While it is up it says which server, since when (the system's own clock) and
/// the speeds, refreshed every 2 seconds; when the connection ends it is removed. Watched at the root.
class AndroidNotificationNotifier extends Notifier<void> {
  Timer? _timer;
  String _sent = 'off';
  DateTime _revived = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void build() {
    if (!isAndroid) return;
    ref.onDispose(() => _timer?.cancel());
    ref.listen(connectionProvider.select((c) => (c.phase, c.since)), (_, _) => _sync(), fireImmediately: false);
    ref.listen(serversProvider.select((s) => s.selected?.name), (_, _) => _sync());
    ref.listen(syncProvider.select((s) => s.link), (_, link) {
      if (link == LinkState.down) unawaited(_revive());
    });
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_revive(force: true)));
    ref.onDispose(_lifecycle.dispose);
    unawaited(_revive());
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
      await ServiceInstaller.startCore(ask: false, apiOnly: !ref.read(prefsProvider).get(D.vpnOn), vpn: !ref.read(prefsProvider).get(D.proxyMode));
    } catch (_) {}
  }

  void _sync() {
    _timer?.cancel();
    _timer = null;
    final c = ref.read(connectionProvider);
    if (c.phase == Phase.on) {
      _timer = Timer.periodic(const Duration(seconds: 2), (_) => unawaited(_push()));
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
        final unit = ref.read(prefsProvider).get(K.speedUnit) == 'bytes' ? SpeedUnit.bytes : SpeedUnit.bits;
        final now = DateTime.now().millisecondsSinceEpoch;
        final r = await ref.read(apiProvider).traffic(sinceSpeedMs: now - 5000);
        double avg(Iterable<num> v) => v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;
        text = '↓ ${speedText(avg(r.speeds.map((s) => s.down.toInt())), unit)}   ↑ ${speedText(avg(r.speeds.map((s) => s.up.toInt())), unit)}';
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
        'title': c.phase == Phase.on ? l.trayConnectedTo(name) : l.trayConnecting,
        'text': text,
        'since': c.since?.millisecondsSinceEpoch ?? 0,
      });
    } catch (_) {}
  }
}

final androidNotificationProvider = NotifierProvider<AndroidNotificationNotifier, void>(AndroidNotificationNotifier.new);
