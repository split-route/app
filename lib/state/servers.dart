import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;

import '../domain/describe.dart';
import '../domain/smart_lists.dart';
import '../domain/server_form.dart' as form;
import '../domain/subscription_sync.dart';
import '../models/models.dart';
import '../net/http.dart';
import '../store/database.dart' as db;
import '../store/database.dart' show ServersCompanion, SubscriptionsCompanion;
import '../store/repository.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'prefs.dart';
import 'services.dart';
import 'smart_select.dart';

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

