import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;

import '../domain/describe.dart';
import '../domain/names.dart';
import '../domain/smart_lists.dart';
import '../domain/releases.dart';
import '../domain/server_form.dart' as form;
import '../domain/snapshot_builder.dart';
import '../domain/stats.dart';
import '../domain/subscription_sync.dart';
import '../domain/sync.dart';
import '../link/daemon_link.dart';
import '../models/models.dart';
import '../net/http.dart';
import '../store/database.dart' as db;
import '../store/database.dart' show RulesCompanion, ServersCompanion, SubscriptionsCompanion, TrafficBucketsCompanion;
import '../store/repository.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'prefs.dart';
import 'services.dart';
import 'smart_select.dart';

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

// ───────────────────────── Servers

class ServersState {
  const ServersState({
    required this.servers,
    required this.subscriptions,
    this.selectedId,
    this.testing = const {},
    this.pings = const {},
    this.pingErrors = const {},
    this.query = '',
    this.pingFilter,
    this.updating = const {},
    this.message,
  });

  final List<Server> servers;
  final List<Subscription> subscriptions;
  final String? selectedId;

  /// Group ids being tested; `''` is the hand-added group and `'*'` is every server.
  final Set<String> testing;

  /// Server id → milliseconds (null is a timeout).
  final Map<String, int?> pings;

  /// Server id → why its test failed, when it was not a plain timeout ("Not loaded", a TLS error...).
  final Map<String, String> pingErrors;
  final String query;

  /// Only servers that answered, or answered under this many ms; null shows all.
  final int? pingFilter;
  final Set<String> updating;

  /// The last thing that went wrong, for the page to show (a refused removal, a failed update).
  final String? message;

  Server? get selected {
    for (final s in servers) {
      if (s.id == selectedId) return s;
    }
    return null;
  }

  ServersState copyWith({
    List<Server>? servers,
    List<Subscription>? subscriptions,
    String? selectedId,
    Set<String>? testing,
    Map<String, int?>? pings,
    Map<String, String>? pingErrors,
    String? query,
    int? pingFilter,
    bool clearFilter = false,
    Set<String>? updating,
    String? message,
    bool clearMessage = false,
  }) =>
      ServersState(
        servers: servers ?? this.servers,
        subscriptions: subscriptions ?? this.subscriptions,
        selectedId: selectedId ?? this.selectedId,
        testing: testing ?? this.testing,
        pings: pings ?? this.pings,
        pingErrors: pingErrors ?? this.pingErrors,
        query: query ?? this.query,
        pingFilter: clearFilter ? null : (pingFilter ?? this.pingFilter),
        updating: updating ?? this.updating,
        message: clearMessage ? null : (message ?? this.message),
      );
}

class ServersNotifier extends Notifier<ServersState> {
  // What lives only in the UI; the notifier outlives the rebuilds that follow a change in the database.
  var _pings = <String, int?>{};
  var _pingErrors = <String, String>{};
  var _testing = <String>{};
  var _updating = <String>{};
  var _query = '';
  int? _pingFilter;
  String? _message;

  @override
  ServersState build() {
    ref.listen(syncProvider.select((s) => s.pushes), (_, _) => unawaited(_locate()));
    final rows = ref.watch(serverRowsProvider).value ?? const <db.Server>[];
    final subs = ref.watch(subscriptionRowsProvider).value ?? const <db.Subscription>[];
    final selected = ref.watch(prefsProvider.select((p) => p.get(D.selectedServer)));
    // Rebuilt when a server's sign-in is refused (the service reports it failed); the sync itself changes every poll.
    ref.watch(syncProvider.select((s) => ([for (final e in s.status?.tunnels.entries ?? const <MapEntry<String, pb.TunnelStatus>>[]) if (e.value.state == 'failed' || e.value.state == 'needs_auth') e.key]..sort()).join(',')));
    ref.watch(secretsChangesProvider);
    final secrets = ref.read(secretsProvider);
    return ServersState(
      servers: [
        for (final r in rows)
          Server(
            id: r.id,
            name: r.name,
            protocol: describeProtocol(r.protocol, r.options),
            flag: flagOf(r.country),
            groupId: r.subscriptionId,
            cdn: r.country == 'XC',
            needsAuth: r.needsAuth && (secrets.isRefused(r.id) || secrets.serverSecret(r.id) == null),
          ),
      ],
      subscriptions: [
        for (final s in subs)
          Subscription(
            id: s.id,
            name: s.name,
            usedGb: s.usedBytes == null ? null : s.usedBytes! / 1e9,
            totalGb: s.totalBytes == null ? null : s.totalBytes! / 1e9,
            expiresInDays: s.expiresAt?.difference(DateTime.now()).inDays,
            updatedMinutesAgo: s.updatedAt == null ? 0 : DateTime.now().difference(s.updatedAt!).inMinutes,
          ),
      ],
      selectedId: selected.isEmpty && rows.isNotEmpty ? rows.first.id : selected,
      testing: _testing,
      pings: _pings,
      pingErrors: _pingErrors,
      query: _query,
      pingFilter: _pingFilter,
      updating: _updating,
      message: _message,
    );
  }

