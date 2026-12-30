import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:grpc/grpc.dart' show CallOptions, GrpcError, StatusCode;

import '../link/daemon_link.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'snapshot_builder.dart';

/// What the app asks of the service; [LinkedService] is the real one (gRPC over the local socket) and tests give a fake.
abstract interface class ServiceApi {
  Future<pb.StatusResponse?> status();
  Future<void> apply(pb.Snapshot snapshot);
  Future<pb.TestResponse> test(List<String> ids, {String method = '', String url = '', int timeoutMs = 0});

  /// Service events (API rev 34): the whole status first, then each change, speeds and heartbeats. Ends when the link breaks.
  Stream<pb.WatchEvent> watch();

  /// [test] with each result as it is ready (API rev 34). Cancelling the subscription stops the rest of the run.
  Stream<pb.TestEvent> testStream(List<String> ids, {String method = '', String url = '', int timeoutMs = 0});
  Future<pb.TrafficResponse> traffic({int sinceBucket = 0, int sinceSpeedMs = 0});

  /// What each app, site and server carried from [sinceSlot] on; the service forgets what is before it (API rev 49).
  Future<pb.UsageResponse> usage({int sinceSlot = 0});
  Future<pb.ExitIpResponse> exitIp();

  /// The address the internet sees outside the VPN (API rev 44).
  Future<pb.ExitIpResponse> directIp();

  /// A new Cloudflare WARP account ([id] empty), or new keys or a license for one (API rev 48).
  Future<pb.WarpAccountResponse> warpAccount({String id = '', String token = '', required String tunnel, String license = ''});

  /// What Cloudflare says of a WARP account, and taking this device off it (API rev 48).
  Future<pb.WarpInfoResponse> warpInfo(String id, String token);
  Future<void> warpRemove(String id, String token);

  /// Tries the places WARP answers at, each as it is known; only while the VPN is off. And what works around the VPN. (API rev 48)
  Stream<pb.WarpScanEvent> warpScan(List<int> keys, {String serverName = ''});
  Future<pb.CheckNetworkResponse> checkNetwork();

  /// Sends a request through each of the request's servers, beside the connection and with the VPN on or off, each result as it is known
  /// (API rev 51); cancelling the subscription ends it.
  Stream<pb.TestEvent> tryServers(pb.TryServersRequest request);

  /// Measures the line through the default server (API rev 44); cancelling the subscription ends the test.
  Stream<pb.SpeedTestEvent> speedTest();

  /// Asks the service to measure the default server now; the result arrives in its status.
  Future<void> runLatency();
  Future<pb.ServerCountriesResponse> serverCountries(List<String> ids);
  Future<pb.RouteResult> routeTest(String query);
  Future<pb.ConnectionsResponse> connections({int closedSinceMs = 0});
  Future<void> closeConnections(List<String> ids);
  Future<pb.LogsResponse> logs();
  Future<void> answer(String id, String username, String password);
  Future<void> restart();

  // The stateless parsers (the core's Tools service).
  Future<pb.Nodes> parseLinks(String text);

  /// Reads the servers of a file (API rev 54). [password] opens the certificates in it.
  Future<pb.Nodes> parseFile(List<int> data, {String password = ''});
  Future<pb.TunnelCheck> checkProfile(String text);
  Future<pb.Entries> parseEntries(String text, {String format = 'import', bool wantLines = false});
  Future<void> checkRules(pb.RuleSpec rules);
  Future<pb.RuleSetInfo> checkRuleSet(List<int> data);
  Future<pb.CanonEntriesResponse> canonEntries(List<String> lines);
}

class LinkedService implements ServiceApi {
  LinkedService(this.link, {this.revive});
  final DaemonLink link;

  /// Brings the service back when a call finds it gone (Android, where the system can end the core); whether it is back. The call is
  /// then made once more. Null where the service is not the app's to start.
  final Future<bool> Function()? revive;

