import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart' show isAndroid;
import '../domain/rule_match.dart';
import '../link/daemon_link.dart' show connectionsApiRev;
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'services.dart';

/// One connection, and how fast it was between the last two answers (bytes per second); or a request that a rule blocked.
class LiveConnection {
  const LiveConnection(this.info, {this.down = 0, this.up = 0}) : attempts = 0;

  /// A blocked request reads as a connection: started when it was first made, closed when it last was.
  LiveConnection.blocked(pb.BlockedRequest b)
    : info = pb.Connection(id: b.id, network: b.network, host: b.host, address: b.address, port: b.port, app: b.app, rule: b.rule, list: b.list, startedMs: b.firstMs, closedMs: b.lastMs),
      attempts = b.count.toInt(),
      down = 0,
      up = 0;
  final pb.Connection info;
  final double down, up;

  /// About how many times a blocked request was made; 0 for a connection.
  final int attempts;
  bool get blocked => attempts > 0;
  bool get open => info.closedMs == Int64.ZERO;

  /// How long it lasted, or has lasted at [now] while it is open.
  Duration lasted(int now) => Duration(milliseconds: (open ? now : info.closedMs.toInt()) - info.startedMs.toInt());
}

class ConnectionsState {
  const ConnectionsState({this.open = const [], this.closed = const [], this.blocked = const [], this.now = 0, this.paused = false, this.running = false, this.loaded = false, this.unsupported = false});

  /// Newest first: the open ones by when they started, the closed ones by when they closed, the blocked ones by when they were last tried.
  final List<LiveConnection> open, closed, blocked;

  /// The service's clock at the last answer, in milliseconds.
  final int now;

  /// The list stands still until it is resumed.
  final bool paused;

  /// Whether the VPN runs, once [loaded].
  final bool running, loaded;

  /// The service is older than the app and can't list connections.
  final bool unsupported;
}

/// The connections the engine carries, asked every second while something shows them and the window can be seen. They say which sites
/// were visited, so they are held in memory only.
class ConnectionsNotifier extends Notifier<ConnectionsState> {
  static const _keep = 500; // of the closed ones, and of the blocked ones
  final _open = <String, LiveConnection>{};
  final _closed = <String, LiveConnection>{};
  final _blocked = <String, LiveConnection>{};
  int _since = 0;
  bool _busy = false;

  @override
  ConnectionsState build() {
    final rev = ref.watch(syncProvider.select((s) => s.status?.apiRev));
    if (rev != null && rev < connectionsApiRev) return const ConnectionsState(unsupported: true);
    final timer = Timer.periodic(const Duration(seconds: 1), (_) => unawaited(_poll()));
    ref.onDispose(timer.cancel);
    unawaited(Future.microtask(_poll));
    return _state(running: false, loaded: false, paused: false);
  }

  ConnectionsState _state({required bool running, required bool loaded, required bool paused}) => ConnectionsState(
    open: _open.values.toList()..sort((a, b) => b.info.startedMs.compareTo(a.info.startedMs)),
    closed: _latest(_closed),
    blocked: _latest(_blocked),
    now: _since,
    paused: paused,
    running: running,
    loaded: loaded,
  );

  static List<LiveConnection> _latest(Map<String, LiveConnection> m) => m.values.toList()..sort((a, b) => b.info.closedMs.compareTo(a.info.closedMs));

  void togglePause() {
    state = _state(running: state.running, loaded: state.loaded, paused: !state.paused);
    if (!state.paused) unawaited(_poll());
  }

  Future<void> close(List<String> ids) async {
    await ref.read(apiProvider).closeConnections(ids);
    if (ref.mounted) await _poll();
  }

  Future<void> _poll() async {
    final seen = WidgetsBinding.instance.lifecycleState;
    if (_busy || !ref.mounted || state.paused || seen == AppLifecycleState.hidden || seen == AppLifecycleState.paused) return;
    _busy = true;
    try {
      final r = await ref.read(apiProvider).connections(closedSinceMs: _since);
      if (!ref.mounted || state.paused) return;
      _take(r);
      state = _state(running: r.running, loaded: true, paused: false);
    } catch (e) {
      // The service is away (it restarts, or was stopped): what was listed stays, and the next second asks again.
      debugPrint('connections: ${e.runtimeType}');
      if (ref.mounted && !state.loaded) state = _state(running: false, loaded: true, paused: state.paused);
    } finally {
      _busy = false;
    }
  }

  void _take(pb.ConnectionsResponse r) {
    final now = r.nowMs.toInt();
    final seconds = _since == 0 ? 0.0 : (now - _since) / 1000;
    final before = Map.of(_open);
    _open.clear();
    for (final c in r.connections) {
      final old = before.remove(c.id);
      if (c.closedMs != Int64.ZERO) {
        _closed[c.id] = LiveConnection(c);
      } else {
        double speed(Int64 now, Int64? was) => seconds <= 0 || was == null ? 0 : (now - was).toInt() / seconds;
        _open[c.id] = LiveConnection(c, down: speed(c.down, old?.info.down), up: speed(c.up, old?.info.up));
      }
    }
    // Open a moment ago and not mentioned now: the engine they were in is gone (the VPN went off, or it restarted).
    for (final gone in before.values) {
      _closed[gone.info.id] = LiveConnection(gone.info.deepCopy()..closedMs = r.nowMs);
    }
    for (final b in r.blocked) {
      _blocked[b.id] = LiveConnection.blocked(b);
    }
    for (final m in [_closed, _blocked]) {
      if (m.length > _keep) {
        for (final c in _latest(m).skip(_keep)) {
          m.remove(c.info.id);
        }
      }
    }
    _since = now;
  }
}

final connectionsProvider = NotifierProvider.autoDispose<ConnectionsNotifier, ConnectionsState>(ConnectionsNotifier.new);

/// The macOS application the program at [path] is part of (the outermost bundle), or null.
String? bundleOf(String path) => RegExp(r'^/(?:[^/]+/)*?[^/]+\.app(?=/|$)').stringMatch(path);

/// What a rule about a program matches: the whole application it is in, or the program alone. Null on Android, whose rules don't match
/// apps (the apps rule leaves them out of the VPN instead).
RuleMatch? appMatch(String name, String path) {
  if (isAndroid) return null;
  final bundle = bundleOf(path);
  return (name: name, field: bundle == null ? 'process_path' : 'applications', value: bundle ?? path);
}

/// The name of the program at [path]: the application's, for one inside a macOS bundle (a browser's helper is the browser).
String programName(String path) {
  if (!path.contains(RegExp(r'[/\\]'))) return path; // an Android package, which may end in .app
  final app = RegExp(r'([^/]+)\.app(/|$)').firstMatch(path);
  if (app != null) return app[1]!;
  final file = path.split(RegExp(r'[/\\]')).last;
  return file.toLowerCase().endsWith('.exe') ? file.substring(0, file.length - 4) : file;
}