  void _set({Set<String>? testing, Map<String, int?>? pings, Map<String, String>? pingErrors, Set<String>? updating, String? message, bool clearMessage = false}) {
    if (testing != null) _testing = testing;
    if (pings != null) _pings = pings;
    if (pingErrors != null) _pingErrors = pingErrors;
    if (updating != null) _updating = updating;
    if (clearMessage) _message = null;
    if (message != null) _message = message;
    state = state.copyWith(testing: _testing, pings: _pings, pingErrors: _pingErrors, updating: _updating, message: _message, clearMessage: clearMessage);
  }

  Repository get _repo => ref.read(repoProvider);

  void select(String id) => ref.read(prefsProvider.notifier).set(D.selectedServer, id);
  void setQuery(String q) {
    _query = q;
    state = state.copyWith(query: q);
  }

  void setPingFilter(int? ms) {
    _pingFilter = ms;
    state = ms == null ? state.copyWith(clearFilter: true) : state.copyWith(pingFilter: ms);
  }

  void clearMessage() => _set(clearMessage: true);

  /// Shows numbers measured elsewhere (Auto Select's check) on the rows, as a manual test's.
  void recordPings(Map<String, int?> results) => _set(pings: {..._pings, ...results});

  /// Removes a server. Returns why it can't be, or null.
  Future<String?> remove(String id) async {
    try {
      await _repo.removeServer(id);
    } on StoreError catch (e) {
      _set(message: e.message);
      return e.message;
    }
    await ref.read(secretsProvider).removeServer(id);
    await _pruneSmartLists();
    if (ref.read(prefsProvider).get(D.selectedServer) == id) ref.read(prefsProvider.notifier).set(D.selectedServer, '');
    return null;
  }

  /// A removed server leaves every custom list; a list left empty that was in use sends Auto Select back to every server.
  Future<void> _pruneSmartLists() async {
    final prefs = ref.read(prefsProvider.notifier);
    final p = ref.read(prefsProvider);
    final existing = {for (final s in await _repo.servers()) s.id};
    final lists = withoutServers(decodeSmartLists(p.get(K.smartLists)), existing);
    await prefs.set(K.smartLists, encodeSmartLists(lists));
    await prefs.set(K.smartScope, validScope(p.get(K.smartScope), lists));
  }

  /// Tests servers one per call, eight at a time. A "connect" test goes through the engine, so it needs the connection on; the
  /// TCP and ping methods time the server itself and need nothing.
  Future<void> test({String? groupId, bool all = false}) async {
    final key = all ? '*' : (groupId ?? '');
    if (_testing.contains(key)) return;
    final targets = [for (final s in state.servers) if (all || s.groupId == groupId) s.id];
    if (targets.isEmpty) return;
    _set(testing: {..._testing, key});
    final p = ref.read(prefsProvider);
    final method = p.get(K.testMethod);
    final api = ref.read(apiProvider);
    var next = 0;
    Future<void> worker() async {
      while (next < targets.length) {
        final id = targets[next++];
        int? ms;
        String? why;
        try {
          final r = await api.test([id], method: method == 'connect' ? '' : method, url: p.get(K.testUrl), timeoutMs: p.get(K.testTimeout) * 1000);
          final t = r.results[id];
          ms = t != null && t.error.isEmpty && t.ms > 0 ? t.ms : null;
          if (ms == null && t != null && t.error.isNotEmpty && t.error != 'Timeout') why = t.detail.isNotEmpty ? '${t.error}: ${t.detail}' : t.error;
        } on GrpcError catch (e) {
          why = e.message ?? 'The service did not answer.';
        } catch (e) {
          why = '$e';
        }
        if (why != null) debugPrint('test $id: $why');
        final errors = {..._pingErrors};
        why == null ? errors.remove(id) : errors[id] = why;
        _set(pings: {..._pings, id: ms}, pingErrors: errors);
      }
    }

    await Future.wait([for (var i = 0; i < 8; i++) worker()]);
    _set(testing: {..._testing}..remove(key));
    if (all) unawaited(ref.read(smartSelectProvider.notifier).applyAfterTest());
  }