  /// [call], and once more after [revive] when the service could not be reached.
  Future<T> _call<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on GrpcError catch (e) {
      final r = revive;
      if (e.code != StatusCode.unavailable || r == null || !await r()) rethrow;
      return call();
    }
  }

  @override
  Future<pb.StatusResponse?> status() => link.status();
  @override
  Future<void> apply(pb.Snapshot snapshot) => _call(() => link.supervisor.apply(pb.ApplyRequest(snapshot: snapshot)).then((_) {}));
  @override
  Future<pb.TestResponse> test(List<String> ids, {String method = '', String url = '', int timeoutMs = 0}) =>
      _call(() => link.supervisor.test(pb.TestRequest(ids: ids, method: method, url: url, timeoutMs: timeoutMs)));
  @override
  Stream<pb.WatchEvent> watch() => link.supervisor.watch(pb.WatchRequest());
  @override
  Stream<pb.TestEvent> testStream(List<String> ids, {String method = '', String url = '', int timeoutMs = 0}) =>
      // A deadline on the whole run: the service's own watchdog ends a stuck test after three times its timeout, so a run that is still
      // going long after that is not coming back.
      link.supervisor.testStream(
        pb.TestStreamRequest(ids: ids, method: method, url: url, timeoutMs: timeoutMs),
        options: CallOptions(timeout: Duration(milliseconds: (timeoutMs > 0 ? timeoutMs : 5000) * 3 * ((ids.length + 7) ~/ 8) + 15000)),
      );
  @override
  Future<pb.TrafficResponse> traffic({int sinceBucket = 0, int sinceSpeedMs = 0}) =>
      _call(() => link.supervisor.traffic(pb.TrafficRequest(sinceBucket: Int64(sinceBucket), sinceSpeedMs: Int64(sinceSpeedMs))));
  @override
  Future<pb.UsageResponse> usage({int sinceSlot = 0}) => _call(() => link.supervisor.usage(pb.UsageRequest(sinceSlot: Int64(sinceSlot))));
  @override
  Future<pb.ExitIpResponse> exitIp() => _call(() => link.supervisor.exitIp(pb.ExitIpRequest()));
  @override
  Future<pb.ExitIpResponse> directIp() => _call(() => link.supervisor.directIp(pb.DirectIpRequest(), options: CallOptions(timeout: const Duration(seconds: 20))));
  // Not through _call: sent again, a first try whose answer was lost would leave an account nobody uses.
  @override
  Future<pb.WarpAccountResponse> warpAccount({String id = '', String token = '', required String tunnel, String license = ''}) =>
      link.supervisor.warpAccount(pb.WarpAccountRequest(id: id, token: token, tunnel: tunnel, license: license), options: CallOptions(timeout: const Duration(seconds: 40)));
  @override
  Future<pb.WarpInfoResponse> warpInfo(String id, String token) => link.supervisor.warpInfo(pb.WarpInfoRequest(id: id, token: token), options: CallOptions(timeout: const Duration(seconds: 40)));
  @override
  Future<void> warpRemove(String id, String token) => link.supervisor.warpRemove(pb.WarpRemoveRequest(id: id, token: token), options: CallOptions(timeout: const Duration(seconds: 40)));
  @override
  Stream<pb.WarpScanEvent> warpScan(List<int> keys, {String serverName = ''}) =>
      link.supervisor.warpScan(pb.WarpScanRequest(keys: keys, serverName: serverName), options: CallOptions(timeout: const Duration(minutes: 2)));
  @override
  Future<pb.CheckNetworkResponse> checkNetwork() => _call(() => link.supervisor.checkNetwork(pb.CheckNetworkRequest(), options: CallOptions(timeout: const Duration(seconds: 20))));
  @override
  Stream<pb.TestEvent> tryServers(pb.TryServersRequest request) => link.supervisor.tryServers(request, options: CallOptions(timeout: const Duration(minutes: 1)));
  @override
  Stream<pb.SpeedTestEvent> speedTest() => link.supervisor.speedTest(pb.SpeedTestRequest(), options: CallOptions(timeout: const Duration(minutes: 3)));
  @override
  Future<void> runLatency() => _call(() => link.supervisor.runLatency(pb.RunLatencyRequest()).then((_) {}));
  @override
  Future<pb.ServerCountriesResponse> serverCountries(List<String> ids) => _call(() => link.supervisor.serverCountries(pb.ServerCountriesRequest(ids: ids)));
  @override
  Future<pb.RouteResult> routeTest(String query) => _call(() => link.supervisor.routeTest(pb.RouteTestRequest(query: query)));
  @override
  Future<pb.ConnectionsResponse> connections({int closedSinceMs = 0}) =>
      _call(() => link.supervisor.connections(pb.ConnectionsRequest(closedSinceMs: Int64(closedSinceMs))));
  @override
  Future<void> closeConnections(List<String> ids) =>
      _call(() => link.supervisor.closeConnections(pb.CloseConnectionsRequest(ids: ids)).then((_) {}));
  @override
  Future<pb.LogsResponse> logs() => _call(() => link.supervisor.logs(pb.LogsRequest()));
  @override
  Future<void> answer(String id, String username, String password) =>
      _call(() => link.supervisor.answer(pb.AnswerRequest(id: id, username: username, password: password)).then((_) {}));
  @override
  Future<void> restart() => _call(() => link.supervisor.restart(pb.RestartRequest()).then((_) {}));
  @override
  Future<pb.Nodes> parseLinks(String text) => _call(() => link.tools.parseLinks(pb.ParseLinksRequest(text: text)));
  @override
  Future<pb.Nodes> parseFile(List<int> data, {String password = ''}) => _call(() => link.tools.parseLinks(pb.ParseLinksRequest(data: data, password: password)));
  @override
  Future<pb.TunnelCheck> checkProfile(String text) => _call(() => link.tools.checkProfile(pb.CheckProfileRequest(text: text)));
  @override
  Future<pb.Entries> parseEntries(String text, {String format = 'import', bool wantLines = false}) =>
      _call(() => link.tools.parseEntries(pb.ParseEntriesRequest(text: text, format: format, wantLines: wantLines)));
  @override
  Future<void> checkRules(pb.RuleSpec rules) => _call(() => link.tools.checkRules(pb.CheckRulesRequest(rules: rules)).then((_) {}));
  @override
  Future<pb.RuleSetInfo> checkRuleSet(List<int> data) => _call(() => link.tools.checkRuleSet(pb.CheckRuleSetRequest(data: data)));
  @override
  Future<pb.CanonEntriesResponse> canonEntries(List<String> lines) => _call(() => link.tools.canonEntries(pb.CanonEntriesRequest(lines: lines)));
}

