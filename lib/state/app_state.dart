import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import 'mock_data.dart';
import 'prefs.dart';

// ───────────────────────── Navigation

enum Destination { home, servers, routing, statistics, general, advanced, about }

const mainPages = [Destination.home, Destination.servers, Destination.routing, Destination.statistics];
const settingsPages = [Destination.general, Destination.advanced, Destination.about];

/// The open page, and the one before it (the page change slides toward the new one, in the sidebar's order).
class Nav {
  const Nav(this.page, this.previous);
  final Destination page;
  final Destination previous;
  bool get forward => page.index >= previous.index;
}

class NavNotifier extends Notifier<Nav> {
  @override
  Nav build() => const Nav(Destination.home, Destination.home);
  void go(Destination d) => state = Nav(d, state.page);
}

final navProvider = NotifierProvider<NavNotifier, Nav>(NavNotifier.new);

/// Bumped when the open page's button is pressed again: the page scrolls to its top.
class ScrollTopNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void request() => state++;
}

final scrollTopProvider = NotifierProvider<ScrollTopNotifier, int>(ScrollTopNotifier.new);

// ───────────────────────── Connection (fake until the logic layer)

class ConnectionState {
  const ConnectionState({this.phase = Phase.off, this.since, this.error});
  final Phase phase;
  final DateTime? since;
  final String? error;
}

class ConnectionNotifier extends Notifier<ConnectionState> {
  Timer? _timer;

  @override
  ConnectionState build() {
    ref.onDispose(() => _timer?.cancel());
    return const ConnectionState();
  }

  void toggle() {
    switch (state.phase) {
      case Phase.off || Phase.failed:
        _connect();
      case Phase.connecting || Phase.on:
        _timer?.cancel();
        state = const ConnectionState();
    }
  }

  void _connect() {
    _timer?.cancel();
    final server = ref.read(serversProvider).selected;
    state = const ConnectionState(phase: Phase.connecting);
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (server?.needsAuth ?? false) {
        state = const ConnectionState(phase: Phase.failed, error: 'needs_auth');
      } else {
        state = ConnectionState(phase: Phase.on, since: DateTime.now());
      }
    });
  }

  void retry() => _connect();
}

final connectionProvider = NotifierProvider<ConnectionNotifier, ConnectionState>(ConnectionNotifier.new);

// ───────────────────────── Servers

class ServersState {
  const ServersState({
    required this.servers,
    required this.subscriptions,
    this.selectedId,
    this.testing = const {},
    this.pings = const {},
    this.query = '',
    this.pingFilter,
    this.updating = const {},
  });

  final List<Server> servers;
  final List<Subscription> subscriptions;
  final String? selectedId;

  /// Group ids being tested; `''` is the hand-added group and `'*'` is every server.
  final Set<String> testing;

  /// Server id → milliseconds (null is a timeout).
  final Map<String, int?> pings;
  final String query;

  /// Only servers that answered, or answered under this many ms; null shows all.
  final int? pingFilter;
  final Set<String> updating;

  Server? get selected {
    for (final s in servers) {
      if (s.id == selectedId) return s;
    }
    return null;
  }

  ServersState copyWith({
    List<Server>? servers,
    String? selectedId,
    Set<String>? testing,
    Map<String, int?>? pings,
    String? query,
    int? pingFilter,
    bool clearFilter = false,
    Set<String>? updating,
  }) =>
      ServersState(
        servers: servers ?? this.servers,
        subscriptions: subscriptions,
        selectedId: selectedId ?? this.selectedId,
        testing: testing ?? this.testing,
        pings: pings ?? this.pings,
        query: query ?? this.query,
        pingFilter: clearFilter ? null : (pingFilter ?? this.pingFilter),
        updating: updating ?? this.updating,
      );
}

class ServersNotifier extends Notifier<ServersState> {
  final _rnd = Random(7);

  @override
  ServersState build() => const ServersState(servers: MockData.servers, subscriptions: MockData.subscriptions, selectedId: 's1');

  void select(String id) => state = state.copyWith(selectedId: id);
  void setQuery(String q) => state = state.copyWith(query: q);
  void setPingFilter(int? ms) => state = ms == null ? state.copyWith(clearFilter: true) : state.copyWith(pingFilter: ms, pings: state.pings);

