import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart' show isAndroid;
import '../domain/sync.dart';
import '../domain/warp.dart' show warpServer;
import '../link/daemon_link.dart';
import '../link/service_installer.dart';
import '../models/models.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'prefs.dart';
import 'server_risk.dart';
import 'services.dart';

// ───────────────────────── Connection

class ConnectionState {
  const ConnectionState({this.phase = Phase.off, this.since, this.error});
  final Phase phase;
  final DateTime? since;

  /// For [Phase.failed]: `needs_auth`, `auth_refused` (the server refused the sign-in), `service_down`, `service_old`, `no_server`,
  /// or the reason the service gave. For [Phase.connecting]: `warp_down` when it waits for a WARP that nothing gets
  /// through, `no_answer` for a server that stopped responding, `no_internet` when the network itself has none; null for no reason.
  final String? error;
}

/// What the person asked for (the VPN switch and the selected server, in the preferences) read against what the service says.
class ConnectionNotifier extends Notifier<ConnectionState> {
  // The last state shown, and the server it was confirmed for: another server being chosen while connected is not a new connection.
  ConnectionState? _last;
  String? _confirmedSel;

  /// The sync's push count when the person last tried to connect (Connect, Retry, a new sign-in), or null. A refused sign-in seen in a
  /// status read after that push answers this attempt: the app asks for a new sign-in ([signInRequestProvider]). One the service
  /// reports without being asked (it restarted with the saved sign-in) only shows on the home page.
  int? _attemptAt;

  /// Called when the person tries to connect.
  void markAttempt() => _attemptAt = ref.read(syncProvider).pushes;

  /// Whether a refusal answers the person's last attempt; true once per attempt.
  bool takeAttempt() {
    final at = _attemptAt;
    if (at == null || ref.read(syncProvider).pushes <= at) return false;
    _attemptAt = null;
    return true;
  }

  /// The server the connection is judged by now (see [_selected]).
  String get server => _selected(ref.read(prefsProvider), ref.read(syncProvider).status);

  @override
  ConnectionState build() {
    final r = _compute();
    // Up, or off: the attempt is over. A refusal later (a reconnect after a network change) was not asked for.
    if (r.phase == Phase.on || r.phase == Phase.off) _attemptAt = null;
    final prefs = ref.read(prefsProvider);
    final sel = _selected(prefs, ref.read(syncProvider).status);
    if (r.phase == Phase.on) {
      _confirmedSel = sel;
    } else if (r.phase == Phase.connecting && _last?.phase == Phase.on && sel != _confirmedSel) {
      // Right after another server is chosen the service has not yet moved the selection, so the new server still reads as idle
      // for a moment (its tunnel is loaded but not selected). That is the switch under way, not a connection coming up.
      final s = ref.read(syncProvider).status;
      if (s != null && s.running && s.tunnels[sel]?.state == 'disconnected') return _last!;
    }
    return _last = r;
  }

  /// The server the connection is judged by: while Auto is on, the one it moved to (the saved choice is only where it started),
  /// else the person's. Judging by the saved one would read an Auto move as a connection that never comes up.
  static String _selected(Prefs prefs, pb.StatusResponse? status) {
    if (prefs.get(D.autoGroup).isNotEmpty && status != null && status.hasAuto() && status.auto.current.isNotEmpty) return status.auto.current;
    return prefs.get(D.selectedServer);
  }

