import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../domain/server_groups.dart';
import '../l10n/app_localizations.dart';
import '../link/daemon_link.dart';
import '../models/models.dart';
import '../native/native_api.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'app_state.dart';
import 'prefs.dart';
import 'services.dart';

/// Whether the Mac is going to sleep with "disconnect on sleep": the snapshot says off, the saved switch is untouched, and it comes
/// back on wake.
class SuspendedNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final suspendedProvider = NotifierProvider<SuspendedNotifier, bool>(SuspendedNotifier.new);

/// Counts the times the quit question was asked; the shell shows the dialog on each.
class QuitAskNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void ask() => state++;
}

final quitAskProvider = NotifierProvider<QuitAskNotifier, int>(QuitAskNotifier.new);

/// Counts the times a stop needs the kill switch question (from the menu bar item, which has no window of its own to ask in); the
/// shell shows the dialog on each and stops when it is answered yes.
class StopAskNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void ask() => state++;
}

final stopAskProvider = NotifierProvider<StopAskNotifier, int>(StopAskNotifier.new);

enum QuitChoice { cancel, keepOn, turnOff }

/// Launch at login, from the operating system (the one place that knows).
class LaunchAtLoginNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.read(nativeProvider).launchAtLogin();

  /// Null when it worked, else why not.
  Future<String?> set(bool on) async {
    final why = await ref.read(nativeProvider).setLaunchAtLogin(on);
    state = AsyncData(await ref.read(nativeProvider).launchAtLogin());
    return why;
  }
}

final launchAtLoginProvider = AsyncNotifierProvider<LaunchAtLoginNotifier, bool>(LaunchAtLoginNotifier.new);

AppL10n l10nFor(String pref) => lookupAppL10n(localeOf(pref));

/// Everything the operating system tells the app and the app tells it: the menu bar item and its menu, the quit question, sleep and
/// wake, a change of network. Watched at the root so it lives as long as the app.
class NativeEventsNotifier extends Notifier<void> {
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _trayTimer;

  NativeApi get _native => ref.read(nativeProvider);

  @override
  void build() {
    ref.onDispose(() {
      for (final s in _subs) {
        s.cancel();
      }
      _trayTimer?.cancel();
    });
    _subs.addAll([
      _native.trayActions.listen((id) => unawaited(_trayAction(id))),
      _native.quitRequests.listen((_) => unawaited(_quitRequested())),
      _native.power.listen((e) => unawaited(_power(e))),
      // The service pushes a speed a second while its stream is open: written out here, shown by the menu bar item.
      ref.read(syncProvider.notifier).speeds.listen(_speed),
    ]);
    // The menu follows the connection, the servers and the few switches it holds.
    void refresh<T>(T? a, T b) => _scheduleTray();
    ref.listen(connectionProvider, refresh);
    ref.listen(serversProvider.select((s) => (s.servers.length, s.selectedId)), refresh);
    ref.listen(prefsProvider.select((p) => (p.get(D.profile), p.get(K.locale), p.get(D.vpnOn), p.get(D.traySpeed), p.get(D.trayTime))), refresh);
    ref.listen(rulesProvider.select((s) => [for (final x in s.profiles) x.name].join('\u0000')), refresh);
    _scheduleTray();
  }

  void _scheduleTray() {
    _trayTimer?.cancel();
    _trayTimer = Timer(const Duration(milliseconds: 120), _updateTray);
  }

  void _speed(pb.SpeedSample s) {
    if (ref.read(connectionProvider).phase != Phase.on) return;
    final t = traySpeedTexts(s.down.toDouble(), s.up.toDouble(), ref.read(prefsProvider).get(K.speedUnit) == 'bytes' ? SpeedUnit.bytes : SpeedUnit.bits);
    unawaited(_native.setTraySpeed(line: t.line, up: t.up, down: t.down));
  }