  // ───── adding

  /// Adds the servers in pasted text (share links, a sing-box or WireGuard configuration). Returns how many were added and
  /// why others were skipped.
  Future<({int added, List<String> skipped})> addFromText(String text, {String? subscriptionId}) async {
    final nodes = await ref.read(apiProvider).parseLinks(text);
    var added = 0;
    for (final n in nodes.nodes) {
      await _repo.addServer(
        name: n.name,
        protocol: n.protocol,
        options: utf8.decode(n.options),
        subscriptionId: subscriptionId,
        sourceSha: hashOptions(utf8.decode(n.options)),
        warning: n.warning,
      );
      added++;
    }
    if (added > 0 && ref.read(prefsProvider).get(D.selectedServer).isEmpty) {
      final first = (await _repo.servers()).first;
      select(first.id);
    }
    return (added: added, skipped: [for (final s in nodes.skipped) '${s.label}: ${s.reason}']);
  }

  /// Adds an OpenVPN profile after the core has checked it.
  Future<void> addOpenVpn(String name, String profile) async {
    final check = await ref.read(apiProvider).checkProfile(profile);
    if (check.refused.isNotEmpty) throw StoreError(check.refused);
    final s = await _repo.addServer(
      name: name,
      protocol: 'openvpn',
      options: profile,
      needsAuth: check.needsAuth,
      keyEncrypted: check.keyEncrypted,
      warning: check.scripts.isEmpty ? '' : 'Runs ${check.scripts.join(', ')}',
    );
    if (ref.read(prefsProvider).get(D.selectedServer).isEmpty) select(s.id);
  }

  final _locateTried = <String, DateTime>{};

  /// The country of each server, for the flags: the service looks the address up offline, a batch at a time. It knows the servers
  /// only from the snapshot it was last given, so this runs after each accepted snapshot, not when the row is added. A server
  /// that gets no answer is asked again after an hour.
  Future<void> _locate() async {
    try {
      final now = DateTime.now();
      final servers = (await _repo.servers())
          .where((s) => (s.country.isEmpty || s.countryAt == null) && now.difference(_locateTried[s.id] ?? DateTime.fromMillisecondsSinceEpoch(0)) > const Duration(hours: 1))
          .toList();
      for (final s in servers) {
        _locateTried[s.id] = now;
      }
      for (var i = 0; i < servers.length; i += 40) {
        final batch = servers.skip(i).take(40).toList();
        final r = await ref.read(apiProvider).serverCountries([for (final s in batch) s.id]);
        for (final s in batch) {
          final c = r.countries[s.id];
          if (c != null) await _repo.updateServer(s.id, ServersCompanion(country: Value(c), countryAt: Value(DateTime.now())));
        }
      }
    } catch (_) {
      // Flags are a courtesy: the service may be down or busy, and the next change asks again.
    }
  }

  // ───── subscriptions