/// What the UI shows of the service.
class SyncState {
  const SyncState({this.link = LinkState.down, this.status, this.problems = const {}, this.error, this.heard = false, this.pushes = 0, this.downSince});
  final LinkState link;
  final pb.StatusResponse? status;

  /// Servers that were left out of the last snapshot, and why.
  final Map<String, String> problems;

  /// Why the last push failed (null when it went through).
  final String? error;

  /// Whether the service has answered at least once.
  final bool heard;

  /// How many snapshots the service has accepted. Things that need the service to know the servers (their countries) wait for it to grow.
  final int pushes;

  /// Since when a service that had answered does not; null while it answers, or when it never has.
  final DateTime? downSince;
}

/// Keeps the service on the desired state: the port of the Swift `ServiceLink`. The service keeps nothing, so it needs the
/// snapshot after every change and again whenever it restarts (its boot ID changes) or is updated (its revision changes).
///
/// Rules, each with a test:
///  * Nothing is pushed before the service has answered once: its revision is unknown, and a chain would be left out as if the
///    service were old, and with it the selected server.
///  * A server that failed stays failed until a snapshot names it in `retry`, which only a user action adds (retrying bad
///    credentials locks accounts). The set is cleared only after a push that went through; a failed push keeps it.
///  * One push at a time, so an older snapshot never lands after a newer one: a change made in flight is sent when it ends.
///  * A burst of changes is one push (a short settle time), but an off is never lost in one (see [turnedOff]).
class SupervisorSync {
  SupervisorSync(this._api, this._input, {this.settle = const Duration(milliseconds: 150), this._onState});

  final ServiceApi _api;

  /// Builds the snapshot from what the app holds now. [retry] and [loadAll] are this class's, handed over to be sent.
  final Future<BuiltSnapshot> Function(Set<String> retry, bool loadAll, int? serviceRev) _input;
  final Duration settle;
  final void Function(SyncState)? _onState;

  SyncState state = const SyncState();
  String? _bootId;
  int? _rev;
  bool _dirty = true;
  bool _pushing = false;
  bool loadAll = false;
  final _retry = <String>{};
  Timer? _timer;
  bool _disposed = false;
  int _pushes = 0;

