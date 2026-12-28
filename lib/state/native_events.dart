import 'dart:async';

import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../domain/hotkey.dart';
import '../domain/server_groups.dart';
import '../domain/snapshot_builder.dart' show autoMembers, autoMinServers;
import '../l10n/app_localizations.dart';
import '../link/daemon_link.dart';
import '../models/models.dart';
import '../native/native_api.dart';
import '../store/database.dart' as db;
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'app_state.dart';
import 'auto_connect.dart';
import 'pause.dart';
import 'prefs.dart';
import 'server_risk.dart' show unsafeServersProvider;
import 'services.dart';
import 'updates.dart' show updateProvider;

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

/// Counts the times the menu bar item asked for proxy mode with the kill switch on, which doesn't survive it; the shell asks on each.
class ModeAskNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void ask() => state++;
}

final modeAskProvider = NotifierProvider<ModeAskNotifier, int>(ModeAskNotifier.new);

/// An import asked for from the menu bar item, `clipboard` or `screen` (a QR code on it), with a count so that each one is new; the shell
/// does it, in the window.
class ImportAskNotifier extends Notifier<(int, String)> {
  @override
  (int, String) build() => (0, '');
  void ask(String from) => state = (state.$1 + 1, from);
}

final importAskProvider = NotifierProvider<ImportAskNotifier, (int, String)>(ImportAskNotifier.new);

/// The system-wide shortcuts (macOS). The state is the actions whose shortcut the system refused.
class HotkeysNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.listen(prefsProvider.select((p) => p.get(K.hotkeys)), (_, _) => register(), fireImmediately: true);
    return const {};
  }

  /// Registers the saved shortcuts, or none while one is being recorded (the system would take the keys before the app sees them).
  Future<void> register({bool paused = false}) async {
    final keys = paused ? const <String, Hotkey>{} : Hotkey.parse(ref.read(prefsProvider).get(K.hotkeys));
    final refused = await ref.read(nativeProvider).setHotkeys(keys);
    if (ref.mounted && !paused) state = refused;
  }
}