  void remove(String id) => state = state.copyWith(servers: [...state.servers.where((s) => s.id != id)]);

  void add(Server s) => state = state.copyWith(servers: [...state.servers, s]);

  /// Fake test: results arrive one at a time.
  Future<void> test({String? groupId, bool all = false}) async {
    final key = all ? '*' : (groupId ?? '');
    if (state.testing.contains(key)) return;
    state = state.copyWith(testing: {...state.testing, key});
    final targets = state.servers.where((s) => all || s.groupId == groupId).toList();
    for (final s in targets) {
      await Future<void>.delayed(Duration(milliseconds: 90 + _rnd.nextInt(160)));
      final timeout = _rnd.nextInt(10) == 0;
      final ms = timeout ? null : 40 + _rnd.nextInt(520);
      state = state.copyWith(pings: {...state.pings, s.id: ms});
    }
    state = state.copyWith(testing: {...state.testing}..remove(key));
  }

  Future<void> updateSubscription(String id) async {
    state = state.copyWith(updating: {...state.updating, id});
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    state = state.copyWith(updating: {...state.updating}..remove(id));
  }
}

final serversProvider = NotifierProvider<ServersNotifier, ServersState>(ServersNotifier.new);

/// Folded subscription groups (the preference stores their ids).
class CollapsedNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final raw = ref.read(prefsProvider).get(K.collapsed);
    return raw.isEmpty ? {} : raw.split(',').toSet();
  }

  void toggle(String id) {
    final next = {...state};
    next.contains(id) ? next.remove(id) : next.add(id);
    state = next;
    ref.read(prefsProvider.notifier).set(K.collapsed, next.join(','));
  }
}

final collapsedProvider = NotifierProvider<CollapsedNotifier, Set<String>>(CollapsedNotifier.new);

// ───────────────────────── Routing

class RulesState {
  const RulesState({
    required this.rules,
    required this.profiles,
    this.profileId = 'p1',
    this.routingOn = true,
    this.defaultAction = RuleAction.tunnel,
    this.defaultServerId,
    this.query = '',
  });

  final List<RoutingRule> rules;
  final List<RoutingProfile> profiles;
  final String profileId;
  final bool routingOn;
  final RuleAction defaultAction;

  /// The server of the default route when the action is `tunnel`; null is the active server.
  final String? defaultServerId;
  final String query;

  RulesState copyWith({
    List<RoutingRule>? rules,
    List<RoutingProfile>? profiles,
    String? profileId,
    bool? routingOn,
    RuleAction? defaultAction,
    String? defaultServerId,
    bool clearDefaultServer = false,
    String? query,
  }) =>
      RulesState(
        rules: rules ?? this.rules,
        profiles: profiles ?? this.profiles,
        profileId: profileId ?? this.profileId,
        routingOn: routingOn ?? this.routingOn,
        defaultAction: defaultAction ?? this.defaultAction,
        defaultServerId: clearDefaultServer ? null : (defaultServerId ?? this.defaultServerId),
        query: query ?? this.query,
      );
}

class RulesNotifier extends Notifier<RulesState> {
  @override
  RulesState build() => const RulesState(rules: MockData.rules, profiles: MockData.profiles);

  void setRouting(bool on) => state = state.copyWith(routingOn: on);
  void setQuery(String q) => state = state.copyWith(query: q);
  void setProfile(String id) => state = state.copyWith(profileId: id);
  void setDefault(RuleAction a, {String? serverId}) =>
      state = state.copyWith(defaultAction: a, defaultServerId: serverId, clearDefaultServer: serverId == null);

  void setAction(String ruleId, RuleAction a, {String? serverId}) => state = state.copyWith(rules: [
        for (final r in state.rules) r.id == ruleId ? r.copyWith(action: a, serverId: serverId, clearServer: a != RuleAction.tunnel) : r,
      ]);

  void remove(String id) => state = state.copyWith(rules: [...state.rules.where((r) => r.id != id)]);

  void add(RoutingRule r) => state = state.copyWith(rules: [...state.rules, r]);

  void addProfile(String name) {
    final id = 'p${state.profiles.length + 1}${name.hashCode}';
    state = state.copyWith(profiles: [...state.profiles, RoutingProfile(id, name)], profileId: id, rules: const []);
  }