  Future<Subscription?> addSubscription(String name, String url, {String userAgent = '', int max = 0, String include = '', String exclude = '', String udpRelay = '', String allowInsecure = '', String tcpFastOpen = ''}) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      _set(message: 'A subscription address must be an https address.');
      return null;
    }
    final row = await _repo.addSubscription(name.trim().isEmpty ? uri.host : name.trim());
    await ref.read(secretsProvider).saveSubscriptionUrl(row.id, url.trim());
    await _repo.updateSubscription(row.id, SubscriptionsCompanion(userAgent: Value(userAgent), maxServers: Value(max), includeFilter: Value(include), excludeFilter: Value(exclude), udpRelay: Value(udpRelay), allowInsecure: Value(allowInsecure), tcpFastOpen: Value(tcpFastOpen)));
    await updateSubscription(row.id);
    return Subscription(id: row.id, name: row.name);
  }

  Future<void> updateSubscription(String id) async {
    if (_updating.contains(id)) return;
    _set(updating: {..._updating, id});
    try {
      final url = ref.read(secretsProvider).subscriptionUrl(id);
      final sub = (await _repo.subscriptions()).firstWhere((s) => s.id == id);
      if (url == null) throw const StoreError('This subscription has no saved address.');
      final res = await ref.read(fetcherProvider).get(Uri.parse(url), userAgent: sub.userAgent.isEmpty ? null : sub.userAgent);
      if (res.status != 200) throw StoreError('${Uri.parse(url).host} answered HTTP ${res.status}.');
      final parsed = await ref.read(apiProvider).parseLinks(res.text);
      if (parsed.nodes.isEmpty) throw const StoreError('No servers in the answer.');
      // What the subscription forces on every server (UDP relay, insecure certificates, TCP Fast Open) is applied before the hash,
      // so an answer that did not change is no change.
      final nodes = pb.Nodes(skipped: parsed.skipped, nodes: [for (final n in parsed.nodes) _forced(sub, n)]);
      final all = await _repo.servers();
      final rules = await _repo.rules(ref.read(prefsProvider).get(D.profile));
      final p = ref.read(prefsProvider);
      final plan = planSubscriptionSync(
        stored: [for (final s in all) if (s.subscriptionId == id) s],
        nodes: nodes.nodes,
        include: sub.includeFilter,
        exclude: sub.excludeFilter,
        max: sub.maxServers,
        needed: {
          if (p.get(D.selectedServer).isNotEmpty) p.get(D.selectedServer),
          if (p.get(D.finalServer).isNotEmpty) p.get(D.finalServer),
          for (final r in rules) ?r.serverId,
          for (final s in all) ?s.via,
        },
      );
      for (final n in plan.add) {
        await _repo.addServer(name: n.name, protocol: n.protocol, options: utf8.decode(n.options), subscriptionId: id, sourceSha: hashOptions(utf8.decode(n.options)), warning: n.warning);
      }
      for (final e in plan.update.entries) {
        await _repo.updateServer(e.key, ServersCompanion(options: Value(utf8.decode(e.value.options)), sourceSha: Value(hashOptions(utf8.decode(e.value.options))), country: const Value(''), countryAt: const Value(null)));
      }
      for (final r in plan.remove) {
        await _repo.removeServer(r);
      }
      final u = parseUserinfo(res.headers['subscription-userinfo']);
      await _repo.updateSubscription(
        id,
        SubscriptionsCompanion(
          updatedAt: Value(DateTime.now()),
          lastError: Value(plan.note ?? ''),
          usedBytes: Value(u.used),
          totalBytes: Value(u.total),
          expiresAt: Value(u.expires),
        ),
      );
    } on FetchError catch (e) {
      await _repo.updateSubscription(id, SubscriptionsCompanion(lastError: Value(e.message)));
      _set(message: e.message);
    } on StoreError catch (e) {
      await _repo.updateSubscription(id, SubscriptionsCompanion(lastError: Value(e.message)));
      _set(message: e.message);
    } catch (e) {
      final why = e is GrpcError ? e.message ?? 'The service refused it.' : 'Could not update the subscription.';
      await _repo.updateSubscription(id, SubscriptionsCompanion(lastError: Value(why)));
      _set(message: why);
    } finally {
      _set(updating: {..._updating}..remove(id));
    }
  }

  pb.Node _forced(db.Subscription sub, pb.Node n) {
    if (sub.udpRelay.isEmpty && sub.allowInsecure.isEmpty && sub.tcpFastOpen.isEmpty) return n;
    try {
      final o = Map<String, dynamic>.from(jsonDecode(utf8.decode(n.options)) as Map);
      final f = form.applyForced(o, udpRelay: sub.udpRelay, allowInsecure: sub.allowInsecure, tcpFastOpen: sub.tcpFastOpen);
      return f.toString() == o.toString() ? n : (pb.Node.fromBuffer(n.writeToBuffer())..options = utf8.encode(jsonEncode(f)));
    } catch (_) {
      return n;
    }
  }

  Future<String?> removeSubscription(String id) async {
    try {
      await _repo.removeSubscription(id);
      await ref.read(secretsProvider).removeSubscription(id);
      return null;
    } on StoreError catch (e) {
      _set(message: e.message);
      return e.message;
    }
  }
}

final serversProvider = NotifierProvider<ServersNotifier, ServersState>(ServersNotifier.new);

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
    this.message,
  });

  final List<RoutingRule> rules;
  final List<RoutingProfile> profiles;
  final String profileId;
  final bool routingOn;
  final RuleAction defaultAction;

  /// The server of the default route when the action is `tunnel`; null is the active server.
  final String? defaultServerId;
  final String query;
  final String? message;
}

RuleAction _actionOf(String s) => switch (s) { 'direct' => RuleAction.direct, 'block' => RuleAction.block, 'none' => RuleAction.none, _ => RuleAction.tunnel };

RuleKind _kindOf(String source) => switch (source) {
      'release' => RuleKind.ready,
      'import' || 'ruleset' => RuleKind.url,
      'file' => RuleKind.file,
      _ => RuleKind.custom,
    };