  ConnectionState _compute() {
    final prefs = ref.watch(prefsProvider);
    final sync = ref.watch(syncProvider);
    if (!prefs.get(D.vpnOn)) return const ConnectionState();
    ConnectionState failed(String why) => ConnectionState(phase: Phase.failed, error: why);
    // Being replaced: it comes back by itself, which is no failure to tell the person of.
    final installing = ref.watch(serviceReplacedProvider);
    if (installing && sync.link != LinkState.up) return const ConnectionState(phase: Phase.connecting);
    if (sync.link == LinkState.tooOld) return failed('service_old');
    // A service that stops answering is started again by the system, by its own watchdog after half a minute at most.
    if (sync.downSince case final since? when DateTime.now().difference(since) < const Duration(seconds: 40)) return const ConnectionState(phase: Phase.connecting);
    final status = sync.status;
    if (sync.link != LinkState.up || status == null) return failed('service_down');
    final sel = _selected(prefs, status);
    if (sel.isEmpty) return failed('no_server');
    final problem = sync.problems[sel];
    if (problem != null) return failed(problem);
    // The service refused the last snapshot: it keeps running the one before, and the app must not say "connected" for this one.
    if (sync.error != null) return failed(sync.error!);
    // Off and on again at once: the status is still the old connection's.
    if (_sync.offDue) return const ConnectionState(phase: Phase.connecting);
    final t = status.tunnels[sel];
    if (t == null) return status.error.isNotEmpty && !status.running ? failed(status.error) : const ConnectionState(phase: Phase.connecting);
    // Everything goes through WARP: without it nothing passes, whatever the server says. The service goes on trying.
    if (status.hasWarp() && const {'connected', 'ready', 'connecting', 'reconnecting'}.contains(t.state)) {
      final w = status.warp;
      if (w.state == 'down') return const ConnectionState(phase: Phase.connecting, error: 'warp_down');
      // Nothing gets through, and it isn't WARP: an older service gives no reason.
      if (w.state == 'unknown' && _reasons.contains(w.error)) return ConnectionState(phase: Phase.connecting, error: w.error);
      if (w.state == 'connecting') return const ConnectionState(phase: Phase.connecting);
    }
    return switch (t.state) {
      'connected' || 'ready' => ConnectionState(phase: Phase.on, since: status.connectedSinceMs > 0 ? DateTime.fromMillisecondsSinceEpoch(status.connectedSinceMs.toInt()) : DateTime.now()),
      'needs_auth' => failed('needs_auth'),
      // The service's wording for a sign-in the server refused (core session.go, refusedPrefix).
      // A service from before it marked OpenVPN's refusals too says only "authentication failed".
      'failed' => failed(
        t.error.contains('refused by the server') || _oldRefusal(t.error.toLowerCase())
            ? 'auth_refused'
            : (t.error.isEmpty ? 'failed' : t.error),
      ),
      _ => ConnectionState(phase: Phase.connecting, error: _reasons.contains(t.error) ? t.error : null),
    };
  }

  /// Why the service says it is still connecting.
  static const _reasons = {'no_answer', 'no_internet'};

  /// IKEv2's "client authentication failed: why" is about the server's own certificate: a new password would not help.
  static bool _oldRefusal(String e) => e.contains('authentication failed') && !e.contains('client authentication failed: ');

  SupervisorSync get _sync => ref.read(syncProvider.notifier).sync;

  void toggle() {
    final prefs = ref.read(prefsProvider.notifier);
    switch (state.phase) {
      case Phase.off:
        _turnOn();
      case Phase.failed:
        retry();
      case Phase.connecting || Phase.on:
        prefs.set(D.vpnOn, false);
    }
  }