  void _updateTray() {
    final p = ref.read(prefsProvider);
    final l = l10nFor(p.get(K.locale));
    final conn = ref.read(connectionProvider);
    final servers = ref.read(serversProvider);
    final sel = servers.selected;
    final status = switch (conn.phase) {
      Phase.on => l.trayConnectedTo(sel?.name ?? ''),
      Phase.connecting => l.trayConnecting,
      _ => l.trayNotConnected,
    };
    _native.setTray(
      icon: switch (conn.phase) {
        Phase.on => 'on',
        Phase.connecting => 'busy',
        Phase.failed => conn.error == 'service_down' ? 'down' : 'problem',
        Phase.off => ref.read(syncProvider).link == LinkState.up ? 'off' : 'down',
      },
      tooltip: status,
      since: conn.phase == Phase.on ? conn.since : null,
      timeTitle: l.trayConnectedTo('{time}'),
      speedView: p.get(D.traySpeed),
      timeView: p.get(D.trayTime),
      items: [
        // Connected, the status line is the time (counted by the native side; the server is in the tooltip and the Servers menu) and
        // the speeds come under it from [_speed].
        if (conn.phase == Phase.on) ...[
          TrayItem('stat.time', status, enabled: false),
          const TrayItem('stat.speed', '', enabled: false),
        ] else
          TrayItem('status', status, enabled: false),
        const TrayItem.separator(),
        TrayItem('toggle', conn.phase == Phase.off || conn.phase == Phase.failed ? l.connect : l.disconnect, enabled: servers.servers.isNotEmpty),
        const TrayItem.separator(),
        TrayItem('servers', l.trayServer, enabled: servers.servers.isNotEmpty, submenu: [
          // A title over each group, like the Servers page; the menu holds at most 60 servers.
          ..._trayServers(servers, l),
        ]),
        TrayItem('profiles', l.trayProfile, submenu: [
          for (final x in ref.read(rulesProvider).profiles) TrayItem('profile:${x.id}', x.name, checked: x.id == p.get(D.profile)),
        ]),
        const TrayItem.separator(),
        TrayItem('speedView', l.traySpeedView, checked: p.get(D.traySpeed), key: 'k'),
        TrayItem('timeView', l.trayTimeView, checked: p.get(D.trayTime), key: 't'),
        const TrayItem.separator(),
        TrayItem('open', l.trayOpen),
        TrayItem('quit', l.trayQuit, key: 'q'),
      ],
    );
  }

  Future<void> _trayAction(String id) async {
    switch (id) {
      case 'toggle':
        final phase = ref.read(connectionProvider).phase;
        if ((phase == Phase.on || phase == Phase.connecting) && ref.read(prefsProvider).get(K.killSwitch) && !ref.read(prefsProvider).get(D.proxyMode)) {
          // Stopping lifts the kill switch's block: the person is asked first, in the window.
          await _native.showWindow();
          ref.read(stopAskProvider.notifier).ask();
        } else {
          ref.read(connectionProvider.notifier).toggle();
        }
      case 'open':
        await _native.showWindow();
      case 'speedView':
        await ref.read(prefsProvider.notifier).set(D.traySpeed, !ref.read(prefsProvider).get(D.traySpeed));
      case 'timeView':
        await ref.read(prefsProvider.notifier).set(D.trayTime, !ref.read(prefsProvider).get(D.trayTime));
      case 'quit':
        // Through the system, like ⌘Q: it asks back (quitRequests) and the answer below ends the app. Replying with no request in
        // flight does nothing, which is why the menu's Quit used to do nothing.
        await _native.terminateApp();
      default:
        if (id.startsWith('server:')) await ref.read(serversProvider.notifier).select(id.substring(7));
        if (id.startsWith('profile:')) ref.read(rulesProvider.notifier).setProfile(id.substring(8));
    }
  }

  // ───────────── quitting

