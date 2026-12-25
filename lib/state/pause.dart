import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';
import 'auto_connect.dart';
import 'background.dart';
import 'connection.dart';
import 'native_events.dart' show l10nFor;
import 'prefs.dart';
import 'services.dart';

/// What a pause can last, in minutes.
const pauseChoices = [5, 15, 30, 60];

/// A pause: the VPN is off and comes back by itself at a time (the state; null: no pause). It is saved, so an app that was closed over
/// it connects when it is next opened. Connecting in any other way ends it. Held by main(); on Android WatchService also wakes the app.
class PauseNotifier extends Notifier<DateTime?> {
  Timer? _timer;
  int _told = 0;

  @override
  DateTime? build() {
    ref.onDispose(() => _timer?.cancel());
    final (until, on) = ref.watch(prefsProvider.select((p) => (p.get(D.pausedUntil), p.get(D.vpnOn))));
    _timer?.cancel();
    if (until != _told) {
      _told = until;
      unawaited(ref.read(nativeProvider).watchChanged());
    }
    if (until == 0) return null;
    if (on) {
      unawaited(Future.microtask(end));
      return null;
    }
    final t = DateTime.fromMillisecondsSinceEpoch(until);
    _arm(t);
    return t;
  }

  /// Looks at the clock at least every 15 s: a timer stands still while the computer sleeps.
  void _arm(DateTime until) {
    final left = until.difference(DateTime.now());
    const most = Duration(seconds: 15);
    _timer = Timer(left.isNegative ? Duration.zero : (left < most ? left : most), () => unawaited(due()));
  }

  Future<void> pause(Duration d) async {
    final prefs = ref.read(prefsProvider.notifier);
    await prefs.set(D.vpnOn, false); // first: a pause with the VPN on is one that has ended
    await prefs.set(D.pausedUntil, DateTime.now().add(d).millisecondsSinceEpoch);
  }

  /// The pause is over and the VPN stays off.
  Future<void> end() async {
    if (ref.mounted) await ref.read(prefsProvider.notifier).set(D.pausedUntil, 0);
  }

  Future<void>? _running;

  /// Connects when the time has come.
  Future<void> due() => _running ??= _due().whenComplete(() => _running = null);

  Future<void> _due() async {
    final until = ref.mounted ? state : null;
    if (until == null) return;
    // The Mac's hourly update runs out of sight for a minute: it leaves the connection alone.
    if (until.isAfter(DateTime.now()) || (isDesktop && ref.read(backgroundProvider))) return _arm(until);
    final off = await ref.read(autoConnectProvider.notifier).keepsOff(); // came to a trusted network meanwhile
    if (!ref.mounted || state != until) return;
    if (!off && !await ref.read(connectionProvider.notifier).connectByItself()) {
      final l = l10nFor(ref.read(prefsProvider).get(K.locale));
      await ref.read(nativeProvider).notify(l.autoConnectFailed, l.pauseFailedTap);
    }
    if (ref.mounted && state == until) await end();
  }
}

final pauseProvider = NotifierProvider<PauseNotifier, DateTime?>(PauseNotifier.new);
