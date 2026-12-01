

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/sync.dart';
import '../link/daemon_link.dart';
import '../models/models.dart';
import 'prefs.dart';
import 'services.dart';

// ───────────────────────── Connection

class ConnectionState {
  const ConnectionState({this.phase = Phase.off, this.since, this.error});
  final Phase phase;
  final DateTime? since;

  /// For [Phase.failed]: `needs_auth`, `service_down`, `service_old`, `no_server`, or the reason the service gave.
  final String? error;
}

/// What the person asked for (the VPN switch and the selected server, in the preferences) read against what the service says.
class ConnectionNotifier extends Notifier<ConnectionState> {
  @override
  ConnectionState build() {
    final prefs = ref.watch(prefsProvider);
    final sync = ref.watch(syncProvider);
    if (!prefs.get(D.vpnOn)) return const ConnectionState();
    ConnectionState failed(String why) => ConnectionState(phase: Phase.failed, error: why);
    if (sync.link == LinkState.tooOld) return failed('service_old');
    final status = sync.status;
    if (sync.link != LinkState.up || status == null) return failed('service_down');
    final sel = prefs.get(D.selectedServer);
    if (sel.isEmpty) return failed('no_server');
    final problem = sync.problems[sel];
    if (problem != null) return failed(problem);
    // The service refused the last snapshot: it keeps running the one before, and the app must not say "connected" for this one.
    if (sync.error != null) return failed(sync.error!);
    final t = status.tunnels[sel];
    if (t == null) return status.error.isNotEmpty && !status.running ? failed(status.error) : const ConnectionState(phase: Phase.connecting);
    return switch (t.state) {
      'connected' || 'ready' => ConnectionState(
          phase: Phase.on,
          since: status.connectedSinceMs > 0 ? DateTime.fromMillisecondsSinceEpoch(status.connectedSinceMs.toInt()) : DateTime.now(),
        ),
      'needs_auth' => failed('needs_auth'),
      'failed' => failed(t.error.isEmpty ? 'failed' : t.error),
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
    final prefs = ref.read(prefsProvider);
    if (prefs.get(D.selectedServer).isEmpty) {
      final first = ref.read(serverRowsProvider).value?.firstOrNull;
      if (first != null) ref.read(prefsProvider.notifier).set(D.selectedServer, first.id);
    }
    _sync.retry(const ['*']); // the user asked: a server that failed may be tried again
    ref.read(prefsProvider.notifier).set(D.vpnOn, true);
  }

  /// A failed connection tried again (the Retry button).
  void retry() {
    if (!ref.read(prefsProvider).get(D.vpnOn)) return _turnOn();
    _sync.retry(const ['*']);
  }
}

final connectionProvider = NotifierProvider<ConnectionNotifier, ConnectionState>(ConnectionNotifier.new);