  /// Quitting only closes the app; the service keeps its tunnels up. While the connection is on, the person decides (or the saved
  /// answer does). "Turn off" waits for the service to accept the change before the app goes: never quit over a failure, or the VPN
  /// would stay on with no icon.
  Future<void> _quitRequested({bool fromMenu = false}) async {
    final p = ref.read(prefsProvider);
    if (!p.get(D.vpnOn) || ref.read(syncProvider).link != LinkState.up) return _exit(true, fromMenu);
    switch (p.get(K.quitAction)) {
      case 'keep':
        return _exit(true, fromMenu);
      // With the kill switch on, a stop is never silent: the question follows the answer (the shell asks it).
      case 'disconnect' when !(p.get(K.killSwitch) && !p.get(D.proxyMode)):
        return answerQuit(QuitChoice.turnOff, fromMenu: fromMenu);
      default:
        await _native.showWindow();
        ref.read(quitAskProvider.notifier).ask();
    }
  }

  /// A quit from the menu is the app's own to end; one from the system (⌘Q) is answered to the system.
  Future<void> _exit(bool allow, bool fromMenu) async {
    await _native.replyQuit(allow);
  }

  Future<void> answerQuit(QuitChoice c, {bool fromMenu = false}) async {
    switch (c) {
      case QuitChoice.cancel:
        return _exit(false, fromMenu);
      case QuitChoice.keepOn:
        return _exit(true, fromMenu);
      case QuitChoice.turnOff:
        await ref.read(prefsProvider.notifier).set(D.vpnOn, false);
        final before = ref.read(syncProvider).pushes;
        ref.read(syncProvider.notifier).sync.markDirty();
        final end = DateTime.now().add(const Duration(seconds: 8));
        while (DateTime.now().isBefore(end)) {
          final s = ref.read(syncProvider);
          if (s.pushes > before && s.error == null) return _exit(true, fromMenu);
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        await _native.showWindow();
        await _exit(false, fromMenu);
    }
  }

  // ───────────── sleep and wake

  Future<void> _power(String event) async {
    final p = ref.read(prefsProvider);
    final suspended = ref.read(suspendedProvider.notifier);
    if (event == 'sleep') {
      // Not while the kill switch is on: the service removes its rules when the VPN is off, and the Mac would wake with no network.
      if (p.get(K.disconnectOnSleep) && !(p.get(K.killSwitch) && !p.get(D.proxyMode)) && p.get(D.vpnOn)) {
        suspended.set(true);
        ref.read(syncProvider.notifier).sync.markDirty();
        if (p.get(K.showDisconnectMessage)) await _native.notify('Splitroute', l10nFor(p.get(K.locale)).trayNotConnected);
      }
    } else if (event == 'wake') {
      if (ref.read(suspendedProvider)) {
        suspended.set(false);
        ref.read(syncProvider.notifier).sync.markDirty();
      } else if (p.get(K.alwaysOn) && !p.get(D.vpnOn) && p.get(D.selectedServer).isNotEmpty) {
        // Always on connects when the Mac wakes. Never adds a retry: a failed server stays failed.
        await ref.read(prefsProvider.notifier).set(D.vpnOn, true);
      }
    }
  }
}

final nativeEventsProvider = NotifierProvider<NativeEventsNotifier, void>(NativeEventsNotifier.new);

/// The servers of the tray's submenu: a header per group and the servers under it, 60 in all.
/// The speeds as the menu bar item shows them: [line] in the menu, [up] and [down] beside the icon, short (`1.2Mbps↑`).
({String line, String up, String down}) traySpeedTexts(double down, double up, SpeedUnit unit) {
  String compact(double v) {
    final p = speedParts(v, unit);
    return '${p.value}${p.unit}';
  }

  return (line: '↓ ${speedText(down, unit)}   ↑ ${speedText(up, unit)}', up: '${compact(up)}↑', down: '${compact(down)}↓');
}

List<TrayItem> _trayServers(ServersState st, AppL10n l) {
  var left = 60;
  final out = <TrayItem>[];
  for (final g in groupServers(st.servers, st.subscriptions)) {
    if (left <= 0) break;
    out.add(TrayItem.header(g.title ?? l.addedServers));
    for (final s in g.servers.take(left)) {
      out.add(TrayItem('server:${s.id}', s.name, checked: s.id == st.selectedId));
    }
    left -= g.servers.length;
  }
  return out;
}