class RulesNotifier extends Notifier<RulesState> {
  final _progress = <String, double>{};
  String? _message;
  String _query = '';

  @override
  RulesState build() {
    final rows = ref.watch(ruleRowsProvider).value ?? const <db.Rule>[];
    final profiles = ref.watch(profileRowsProvider).value ?? const <db.Profile>[];
    final p = ref.watch(prefsProvider);
    final finalServer = p.get(D.finalServer);
    return RulesState(
      rules: [
        for (final r in rows)
          RoutingRule(
            id: r.id,
            name: r.name,
            note: _note(r),
            action: _actionOf(r.action),
            serverId: r.serverId,
            kind: _kindOf(r.source),
            entries: r.entries,
            problem: r.lastError.isEmpty ? null : r.lastError,
            progress: _progress[r.id],
          ),
      ],
      profiles: [for (final x in profiles) RoutingProfile(x.id, x.name)],
      profileId: p.get(D.profile),
      routingOn: p.get(D.routingOn),
      defaultAction: _actionOf(p.get(D.finalAction)),
      defaultServerId: finalServer.isEmpty ? null : finalServer,
      query: _query,
      message: _message,
    );
  }

  // ignore: todo
  // TODO(l10n): these notes are English; they move to the ARB files with the rule dialogs' rework.
  String _note(db.Rule r) {
    if (r.description.isNotEmpty && r.lastError.isEmpty) return r.description;
    final kind = switch (r.source) { 'release' => 'Ready-made', 'custom' => 'Custom', 'file' => 'File', _ => 'URL' };
    if (r.lastError.isNotEmpty) return '$kind · download failed';
    final n = r.entries;
    final count = n == 0 ? '' : ' · ${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ')} entries';
    return '$kind$count';
  }

  Repository get _repo => ref.read(repoProvider);
  PrefsNotifier get _prefs => ref.read(prefsProvider.notifier);

  void setRouting(bool on) => _prefs.set(D.routingOn, on);
  void setQuery(String q) {
    _query = q;
    state = RulesState(
      rules: state.rules,
      profiles: state.profiles,
      profileId: state.profileId,
      routingOn: state.routingOn,
      defaultAction: state.defaultAction,
      defaultServerId: state.defaultServerId,
      query: q,
      message: _message,
    );
  }

  void setProfile(String id) => _prefs.set(D.profile, id);

  void setDefault(RuleAction a, {String? serverId}) {
    _prefs.set(D.finalAction, a.name);
    _prefs.set(D.finalServer, a == RuleAction.tunnel ? (serverId ?? '') : '');
  }

  Future<void> setAction(String ruleId, RuleAction a, {String? serverId}) =>
      _repo.updateRule(ruleId, RulesCompanion(action: Value(a.name), serverId: Value(a == RuleAction.tunnel ? serverId : null)));

  Future<void> remove(String id) async {
    await _repo.removeRule(id);
    await ref.read(listFilesProvider).remove(id);
  }

  /// Adds a ready-made list of the release and downloads it.
  Future<String?> addRelease(String name, {required RuleAction action, String? serverId}) async {
    try {
      final c = describeRelease(name);
      final r = await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: c.title,
        description: c.description,
        source: 'release',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        url: name, // the release file's name
      );
      unawaited(download(r.id));
      return null;
    } on StoreError catch (e) {
      return e.message;
    }
  }

  /// Adds a list kept at an https address and downloads it.
  Future<String?> addUrl(String name, String url, {required RuleAction action, String? serverId, String description = ''}) async {
    try {
      final r = await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: name,
        description: description,
        source: 'import',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        url: url.trim(),
      );
      unawaited(download(r.id));
      return null;
    } on StoreError catch (e) {
      return e.message;
    }
  }

  /// Adds a rule built from fields, after the service has checked every value.
  Future<String?> addCustom(String name, Map<String, dynamic> spec, {required RuleAction action, String? serverId, String description = ''}) async {
    try {
      await ref.read(apiProvider).checkRules(ruleSpecFromJson(spec));
      await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: name,
        description: description,
        source: 'custom',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        builder: jsonEncode(spec),
        entries: spec.values.whereType<List>().fold(0, (n, l) => n + l.length),
      );
      return null;
    } on StoreError catch (e) {
      return e.message;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the rule.';
    }
  }

  /// Changes a custom rule: its name, description and fields, after the service has checked every value.
  Future<String?> editCustom(String id, String name, Map<String, dynamic> spec, {String description = ''}) async {
    try {
      await ref.read(apiProvider).checkRules(ruleSpecFromJson(spec));
      final clash = (await _repo.rules(ref.read(prefsProvider).get(D.profile))).where((r) => r.id != id && r.name.toLowerCase() == name.trim().toLowerCase());
      if (clash.isNotEmpty) return 'Another rule already has this name.';
      await _repo.updateRule(id, RulesCompanion(name: Value(capName(name.trim())), description: Value(description), builder: Value(jsonEncode(spec)), entries: Value(spec.values.whereType<List>().fold(0, (n, l) => n + l.length))));
      return null;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the rule.';
    }
  }

  /// Renames a rule or changes its description (every kind).
  Future<String?> rename(String id, String name, String description) async {
    final clash = (await _repo.rules(ref.read(prefsProvider).get(D.profile))).where((r) => r.id != id && r.name.toLowerCase() == name.trim().toLowerCase());
    if (clash.isNotEmpty) return 'Another rule already has this name.';
    await _repo.updateRule(id, RulesCompanion(name: Value(capName(name.trim())), description: Value(description)));
    return null;
  }

  /// A custom rule's fields as they were saved, for the editor.
  Future<Map<String, dynamic>?> builderOf(String id) async {
    final r = (await _repo.rules(ref.read(prefsProvider).get(D.profile))).where((x) => x.id == id).firstOrNull;
    return r?.builder == null ? null : jsonDecode(r!.builder!) as Map<String, dynamic>;
  }

  /// Adds a rule-set (a sing-box .srs or its JSON source) the person picked, kept exactly as the service read it.
  Future<String?> addRuleSet(String name, List<int> bytes, {required RuleAction action, String? serverId, String description = ''}) async {
    try {
      final info = await ref.read(apiProvider).checkRuleSet(bytes);
      final r = await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: name,
        description: description,
        source: 'ruleset',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        entries: info.rules,
      );
      await ref.read(listFilesProvider).writeData(r.id, info.data);
      ref.read(syncProvider.notifier).sync.markDirty();
      return null;
    } on StoreError catch (e) {
      return e.message;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the rule-set.';
    }
  }

  /// Adds the text of a file the person picked (a plain list, a hosts file, a domain list) as a list.
  Future<String?> addText(String name, String text, {required RuleAction action, String? serverId, String description = ''}) async {
    try {
      final info = await ref.read(apiProvider).parseEntries(text);
      if (info.count == 0) return 'No entries found in the file.';
      final r = await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: name,
        description: description,
        source: 'file',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        entries: info.count,
      );
      await ref.read(listFilesProvider).writeText(r.id, text);
      ref.read(syncProvider.notifier).sync.markDirty();
      return null;
    } on StoreError catch (e) {
      return e.message;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the file.';
    }
  }

  /// Downloads a list and, when it verifies and parses, replaces the saved copy. A failure keeps the last good copy.
  Future<void> download(String id) async {
    final rule = (await _repo.rules(ref.read(prefsProvider).get(D.profile))).where((r) => r.id == id).firstOrNull;
    if (rule == null || rule.url == null) return;
    _progress[id] = 0;
    ref.invalidateSelf();
    try {
      final fetcher = ref.read(fetcherProvider);
      void report(double? f) {
        _progress[id] = f ?? 0;
        state = RulesState(
          rules: [for (final r in state.rules) r.id == id ? r.withProgress(f ?? 0) : r],
          profiles: state.profiles,
          profileId: state.profileId,
          routingOn: state.routingOn,
          defaultAction: state.defaultAction,
          defaultServerId: state.defaultServerId,
          query: state.query,
          message: state.message,
        );
      }

      String text;
      if (rule.source == 'release') {
        final r = await downloadRelease(fetcher, rule.url!, progress: report);
        if (r.text == null) throw FetchError(r.error!);
        text = r.text!;
      } else {
        final r = await fetcher.get(Uri.parse(rule.url!), limit: maxListBytes, progress: report);
        if (r.status != 200) throw FetchError('${Uri.parse(rule.url!).host} answered HTTP ${r.status}.');
        text = r.text;
      }
      final info = await ref.read(apiProvider).parseEntries(text);
      if (info.count == 0) throw const FetchError('No entries found in what was downloaded.');
      await ref.read(listFilesProvider).writeText(id, text);
      await _repo.updateRule(id, RulesCompanion(entries: Value(info.count), lastError: const Value(''), fetchedAt: Value(DateTime.now()), checkedAt: Value(DateTime.now()), sha256: Value(sha256Hex(utf8.encode(text)))));
      ref.read(syncProvider.notifier).sync.markDirty();
    } on FetchError catch (e) {
      await _repo.updateRule(id, RulesCompanion(lastError: Value(e.message), checkedAt: Value(DateTime.now())));
    } on GrpcError catch (e) {
      await _repo.updateRule(id, RulesCompanion(lastError: Value(e.message ?? 'The service refused the list.'), checkedAt: Value(DateTime.now())));
    } finally {
      _progress.remove(id);
      ref.invalidateSelf();
    }
  }

  Future<void> retryDownload(String id) => download(id);

  void _fail(String message) {
    _message = message;
    ref.invalidateSelf();
  }

  // ───── profiles

  Future<void> addProfile(String name) async {
    final p = await _repo.addProfile(name);
    _prefs.set(D.profile, p.id);
  }

  Future<void> renameProfile(String id, String name) => _repo.renameProfile(id, name);

  Future<void> removeProfile(String id) async {
    try {
      final rest = (await _repo.profiles()).where((p) => p.id != id).toList();
      await _repo.removeProfile(id);
      if (ref.read(prefsProvider).get(D.profile) == id) _prefs.set(D.profile, rest.first.id);
    } on StoreError catch (e) {
      _fail(e.message);
    }
  }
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

