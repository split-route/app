import '../core/platform.dart' show isAndroid;
import '../link/service_installer.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/sync.dart';
import '../link/daemon_link.dart';
import '../models/models.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'prefs.dart';
import 'services.dart';

// ───────────────────────── Connection

class ConnectionState {
  const ConnectionState({this.phase = Phase.off, this.since, this.error});
  final Phase phase;
  final DateTime? since;

  /// For [Phase.failed]: `needs_auth`, `auth_refused` (the server refused the sign-in), `service_down`, `service_old`, `no_server`,
  /// or the reason the service gave.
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
    if (sync.link == LinkState.tooOld) return failed('service_old');
    final status = sync.status;
    if (sync.link != LinkState.up || status == null) return failed('service_down');
    final sel = _selected(prefs, status);
    if (sel.isEmpty) return failed('no_server');
    final problem = sync.problems[sel];
    if (problem != null) return failed(problem);
    // The service refused the last snapshot: it keeps running the one before, and the app must not say "connected" for this one.
    if (sync.error != null) return failed(sync.error!);
    final t = status.tunnels[sel];
    if (t == null) return status.error.isNotEmpty && !status.running ? failed(status.error) : const ConnectionState(phase: Phase.connecting);
    return switch (t.state) {
      'connected' || 'ready' => ConnectionState(phase: Phase.on, since: status.connectedSinceMs > 0 ? DateTime.fromMillisecondsSinceEpoch(status.connectedSinceMs.toInt()) : DateTime.now()),
      'needs_auth' => failed('needs_auth'),
      // The service's wording for a sign-in the server refused (core session.go, refusedPrefix).
      // A service from before it marked OpenVPN's refusals too says only "authentication failed".
      'failed' => failed(
        t.error.contains('refused by the server') || t.error.toLowerCase().contains('authentication failed')
            ? 'auth_refused'
            : (t.error.isEmpty ? 'failed' : t.error),
      ),
      _ => const ConnectionState(phase: Phase.connecting),
    };
  }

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

  void _turnOn() {
    if (!isAndroid) return _start();
    // Android: the core already runs its control API without the VPN permission; connecting is where it is asked (a refusal leaves
    // the connection off).
    ServiceInstaller.startCore(vpn: !ref.read(prefsProvider).get(D.proxyMode)).then((ok) {
      if (ok) _start();
    }, onError: (_) {});
  }

  void _start() {
    final prefs = ref.read(prefsProvider);
    if (prefs.get(D.selectedServer).isEmpty) {
      final first = ref.read(serverRowsProvider).value?.firstOrNull;
      if (first != null) ref.read(prefsProvider.notifier).set(D.selectedServer, first.id);
    }
    // A sign-in the person chose not to save lasts one connection: each new one asks again.
    ref.read(secretsProvider).forgetSessionSignIns();
    markAttempt();
    _sync.retry(const ['*']); // the user asked: a server that failed may be tried again
    ref.read(prefsProvider.notifier).set(D.vpnOn, true);
  }

  /// A failed connection tried again (the Retry button).
  void retry() {
    if (!ref.read(prefsProvider).get(D.vpnOn)) return _turnOn();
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