final hotkeysProvider = NotifierProvider<HotkeysNotifier, Set<String>>(HotkeysNotifier.new);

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
    // `pings` is a new map only when a result came in.
    ref.listen(serversProvider.select((s) => (s.servers.length, s.selectedId, s.autoGroup, s.testing.isEmpty, s.pings)), refresh);
    ref.listen(serverRowsProvider, refresh);
    ref.listen(internetBlockedProvider, refresh);
    ref.listen(pauseProvider, refresh);
    ref.listen(hotkeysProvider, (_, _) {});
    // Asked from the menu bar or a shortcut: the question is in the window.
    ref.listen(warpSetupProvider, (_, then) {
      if (then != null) unawaited(_native.showWindow());
    });
    ref.listen(unsafeServersProvider, (_, q) {
      if (q != null) unawaited(_native.showWindow());
    });
    ref.listen(prefsProvider.select((p) => (p.get(D.profile), p.get(K.locale), p.get(D.vpnOn), p.get(D.traySpeed), p.get(D.trayTime), p.get(D.recentServers), p.get(D.proxyMode))), refresh);
    ref.listen(rulesProvider.select((s) => [for (final x in s.profiles) x.name].join('\u0000')), refresh);
    _scheduleTray();
  }

  /// At most every 120 ms. A change does not put off an update that waits: a test's results come faster than that.
  void _scheduleTray() {
    if (_trayTimer?.isActive ?? false) return;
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
    final paused = ref.read(pauseProvider);
    // The saved profile, or the first when it was removed, as on Home.
    final profiles = ref.read(rulesProvider).profiles;
    final profile = (profiles.where((x) => x.id == p.get(D.profile)).firstOrNull ?? profiles.firstOrNull)?.name;
    // [pause] is the time left, or its place in the text that the native side counts in.
    String idle(String pause) {
      final text = paused == null ? l.trayNotConnected : l.pausedFor(pause);
      return ref.read(internetBlockedProvider) ? '$text · ${l.pillBlocked}' : text; // nothing gets online, and the window may be closed
    }

    final waiting = paused != null && (conn.phase == Phase.off || conn.phase == Phase.failed);
    final status = switch (conn.phase) {
      Phase.on => l.trayConnectedTo(sel?.name ?? ''),
      Phase.connecting => l.trayConnecting,
      _ => idle(paused == null ? '' : countdown(paused.difference(DateTime.now()))),
    };
    _native.setTray(
      icon: switch (conn.phase) {
        // Failed with the kill switch in force is no internet either, whichever way it is set.
        Phase.failed when ref.read(syncProvider).status?.killSwitch.armed ?? false => 'blocked',
        Phase.off when ref.read(internetBlockedProvider) => 'blocked',
        Phase.on => p.get(D.proxyMode) ? 'proxy' : 'on',
        Phase.connecting => 'busy',
        Phase.failed => conn.error == 'service_down' ? 'down' : 'problem',
        Phase.off => ref.read(syncProvider).link == LinkState.up ? 'off' : 'down',
      },
      tooltip: status,
      since: conn.phase == Phase.on ? conn.since : null,
      until: waiting ? paused : null,
      timeTitle: waiting ? idle('{time}') : l.trayConnectedTo('{time}'),
      speedView: p.get(D.traySpeed),
      timeView: p.get(D.trayTime),
      items: [
        // Connected, the status line is the time (counted by the native side; the server is in the tooltip and the Servers menu) and
        // the speeds come under it from [_speed].
        if (conn.phase == Phase.on) ...[
          TrayItem('stat.time', status, enabled: false),
          const TrayItem('stat.speed', '', enabled: false),
        ] else
          TrayItem(waiting ? 'stat.time' : 'status', status, enabled: false),
        const TrayItem.separator(),
        TrayItem('toggle', conn.phase == Phase.off || conn.phase == Phase.failed ? (paused == null ? l.connect : l.resume) : l.disconnect, enabled: servers.servers.isNotEmpty),
        if (conn.phase == Phase.on) TrayItem('pause', l.pause, submenu: [for (final m in pauseChoices) TrayItem('pause:$m', m == 60 ? l.hour1 : l.minutesN(m))]),
        if (paused != null) TrayItem('stayOff', l.stayOff),
        const TrayItem.separator(),
        TrayItem('servers', l.trayServer, enabled: servers.servers.isNotEmpty, submenu: [
          // A title over each group, like the Servers page; the menu holds at most 60 servers.
          ..._trayServers(servers, l, p.get(D.recentServers).split(','), ref.read(serverRowsProvider).value ?? const []),
        ]),
        TrayItem('profiles', profile == null ? l.trayProfile : l.trayProfileOf(profile.length > 30 ? '${profile.characters.take(29)}…' : profile), submenu: [
          for (final x in ref.read(rulesProvider).profiles) TrayItem('profile:${x.id}', x.name, checked: x.id == p.get(D.profile)),
        ]),
        TrayItem('mode', p.get(D.proxyMode) ? l.trayModeProxy : l.trayModeTun, submenu: [
          TrayItem('mode:tun', l.modeTun, checked: !p.get(D.proxyMode)),
          TrayItem('mode:proxy', l.modeProxy, checked: p.get(D.proxyMode)),
        ]),
        // A test runs through the connection: off, it would turn the VPN on.
        TrayItem('test', servers.testing.isEmpty ? l.trayTest : l.autoTesting, enabled: conn.phase == Phase.on && servers.testing.isEmpty),
        const TrayItem.separator(),
        TrayItem('importClipboard', l.trayImportClipboard),
        TrayItem('importScreen', l.trayImportScreen),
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
        // At once: the menu has the pauses beside it.
        ref.read(connectionProvider.notifier).toggle();
      case 'stayOff':
        await ref.read(pauseProvider.notifier).end();
      case 'mode:tun':
        await ref.read(prefsProvider.notifier).set(D.proxyMode, false);
      case 'mode:proxy':
        final p = ref.read(prefsProvider);
        if (p.get(D.proxyMode)) return;
        if (p.get(K.killSwitch) && (p.get(D.vpnOn) || ref.read(killAlwaysProvider))) {
          await _native.showWindow();
          ref.read(modeAskProvider.notifier).ask();
        } else {
          await ref.read(prefsProvider.notifier).set(D.proxyMode, true);
        }
      case 'open':
        await _native.showWindow();
      case 'test':
        await ref.read(serversProvider.notifier).test(all: true, connect: false);
      case 'importClipboard':
        await _native.showWindow();
        ref.read(importAskProvider.notifier).ask('clipboard');
      case 'importScreen':
        ref.read(importAskProvider.notifier).ask('screen');
      case 'nextProfile':
        final all = ref.read(rulesProvider).profiles;
        if (all.length < 2) return;
        final next = all[(all.indexWhere((x) => x.id == ref.read(prefsProvider).get(D.profile)) + 1) % all.length];
        ref.read(rulesProvider.notifier).setProfile(next.id);
        // A shortcut changes it with nothing on the screen to show it.
        await _native.notify(l10nFor(ref.read(prefsProvider).get(K.locale)).trayProfile, next.name);
      case 'speedView':
        await ref.read(prefsProvider.notifier).set(D.traySpeed, !ref.read(prefsProvider).get(D.traySpeed));
      case 'timeView':
        await ref.read(prefsProvider.notifier).set(D.trayTime, !ref.read(prefsProvider).get(D.trayTime));
      case 'quit':
        // Through the system, like ⌘Q: it asks back (quitRequests) and the answer below ends the app. Replying with no request in
        // flight does nothing, which is why the menu's Quit used to do nothing.
        await _native.terminateApp();
      default:
        if (id.startsWith('pause:')) {
          await ref.read(pauseProvider.notifier).pause(Duration(minutes: int.parse(id.substring(6))));
        }
        if (id.startsWith('auto:')) await ref.read(serversProvider.notifier).selectAuto(id == 'auto:-' ? null : id.substring(5));
        if (id.startsWith('server:')) await ref.read(serversProvider.notifier).select(id.substring(7));
        if (id.startsWith('profile:')) ref.read(rulesProvider.notifier).setProfile(id.substring(8));
    }
  }

  // ───────────── quitting

  /// Quitting only closes the app; the service keeps its tunnels up. While the connection is on, the person decides
  /// each time. "Turn off" waits for the service to accept the change before the app goes: never quit over a failure, or the VPN
  /// would stay on with no icon.
  Future<void> _quitRequested({bool fromMenu = false}) async {
    final p = ref.read(prefsProvider);
    if (!p.get(D.vpnOn) || ref.read(syncProvider).link != LinkState.up) return _exit(true, fromMenu);
    if (ref.read(updateProvider).installing) return _exit(true, fromMenu); // to be replaced and opened again
    await _native.showWindow();
    ref.read(quitAskProvider.notifier).ask();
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
      } else if (p.get(K.alwaysOn) && !p.get(D.vpnOn) && p.get(D.pausedUntil) == 0 && p.get(D.selectedServer).isNotEmpty && !await ref.read(autoConnectProvider.notifier).keepsOff()) {
        // Always on connects when the Mac wakes. Never adds a retry: a failed server stays failed.
        await ref.read(prefsProvider.notifier).set(D.vpnOn, true);
      }
    }
  }
}