/// The engine's own per-second rates, asked of the service once a second while connected and Home is on screen: the tun's byte
/// counters count a proxied byte twice, so they read about double.
class TrafficNotifier extends Notifier<TrafficState> {
  Timer? _timer;
  int _since = 0;
  var _last = const TrafficState();

  @override
  TrafficState build() {
    ref.onDispose(() => _timer?.cancel());
    final on = ref.watch(connectionProvider.select((c) => c.phase == Phase.on));
    final home = ref.watch(navProvider.select((n) => n.page == Destination.home));
    _timer?.cancel();
    _timer = null;
    if (on && home) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => unawaited(_poll()));
      unawaited(_poll());
    } else if (!on) {
      _since = 0;
      return _last = const TrafficState();
    }
    return _last;
  }

  Future<void> _poll() async {
    try {
      final r = await ref.read(apiProvider).traffic(sinceSpeedMs: _since == 0 ? DateTime.now().millisecondsSinceEpoch - 60000 : _since);
      if (!r.recording) debugPrint('traffic: the service is not recording (stats off)');
      if (!r.recording || r.speeds.isEmpty) return;
      _since = r.speeds.last.tMs.toInt() + 1;
      List<double> push(List<double> h, Iterable<double> v) => [...h, ...v].takeLast(28);
      final downs = [for (final s in r.speeds) s.down.toDouble()];
      final ups = [for (final s in r.speeds) s.up.toDouble()];
      final session = r.hasSession() ? r.session : null;
      state = _last = TrafficState(
        down: downs.last,
        up: ups.last,
        downHistory: push(state.downHistory, downs),
        upHistory: push(state.upHistory, ups),
        sessionDown: session?.down.toInt() ?? state.sessionDown,
        sessionUp: session?.up.toInt() ?? state.sessionUp,
        peakDown: session?.peakDown.toDouble() ?? state.peakDown,
        peakUp: session?.peakUp.toDouble() ?? state.peakUp,
      );
    } catch (e) {
      // A missed second is a gap in the meter, not an error; it is logged for a developer.
      debugPrint('traffic: $e');
    }
  }
}