  /// Turns the connection off and waits until it is, a few seconds at most.
  Future<void> off() async {
    await ref.read(prefsProvider.notifier).set(D.vpnOn, false);
    for (var i = 0; i < 50 && (ref.read(syncProvider).status?.running ?? false); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  void _turnOn() {
    if (_first() case final id? when ref.read(prefsProvider).get(D.selectedServer).isEmpty) ref.read(prefsProvider.notifier).set(D.selectedServer, id);
    if (ref.read(warpSetupProvider.notifier).ask(_chosen, _turnOn, connecting: true)) return;
    final unsafe = ref.read(unsafeServersProvider.notifier);
    if (unsafe.ask(unsafe.inUse(), _turnOn)) return;
    if (!isAndroid) return _start();
    // Android: the core already runs its control API without the VPN permission; connecting is where it is asked (a refusal leaves
    // the connection off).
    ServiceInstaller.startCore(vpn: !ref.read(prefsProvider).get(D.proxyMode)).then((ok) {
      if (ok) _start();
    }, onError: (_) {});
  }

  /// The server chosen by the person; '' while Auto is on.
  String get _chosen {
    final p = ref.read(prefsProvider);
    return p.get(D.autoGroup).isEmpty ? p.get(D.selectedServer) : '';
  }

  String? _first() => firstServer([...?ref.read(serverRowsProvider).value?.map((s) => s.id)]);

  void _start() {
    // A sign-in the person chose not to save lasts one connection: each new one asks again.
    ref.read(secretsProvider).forgetSessionSignIns();
    markAttempt();
    _sync.retry(const ['*']); // the user asked: a server that failed may be tried again
    ref.read(prefsProvider.notifier).set(D.vpnOn, true);
  }

  /// Auto-connect's: nobody may be there to answer a question, so it fails (false) where [toggle] would ask one.
  /// A server that is not safe is used without asking: no VPN at all would protect less.
  Future<bool> connectByItself() async {
    final p = ref.read(prefsProvider);
    if (p.get(D.selectedServer).isEmpty || ref.read(warpSetupProvider.notifier).neededToConnect(_chosen)) return false;
    final vpn = !p.get(D.proxyMode);
    if (isAndroid && ((vpn && !await ServiceInstaller.vpnAllowed()) || !await ServiceInstaller.startCore(ask: false, vpn: vpn))) return false;
    _sync.retry(const ['*']); // another network: a server that failed may answer now
    await ref.read(prefsProvider.notifier).set(D.vpnOn, true);
    return true;
  }

  /// A failed connection tried again (the Retry button).
  void retry() {
    if (!ref.read(prefsProvider).get(D.vpnOn)) return _turnOn();
    if (ref.read(warpSetupProvider.notifier).neededToConnect(_chosen)) {
      // Its account is gone (the keychain was cleared). Off first: a new one can't be asked for through a connection that isn't there.
      ref.read(prefsProvider.notifier).set(D.vpnOn, false);
      return _turnOn();
    }
    markAttempt();
    // Android: a failure may be the missing VPN permission (the system took it back, or the core was restarted without it): ask again.
    if (isAndroid) {
      ServiceInstaller.startCore(vpn: !ref.read(prefsProvider).get(D.proxyMode)).then((ok) {
        if (ok) _sync.retry(const ['*']);
      }, onError: (_) {});
      return;
    }
    _sync.retry(const ['*']);
  }
}

final connectionProvider = NotifierProvider<ConnectionNotifier, ConnectionState>(ConnectionNotifier.new);

/// The server to begin with: WARP only when there is no other, since it has to be set up first.
String? firstServer(Iterable<String> ids) => ids.where((id) => id != warpServer).firstOrNull ?? ids.firstOrNull;

/// The WARP server is about to be used and has no account yet: what goes on once it has one, for the shell to ask first (from the menu bar and
/// the shortcuts too). Null when nothing is asked.
class WarpSetup extends Notifier<void Function()?> {
  @override
  void Function()? build() => null;

  bool needed(String server) => server == warpServer && ref.read(secretsProvider).warpAccount == null;

  /// The same for connecting, where WARP may also be around [server]: restored from a backup, or left by an account that is gone.
  bool neededToConnect(String server) => needed(server) || ref.read(prefsProvider).get(K.warp).isNotEmpty && ref.read(secretsProvider).warpAccount == null;

  /// Whether [server] has to be set up first; [then] runs when it is.
  bool ask(String server, void Function() then, {bool connecting = false}) {
    if (!(connecting ? neededToConnect(server) : needed(server))) return false;
    state ??= then;
    return true;
  }

  var _open = false;

  /// Whether the question is not on the screen yet; it is from now on, until [clear].
  bool open() => !_open && (_open = true);

  void clear() {
    _open = false;
    state = null;
  }
}

final warpSetupProvider = NotifierProvider<WarpSetup, void Function()?>(WarpSetup.new);

/// A server to ask a sign-in for: one with none (not given at import, or given for one connection only), or one whose sign-in the
/// server refused ([rejected]). The shell asks (on Android the app is opened for it when this came while it was not on screen). Null
/// once asked. A refusal leaves the saved sign-in as it is: the person may fix the account on the server's side and retry with it.
class SignInRequestNotifier extends Notifier<String?> {
  /// Whether the server refused the sign-in it has, rather than having none.
  bool rejected = false;

  @override
  String? build() {
    ref.listen(connectionProvider, (prev, c) {
      final conn = ref.read(connectionProvider.notifier);
      if (c.error != 'auth_refused' && c.error != 'needs_auth') return;
      // Each time it starts, the person's attempt or not; one that only goes on (a status update) is asked again only for a new
      // attempt.
      if (conn.takeAttempt() || prev?.error != c.error) {
        rejected = c.error == 'auth_refused';
        state = conn.server;
      }
    });
    return null;
  }

  void clear() => state = null;
}

final signInRequestProvider = NotifierProvider<SignInRequestNotifier, String?>(SignInRequestNotifier.new);