final nativeEventsProvider = NotifierProvider<NativeEventsNotifier, void>(NativeEventsNotifier.new);

/// The speeds as the menu bar item shows them: [line] in the menu, [up] and [down] beside the icon, short (`1.2Mbps↑`).
({String line, String up, String down}) traySpeedTexts(double down, double up, SpeedUnit unit) {
  String compact(double v) {
    final p = speedParts(v, unit);
    return '${p.value}${p.unit}';
  }

  return (line: '↓ ${speedText(down, unit)}   ↑ ${speedText(up, unit)}', up: '${compact(up)}↑', down: '${compact(down)}↓');
}

/// The servers of the tray's submenu: the ones chosen last, then a header per group with its Auto and its servers, 60 in all, each with
/// its last delay.
List<TrayItem> _trayServers(ServersState st, AppL10n l, List<String> recent, List<db.Server> rows) {
  var left = 60;
  final auto = st.autoGroup.isNotEmpty;
  TrayItem item(Server s) => TrayItem(
        'server:${s.id}',
        s.name,
        // With Auto on, its own item has the mark: choosing a server leaves Auto.
        checked: !auto && s.id == st.selectedId,
        badge: !st.pings.containsKey(s.id) ? '' : (st.pings[s.id] == null ? '–' : l.msN(st.pings[s.id]!)),
      );
  final byId = {for (final s in st.servers) s.id: s};
  final last = [for (final id in recent) ?byId[id]];
  final out = <TrayItem>[
    if (last.length > 1) ...[TrayItem.header(l.trayRecent), ...last.map(item), const TrayItem.separator()],
  ];
  for (final g in groupServers(st.servers, st.subscriptions)) {
    if (left <= 0) break;
    out.add(TrayItem.header(g.title ?? l.addedServers));
    final group = g.servers.first.groupId;
    if (autoMembers(rows, group).length >= autoMinServers) out.add(TrayItem('auto:${group ?? '-'}', l.autoName, checked: st.autoGroup == (group ?? '-')));
    out.addAll(g.servers.take(left).map(item));
    left -= g.servers.length;
  }
  return out;
}