extension on List<double> {
  List<double> takeLast(int n) => length <= n ? this : sublist(length - n);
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

/// Ten requests through the active server, 100 ms apart, the way Settings says to test (method, address, timeout). Ping is the
/// median, jitter the mean difference between consecutive answers, loss the share without an answer. The first three all failing
/// stops it.
class LatencyNotifier extends Notifier<LatencyState> {
  int _run = 0;

  @override
  LatencyState build() {
    ref.listen(connectionProvider.select((c) => c.phase), (prev, p) {
      _run++; // whatever was running measured another connection
      if (p == Phase.on) {
        unawaited(run());
      } else {
        state = const LatencyState();
      }
    });
    ref.listen(prefsProvider.select((p) => p.get(D.selectedServer)), (_, _) {
      if (ref.read(connectionProvider).phase == Phase.on) {
        _run++;
        unawaited(run());
      }
    });
    return const LatencyState();
  }

  Future<void> run() async {
    final id = ref.read(prefsProvider).get(D.selectedServer);
    if (state.running || id.isEmpty || ref.read(connectionProvider).phase != Phase.on) return;
    final mine = ++_run;
    final p = ref.read(prefsProvider);
    final method = p.get(K.testMethod);
    final api = ref.read(apiProvider);
    state = LatencyState(running: true, result: state.result);
    final times = <int?>[];
    for (var i = 1; i <= 10; i++) {
      if (mine != _run || ref.read(connectionProvider).phase != Phase.on) return;
      int? ms;
      try {
        final r = await api.test([id], method: method == 'connect' ? '' : method, url: p.get(K.testUrl), timeoutMs: p.get(K.testTimeout) * 1000);
        final t = r.results[id];
        ms = t != null && t.error.isEmpty && t.ms > 0 ? t.ms : null;
      } catch (_) {}
      times.add(ms);
      if (mine != _run) return;
      state = LatencyState(running: true, progress: i, result: state.result);
      if (times.length == 3 && times.every((t) => t == null)) {
        state = LatencyState(result: state.result);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final ok = [for (final t in times) ?t]..sort();
    if (mine != _run) return;
    if (ok.isEmpty) {
      state = LatencyState(result: state.result);
      return;
    }
    final seq = [for (final t in times) ?t];
    var jitter = 0.0;
    for (var i = 1; i < seq.length; i++) {
      jitter += (seq[i] - seq[i - 1]).abs();
    }
    jitter = seq.length > 1 ? jitter / (seq.length - 1) : 0;
    final median = ok.length.isOdd ? ok[ok.length ~/ 2] : ((ok[ok.length ~/ 2 - 1] + ok[ok.length ~/ 2]) / 2).round();
    state = LatencyState(result: LatencyResult(pingMs: median, jitterMs: jitter.round(), loss: 1 - ok.length / times.length, serverId: id));
  }
}

final latencyProvider = NotifierProvider<LatencyNotifier, LatencyState>(LatencyNotifier.new);

// ───────────────────────── Statistics

/// Keeps the traffic table up to date: asks the service for the 5-minute buckets after its newest one every 30 s while the
/// service is reachable, and merges them (each field takes the larger value). Recording is always on; nothing about where the
/// traffic went is kept.
class TrafficLogNotifier extends Notifier<int> {
  Timer? _timer;

  @override
  int build() {
    ref.onDispose(() => _timer?.cancel());
    final up = ref.watch(syncProvider.select((s) => s.link == LinkState.up));
    _timer?.cancel();
    if (up) {
      _timer = Timer.periodic(const Duration(seconds: 30), (_) => unawaited(pull()));
      unawaited(pull());
    }
    return 0;
  }

  Future<void> pull() async {
    try {
      final repo = ref.read(repoProvider);
      final newest = math.max(await repo.newestBucket() ?? 0, ref.read(prefsProvider).get(D.statsFrom));
      final r = await ref.read(apiProvider).traffic(sinceBucket: newest);
      if (!r.recording || r.buckets.isEmpty) return;
      await repo.mergeTraffic([
        for (final b in r.buckets)
          TrafficBucketsCompanion(
            bucket: Value(b.bucket.toInt()),
            directDown: Value(b.directDown.toInt()),
            directUp: Value(b.directUp.toInt()),
            proxyDown: Value(b.proxyDown.toInt()),
            proxyUp: Value(b.proxyUp.toInt()),
            peakDown: Value(b.peakDown.toInt()),
            peakUp: Value(b.peakUp.toInt()),
          )
      ]);
      await repo.pruneTraffic(DateTime.now().subtract(const Duration(days: 92)).millisecondsSinceEpoch ~/ 300000);
      state++;
    } catch (_) {
      // The next pull asks again from the newest bucket.
    }
  }

  Future<void> reset() async {
    await ref.read(repoProvider).resetTraffic();
    await ref.read(prefsProvider.notifier).set(D.statsFrom, DateTime.now().millisecondsSinceEpoch ~/ 300000 + 1);
    state++;
  }
}

final trafficLogProvider = NotifierProvider<TrafficLogNotifier, int>(TrafficLogNotifier.new);

/// The columns of a range: hours for today, days for a week and a month, weeks for three months.
final statsProvider = Provider.family<List<StatBucket>, StatsRange>((ref, range) {
  ref.watch(trafficLogProvider);
  final rows = ref.watch(statsRowsProvider(range)).value ?? const <db.TrafficBucket>[];
  return aggregateStats(rows, range, DateTime.now());
});

final statsRowsProvider = FutureProvider.family<List<db.TrafficBucket>, StatsRange>((ref, range) {
  ref.watch(trafficLogProvider);
  final (count, step) = rangeShape(range);
  final first = rangeStart(range, DateTime.now(), count, step);
  return ref.watch(repoProvider).trafficSince(first.millisecondsSinceEpoch ~/ 300000);
});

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