  /// The VPN was turned off and the service has not been told yet. On again before that is a new connection, not the old one going on:
  /// the off is sent first.
  bool get offDue => _offDue;
  bool _offDue = false;
  void turnedOff() => _offDue = true;

  /// Something changed: send the snapshot soon.
  void markDirty() {
    _dirty = true;
    _timer?.cancel();
    _timer = Timer(settle, () => unawaited(_push()));
  }

  /// The user asked: a server (or `*` for all) that failed may be tried again.
  void retry(Iterable<String> ids) {
    _retry.addAll(ids);
    markDirty();
  }

  /// Sends what the app holds now and waits for the answer. Null once the service has taken it, else why not.
  Future<String?> flush() async {
    if (_rev == null || state.link != LinkState.up) return 'The service is not running.';
    _timer?.cancel();
    _dirty = true;
    // A push on its way sends again by itself, as what it holds may be older than this.
    while (_pushing && !_disposed) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    if (_dirty) await _push();
    return _dirty ? state.error ?? 'The service did not answer.' : null;
  }

  /// One round: ask the service how it is and push what is due. Call it every few seconds.
  Future<void> poll() async {
    if (_disposed) return;
    final s = await _api.status();
    if (_disposed) return;
    await onStatus(s);
  }

  /// A status, from a poll or from the service's stream: the same handling, so a new boot or revision pushes the snapshot either way.
  Future<void> onStatus(pb.StatusResponse? s) async {
    if (_disposed) return;
    final link = DaemonLink.stateOf(s);
    if (s == null || link == LinkState.tooOld) {
      _emit(SyncState(pushes: _pushes, link: link, status: s, problems: state.problems, error: state.error, heard: state.heard || s != null,
          downSince: s == null && state.heard ? state.downSince ?? DateTime.now() : null));
      if (s == null) return;
      // A service older than the app needs is heard but never driven.
      _note(s);
      return;
    }
    _note(s);
    _emit(SyncState(pushes: _pushes, link: link, status: s, problems: state.problems, error: state.error, heard: true));
    if (_dirty) await _push();
  }

  void _note(pb.StatusResponse s) {
    if (_bootId != s.bootId) {
      _bootId = s.bootId;
      _dirty = true;
    }
    if (_rev != s.apiRev) {
      _rev = s.apiRev;
      _dirty = true;
    }
  }

  Future<void> _push() async {
    if (_pushing || _rev == null || state.link != LinkState.up) return; // stays dirty until the service has answered
    _pushing = true;
    try {
      do {
        if (_disposed) return;
        final sentRetry = {..._retry};
        final BuiltSnapshot built;
        try {
          built = await _input(sentRetry, loadAll, _rev);
        } catch (e) {
          // What the snapshot is built from couldn't be read: nothing is sent, and the next poll tries again.
          _dirty = true;
          if (!_disposed) _emit(SyncState(pushes: _pushes, link: state.link, status: state.status, problems: state.problems, error: '$e', heard: true));
          return;
        }
        if (_disposed) return;
        _dirty = false;
        try {
          if (_offDue && built.snapshot.vpn) {
            await _api.apply(built.snapshot..vpn = false);
            built.snapshot.vpn = true;
          }
          _offDue = false;
          await _api.apply(built.snapshot);
        } catch (e) {
          _dirty = true; // sent again at the next poll
          _emit(SyncState(pushes: _pushes, link: state.link, status: state.status, problems: built.problems, error: _why(e), heard: true));
          return;
        }
        _retry.removeAll(sentRetry);
        _pushes++;
        // Read the status again now, not at the next poll: what was just applied (another server chosen) shows in it, and the old
        // reading (up to a poll old) would show the new server as not connected until then.
        var status = state.status;
        try {
          status = await _api.status() ?? status;
        } catch (_) {}
        if (_disposed) return;
        _emit(SyncState(pushes: _pushes, link: state.link, status: status, problems: built.problems, heard: true));
      } while (_dirty);
    } finally {
      _pushing = false;
    }
  }

  /// What the service said, without the transport's wrapping: the person reads it.
  static String _why(Object e) => e is GrpcError ? (e.message ?? e.codeName) : '$e';

  void _emit(SyncState s) {
    state = s;
    _onState?.call(s);
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
  }
}