  void renameProfile(String id, String name) =>
      state = state.copyWith(profiles: [for (final p in state.profiles) p.id == id ? RoutingProfile(id, name) : p]);

  void removeProfile(String id) {
    if (state.profiles.length < 2) return;
    final rest = [...state.profiles.where((p) => p.id != id)];
    state = state.copyWith(profiles: rest, profileId: state.profileId == id ? rest.first.id : state.profileId);
  }

  void retryDownload(String id) => state = state.copyWith(rules: [
        for (final r in state.rules)
          r.id == id
              ? RoutingRule(id: r.id, name: r.name, note: 'URL · updated just now · 1 380 entries', action: r.action, serverId: r.serverId, kind: r.kind, entries: 1380)
              : r,
      ]);
}

final rulesProvider = NotifierProvider<RulesNotifier, RulesState>(RulesNotifier.new);

// ───────────────────────── Traffic (Home's speed cards)

class TrafficState {
  const TrafficState({
    this.down = 0,
    this.up = 0,
    this.downHistory = const [],
    this.upHistory = const [],
    this.sessionDown = 0,
    this.sessionUp = 0,
    this.peakDown = 0,
    this.peakUp = 0,
  });

  /// Bytes per second.
  final double down, up;
  final List<double> downHistory, upHistory;
  final int sessionDown, sessionUp;
  final double peakDown, peakUp;
}

class TrafficNotifier extends Notifier<TrafficState> {
  Timer? _timer;
  final _rnd = Random();
  double _dn = 3.2e6, _upn = 4e5;

  @override
  TrafficState build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(connectionProvider.select((c) => c.phase), (_, p) {
      _timer?.cancel();
      if (p == Phase.on) {
        _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      } else {
        state = const TrafficState();
      }
    });
    return const TrafficState();
  }

  void _tick() {
    // A smooth random walk so the meter looks like a real link.
    _dn = (_dn * (0.85 + _rnd.nextDouble() * 0.35) + _rnd.nextDouble() * 1.2e6).clamp(2e4, 2.4e7);
    _upn = (_upn * (0.8 + _rnd.nextDouble() * 0.4) + _rnd.nextDouble() * 1.5e5).clamp(5e3, 2.5e6);
    List<double> push(List<double> h, double v) => [...(h.length >= 28 ? h.sublist(h.length - 27) : h), v];
    state = TrafficState(
      down: _dn,
      up: _upn,
      downHistory: push(state.downHistory, _dn),
      upHistory: push(state.upHistory, _upn),
      sessionDown: state.sessionDown + _dn.round(),
      sessionUp: state.sessionUp + _upn.round(),
      peakDown: max(state.peakDown, _dn),
      peakUp: max(state.peakUp, _upn),
    );
  }
}

final trafficProvider = NotifierProvider<TrafficNotifier, TrafficState>(TrafficNotifier.new);

// ───────────────────────── Latency card

class LatencyState {
  const LatencyState({this.running = false, this.progress = 0, this.result});
  final bool running;

  /// Requests sent, 0 to 10.
  final int progress;
  final LatencyResult? result;
}

class LatencyNotifier extends Notifier<LatencyState> {
  final _rnd = Random();

  @override
  LatencyState build() {
    ref.listen(connectionProvider.select((c) => c.phase), (prev, p) {
      if (p == Phase.on) {
        run();
      } else {
        state = const LatencyState();
      }
    });
    return const LatencyState();
  }

  Future<void> run() async {
    if (state.running || ref.read(connectionProvider).phase != Phase.on) return;
    final id = ref.read(serversProvider).selectedId ?? '';
    state = LatencyState(running: true, result: state.result);
    for (var i = 1; i <= 10; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 170));
      if (ref.read(connectionProvider).phase != Phase.on) return;
      state = LatencyState(running: true, progress: i, result: state.result);
    }
    state = LatencyState(
      result: LatencyResult(pingMs: 60 + _rnd.nextInt(260), jitterMs: 2 + _rnd.nextInt(30), loss: _rnd.nextInt(8) == 0 ? 0.1 : 0, serverId: id),
    );
  }
}

final latencyProvider = NotifierProvider<LatencyNotifier, LatencyState>(LatencyNotifier.new);

// ───────────────────────── Statistics

final statsProvider = Provider.family<List<StatBucket>, StatsRange>((ref, range) => MockData.stats(range, DateTime.now()));
