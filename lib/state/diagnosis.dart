import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:io' show Platform;
import 'dart:math' show max;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError, StatusCode;
import 'package:url_launcher/url_launcher.dart';

import '../core/app_log.dart';
import '../core/app_version.dart';
import '../core/platform.dart' show isAndroid;
import '../domain/describe.dart' show sessionProtocols;
import '../domain/log_line.dart';
import '../domain/scrub.dart';
import '../domain/snapshot_builder.dart' show autoMembers, autoMinServers;
import '../domain/warp.dart' show warpServer;
import '../domain/workarounds.dart';
import '../link/daemon_link.dart' show LinkState, tryServersApiRev;
import '../models/models.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'connection.dart';
import 'latency.dart';
import 'logs.dart';
import 'prefs.dart';
import 'rules.dart';
import 'servers.dart';
import 'services.dart';

/// What is checked, in the order the traffic meets it: a step that fails explains the ones after it.
enum CheckStep { service, internet, server, signIn, connection, warp, websites, rules }

enum CheckMark { waiting, running, ok, warn, fail, skipped }

class Check {
  const Check(this.step, this.mark, [this.why = '']);
  final CheckStep step;
  final CheckMark mark;

  /// What was found, for the page to put in words; '' says nothing more than [mark]. A server's time reads `ms:123`.
  final String why;
}

enum FixKind { reconnect, fragment, record, whole, chrome, server, auto, provider, updateSubscription, defaultDns, portal }

/// Something that gets around a problem. All but [FixKind.provider], [FixKind.updateSubscription], [FixKind.defaultDns] and [FixKind.portal]
/// were tried and work.
class Fix {
  const Fix(this.kind, {this.id = '', this.name = '', this.ms = 0});
  final FixKind kind;

  /// The server, or the subscription.
  final String id, name;
  final int ms;
}

class Diagnosis {
  const Diagnosis({this.checks = const [], this.running = false, this.error = '', this.fixes = const [], this.searching = false, this.tried = 0, this.total = 0, this.applying, this.fixed = false});
  final List<Check> checks;
  final bool running;

  /// The service's own words for what failed, scrubbed. For the report.
  final String error;

  /// What gets around the finding, the best first.
  final List<Fix> fixes;

  /// Other ways to connect are being tried: how many answered or gave up, of how many. [total] stays when it is over; 0 when none was tried.
  final bool searching;
  final int tried, total;

  /// The fix being put in place, and whether the last one worked.
  final Fix? applying;
  final bool fixed;

  Diagnosis copyWith({List<Check>? checks, bool? running, List<Fix>? fixes, bool? searching, int? tried, int? total, Fix? applying, bool? fixed}) => Diagnosis(
    checks: checks ?? this.checks,
    running: running ?? this.running,
    error: error,
    fixes: fixes ?? this.fixes,
    searching: searching ?? this.searching,
    tried: tried ?? this.tried,
    total: total ?? this.total,
    applying: applying ?? this.applying,
    fixed: fixed ?? this.fixed,
  );

  bool get done => !running && checks.isNotEmpty;

  /// What to tell first: the first step that failed, else the first with a warning; null when nothing is wrong.
  Check? get finding => checks.where((c) => c.mark == CheckMark.fail).firstOrNull ?? checks.where((c) => c.mark == CheckMark.warn).firstOrNull;
}

const _probe = 'https://www.gstatic.com/generate_204';

/// Past this a server that checks the time (VMess, Shadowsocks 2022, Reality) may refuse the connection.
const _clockLimitSec = 60;

/// What is found of a server that doesn't work.
const _serverTrouble = {'unreachable', 'handshake', 'no_answer', 'failed'};

/// A TLS way's id among the servers that are tried. No server has one like it.
String _wayId(TlsWay w) => 'try-${w.name}';

class DiagnosisNotifier extends Notifier<Diagnosis> {
  @override
  Diagnosis build() {
    ref.onDispose(() => unawaited(_trying?.cancel()));
    return const Diagnosis();
  }

  Future<void>? _run;

  StreamSubscription<pb.TestEvent>? _trying;

  /// One at a time: asked again meanwhile, it is the same run.
  Future<void> run() => _run ??= _runAll().whenComplete(() => _run = null);

  Future<void> _runAll() async {
    final found = <CheckStep, Check>{};
    var error = '';
    final applying = state.applying;
    void show({CheckStep? now, bool running = true}) => state = Diagnosis(
      running: running,
      error: error,
      applying: applying,
      checks: [for (final s in CheckStep.values) found[s] ?? Check(s, !running ? CheckMark.skipped : (s == now ? CheckMark.running : CheckMark.waiting))],
    );
    try {
      for (final s in CheckStep.values) {
        show(now: s);
        (CheckMark, String, String?) r;
        try {
          r = await _check(s, found).timeout(const Duration(seconds: 40));
        } catch (e) {
          r = (CheckMark.fail, 'service_error', e is GrpcError ? e.message : '${e.runtimeType}');
        }
        final (mark, why, detail) = r;
        if (!ref.mounted) return;
        found[s] = Check(s, mark, why);
        if (detail != null && error.isEmpty) error = scrub(detail, known: ref.read(ownNamesProvider));
        if (s == CheckStep.connection) {
          final net = found[CheckStep.internet];
          if (mark == CheckMark.fail) {
            // What was only worth a look is what keeps the server from working.
            for (final c in [net, found[CheckStep.server]]) {
              if (c != null && const {'clock', 'portal', 'sub_expired', 'sub_data'}.contains(c.why)) found[c.step] = Check(c.step, CheckMark.fail, c.why);
            }
          } else if (mark == CheckMark.ok && (net?.why == 'offline' || net?.why == 'portal')) {
            // An internet that answers nothing but the VPN's server is a filtered one, not a broken one.
            found[CheckStep.internet] = const Check(CheckStep.internet, CheckMark.warn, 'filtered');
          }
        }
        // Nothing after these can work.
        if (mark == CheckMark.fail && (s == CheckStep.service || s == CheckStep.server || s == CheckStep.signIn || why == 'no_network' || why == 'blocked')) break;
      }
      show();
      await _findFixes(found, show);
    } finally {
      if (ref.mounted) {
        final s = state;
        show(running: false);
        state = state.copyWith(fixes: s.fixes, tried: s.tried, total: s.total);
      }
    }
  }

  /// What gets around what was found: other ways to the same server and the other servers, each tried first.
  Future<void> _findFixes(Map<CheckStep, Check> found, void Function() show) async {
    final p = ref.read(prefsProvider), all = ref.read(serversProvider), id = ref.read(effectiveServerIdProvider);
    final sub = all.subscriptions.where((s) => s.id == all.servers.where((x) => x.id == id).firstOrNull?.groupId).firstOrNull;
    final net = found[CheckStep.internet]?.why, conn = found[CheckStep.connection], web = found[CheckStep.websites];
    if (net == 'portal') {
      state = state.copyWith(fixes: const [Fix(FixKind.portal)]);
      return;
    }
    final fixes = <Fix>[
      if (web?.why == 'websites_dns' && [K.dnsList, K.dnsType, K.dnsServer].any((k) => p.get(k) != k.def)) const Fix(FixKind.defaultDns),
    ];
    if (fixes.isNotEmpty) state = state.copyWith(fixes: fixes);
    final silent = _serverTrouble.contains(conn?.why);
    if (!silent && web?.mark != CheckMark.fail) return;
    final ended = const {'sub_expired', 'sub_data'}.contains(found[CheckStep.server]?.why);
    final last = [
      if (ended && sub!.webPageUrl.isNotEmpty) Fix(FixKind.provider, id: sub.webPageUrl, name: sub.name),
      if (sub != null) Fix(FixKind.updateSubscription, id: sub.id, name: sub.name),
    ];
    final ms = await _try(id, few: net == 'offline', other: silent);
    if (!ref.mounted) return;
    if (ms.isNotEmpty && net == 'offline') {
      found[CheckStep.internet] = const Check(CheckStep.internet, CheckMark.warn, 'filtered');
      final s = state;
      show();
      state = state.copyWith(tried: s.tried, total: s.total);
    }
    final others = [for (final s in all.servers) if (s.id != id && ms[s.id] != null) s]..sort((a, b) => ms[a.id]!.compareTo(ms[b.id]!));
    final group = all.servers.where((s) => s.id == id).firstOrNull?.groupId;
    final auto = p.get(D.autoGroup).isEmpty && others.where((s) => s.groupId == group).length >= 2 && autoMembers(ref.read(serverRowsProvider).value ?? const [], group).length >= autoMinServers;
    state = state.copyWith(searching: false, fixes: [
      ...fixes,
      if (ms[id] case final t?) Fix(FixKind.reconnect, id: id, ms: t),
      for (final w in TlsWay.values)
        if (ms[_wayId(w)] case final t?) Fix(FixKind.values.byName(w.name), id: id, ms: t),
      if (auto) Fix(FixKind.auto, id: group ?? ''),
      for (final s in others.take(3)) Fix(FixKind.server, id: s.id, name: s.name, ms: ms[s.id]!),
      ...last,
    ]);
  }

  /// The time of what answers: the server [id] as it is (a new connection may be all it takes), its [TlsWay]s with [other], and other
  /// servers, only a [few] of them where nothing is likely to answer. It ends early once there is enough to choose from.
  Future<Map<String, int>> _try(String id, {required bool few, required bool other}) async {
    final p = ref.read(prefsProvider), rev = ref.read(syncProvider).status?.apiRev ?? 0, pings = ref.read(serversProvider).pings;
    if (p.get(K.warp) == 'before') return const {}; // it would show the servers the address WARP hides
    final on = p.get(D.vpnOn);
    final beside = rev >= tryServersApiRev && !(isAndroid && on);
    if (!beside && !on) return const {};
    final pb.Snapshot snap;
    try {
      snap = await ref.read(syncProvider.notifier).snapshot();
    } catch (_) {
      return const {};
    }
    if (!ref.mounted) return const {};
    final byId = {for (final t in snap.tunnels) t.id: t}, own = byId[id];
    bool tryable(pb.TunnelSpec? t) {
      for (var hops = 0; t != null && hops < 8; hops++) {
        if (sessionProtocols.contains(t.protocol) || t.protocol == warpServer) return false;
        if (t.via.isEmpty) return true;
        t = byId[t.via];
      }
      return false;
    }

    final ways = beside && other && own != null && tryable(own)
        ? tlsWays(own.protocol, utf8.decode(own.options), fragment: snap.tlsFragment, record: snap.tlsRecordFragment, fingerprint: snap.tlsFingerprint)
        : const <TlsWay, String>{};
    // The ones that answered lately first, the fastest before the others.
    final others = [for (final t in snap.tunnels) if (t.id != id && tryable(t)) t.id];
    final place = {for (final (i, x) in others.indexed) x: i};
    int rank(String x) => pings[x] ?? (pings.containsKey(x) ? 1 << 21 : 1 << 20);
    others.sort((a, b) => rank(a) != rank(b) ? rank(a) - rank(b) : place[a]! - place[b]!);
    final ids = [if (beside && on && tryable(own)) id, for (final w in ways.keys) _wayId(w), ...others.take(few ? 5 : 15)];
    if (ids.isEmpty) return const {};
    state = state.copyWith(searching: true, tried: 0, total: ids.length);
    final ms = <String, int>{}, left = {...ids};
    final api = ref.read(apiProvider), done = Completer<void>();
    void end() => done.isCompleted ? null : done.complete();
    final stream = beside
        ? api.tryServers(pb.TryServersRequest(
            tunnels: [
              ...snap.tunnels.where(tryable),
              for (final e in ways.entries) own!.deepCopy()..id = _wayId(e.key)..name = _wayId(e.key)..options = utf8.encode(e.value),
            ],
            ids: ids,
            tlsFingerprint: snap.tlsFingerprint,
            tlsFragment: snap.tlsFragment,
            tlsRecordFragment: snap.tlsRecordFragment,
          ))
        : api.testStream(ids, url: p.get(K.testUrl), timeoutMs: testTimeoutSec * 1000);
    _trying = stream.listen(
      (e) {
        left.remove(e.id);
        if (e.result.error.isEmpty && e.result.ms > 0) ms[e.id] = e.result.ms;
        state = state.copyWith(tried: ids.length - left.length);
        if (ms.keys.where(place.containsKey).length >= 3 && !left.any((x) => !place.containsKey(x))) end();
      },
      onError: (Object e) {
        debugPrint('trying other ways: ${e is GrpcError ? e.message : e.runtimeType}');
        end();
      },
      onDone: end,
      cancelOnError: true,
    );
    await done.future.timeout(const Duration(seconds: 45), onTimeout: () {});
    unawaited(_trying?.cancel());
    _trying = null;
    return ms;
  }

  /// Puts [f] in place, connects, and checks again. Null, or why it could not be put in place.
  Future<String?> apply(Fix f) async {
    if (state.applying != null || state.running) return null;
    state = state.copyWith(applying: f);
    final prefs = ref.read(prefsProvider.notifier), servers = ref.read(serversProvider.notifier), conn = ref.read(connectionProvider.notifier);
    var worked = false;
    try {
      switch (f.kind) {
        case FixKind.portal:
          if (ref.read(prefsProvider).get(D.vpnOn)) await conn.off(); // the page is the network's own: it isn't reached through the VPN
          await launchUrl(Uri.parse('http://captive.apple.com/hotspot-detect.html'), mode: LaunchMode.externalApplication);
          return null;
        case FixKind.provider:
          await launchUrl(Uri.parse(f.id), mode: LaunchMode.externalApplication);
          return null;
        case FixKind.fragment || FixKind.record || FixKind.whole: // the two are one choice in the engine
          await prefs.set(K.tlsFragment, f.kind == FixKind.fragment);
          await prefs.set(K.tlsRecordFragment, f.kind == FixKind.record);
        case FixKind.chrome:
          await prefs.set(K.tlsFingerprint, 'chrome');
        case FixKind.server:
          await servers.select(f.id);
        case FixKind.auto:
          await servers.selectAuto(f.id.isEmpty ? null : f.id);
        case FixKind.updateSubscription:
          if (await servers.updateSubscription(f.id) case final why?) return why;
        case FixKind.defaultDns:
          for (final k in [K.dnsList, K.dnsType, K.dnsServer]) {
            await prefs.set(k, k.def);
          }
        case FixKind.reconnect:
          if (ref.read(prefsProvider).get(D.vpnOn)) await conn.off();
      }
      final phase = ref.read(connectionProvider).phase;
      if (!ref.read(prefsProvider).get(D.vpnOn) || phase == Phase.failed) conn.toggle();
      await Future<void>.delayed(const Duration(milliseconds: 800)); // the service hears of it
      for (var i = 0; i < 100 && ref.mounted && ref.read(connectionProvider).phase == Phase.connecting; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      if (!ref.mounted) return null;
      await run();
      worked = ref.mounted && state.finding?.mark != CheckMark.fail && ref.read(connectionProvider).phase == Phase.on;
      return null;
    } finally {
      if (ref.mounted) {
        final s = state;
        state = Diagnosis(checks: s.checks, running: s.running, error: s.error, fixes: s.fixes, tried: s.tried, total: s.total, fixed: worked);
      }
    }
  }

  Future<(CheckMark, String, String?)> _check(CheckStep step, Map<CheckStep, Check> found) async {
    const ok = (CheckMark.ok, '', null), skipped = (CheckMark.skipped, '', null);
    final api = ref.read(apiProvider), prefs = ref.read(prefsProvider), sync = ref.read(syncProvider), conn = ref.read(connectionProvider);
    final on = prefs.get(D.vpnOn);
    final server = ref.read(effectiveServerIdProvider), pooled = ref.read(autoPooledProvider);
    switch (step) {
      case CheckStep.service:
        return switch (sync.link) {
          LinkState.up => ok,
          LinkState.tooOld => (CheckMark.fail, 'service_old', null),
          _ => (CheckMark.fail, 'service_down', null),
        };
      case CheckStep.internet:
        if (ref.read(internetBlockedProvider)) return (CheckMark.fail, 'blocked', null);
        try {
          final n = await api.checkNetwork();
          if (!n.network) return (CheckMark.fail, 'no_network', null);
          if (n.portal) return (CheckMark.warn, 'portal', null);
          if (!n.internet) return (CheckMark.fail, 'offline', null);
          if (n.clockOffSec.toInt().abs() > _clockLimitSec) return (CheckMark.warn, 'clock', null);
          return n.dns ? ok : (CheckMark.warn, 'dns', null);
        } on GrpcError catch (e) {
          if (e.code == StatusCode.unimplemented) return skipped;
          return (CheckMark.warn, 'unknown', e.message);
        }
      case CheckStep.server:
        if (server.isEmpty) return (CheckMark.fail, 'no_server', null);
        if (ref.read(warpSetupProvider.notifier).neededToConnect(server)) return (CheckMark.fail, 'warp_setup', null);
        final problem = sync.problems[server];
        if (problem != null) return (CheckMark.fail, 'server_settings', problem);
        final all = ref.read(serversProvider), group = all.servers.where((s) => s.id == server).firstOrNull?.groupId;
        final sub = all.subscriptions.where((s) => s.id == group).firstOrNull;
        if (sub?.expiresAt?.isBefore(DateTime.now()) ?? false) return (CheckMark.warn, 'sub_expired', null);
        if (sub != null && (sub.totalGb ?? 0) > 0 && (sub.usedGb ?? 0) >= sub.totalGb!) return (CheckMark.warn, 'sub_data', null);
        return ok;
      case CheckStep.signIn:
        if (conn.error == 'needs_auth' || conn.error == 'auth_refused') return (CheckMark.fail, conn.error!, null);
        return on ? ok : skipped;
      case CheckStep.connection:
        // A pool has no one server to ask, and what the service refuses is said by the connection.
        final failed = on && conn.phase == Phase.failed;
        if (!on) {
          // The service tests what it has loaded, which is nothing now: the server is tried on its own, where it can be.
          final r = await _alone(server);
          if (r != null && r.error.isNotEmpty) return (CheckMark.fail, await _silent(server), r.error);
          // The server answers where nothing else does: that is a filter, not a fault.
          if (r != null && found[CheckStep.internet]?.why == 'offline') found[CheckStep.internet] = const Check(CheckStep.internet, CheckMark.warn, 'filtered');
          return (CheckMark.warn, 'off', null);
        }
        if (!pooled) {
          final r = (await api.test([server])).results[server];
          if (r == null || r.error.isNotEmpty) {
            // Behind a WARP that is down no server answers.
            final warp = sync.status?.warp;
            if (prefs.get(K.warp) == 'before' && server != warpServer && warp?.state == 'down') return (CheckMark.fail, 'warp_down', warp!.error);
            return (CheckMark.fail, await _silent(server), failed ? conn.error : r?.error);
          }
          if (!failed) return (CheckMark.ok, 'ms:${r.ms}', null);
        }
        if (failed) return (CheckMark.fail, 'failed', conn.error);
        return ok;
      case CheckStep.warp:
        final s = sync.status;
        if (!on || s == null || !s.hasWarp() || server == warpServer) return skipped;
        return switch (s.warp.state) { 'down' => (CheckMark.fail, 'warp_down', s.warp.error), 'connecting' || 'unknown' => (CheckMark.warn, 'warp_waiting', null), _ => ok };
      case CheckStep.websites:
        if (!on || conn.phase != Phase.on || found[CheckStep.connection]?.mark == CheckMark.fail) return skipped;
        // The app's own request goes the way a browser's does; in proxy mode it goes past the VPN, so the service asks alone.
        if (!prefs.get(D.proxyMode)) {
          try {
            await ref.read(fetcherProvider).get(Uri.parse(_probe), limit: 1024).timeout(const Duration(seconds: 10));
            return ok;
          } catch (_) {}
        }
        try {
          await api.exitIp();
          return prefs.get(D.proxyMode) ? (CheckMark.warn, 'proxy', null) : (CheckMark.fail, 'websites_dns', null);
        } on GrpcError catch (e) {
          return (CheckMark.fail, 'websites', e.message);
        }
      case CheckStep.rules:
        return switch (ref.read(rulesProvider).finalAction) {
          RuleAction.block => (CheckMark.warn, 'rules_block', null),
          RuleAction.direct => (CheckMark.warn, 'rules_direct', null),
          _ => ok,
        };
    }
  }

  /// A test of [server] with the VPN off; null when it can't be tested so.
  Future<pb.TestResult?> _alone(String server) async {
    if ((ref.read(syncProvider).status?.apiRev ?? 0) < tryServersApiRev || server == warpServer || ref.read(prefsProvider).get(K.warp) == 'before') return null;
    try {
      final snap = await ref.read(syncProvider.notifier).snapshot();
      final e = await ref.read(apiProvider).tryServers(pb.TryServersRequest(
        tunnels: snap.tunnels, ids: [server], tlsFingerprint: snap.tlsFingerprint, tlsFragment: snap.tlsFragment, tlsRecordFragment: snap.tlsRecordFragment,
      )).first;
      return e.result.error == 'Not loaded' ? null : e.result; // it signs in
    } catch (e) {
      debugPrint('trying the server: ${e is GrpcError ? e.message : e.runtimeType}');
      return null;
    }
  }

  /// Why a server gives no answer: nothing is reached at its address, or something is and the connection still fails. A server over UDP
  /// doesn't tell.
  Future<String> _silent(String server) async {
    try {
      final r = (await ref.read(apiProvider).test([server], method: 'tcp', timeoutMs: testTimeoutSec * 1000)).results[server];
      if (r != null && r.error.isEmpty && r.ms > 0) return 'handshake';
      if (r?.error == 'Timeout' || r?.error == 'Failed') return 'unreachable';
    } catch (_) {}
    return 'no_answer';
  }

  /// What a person can send to whoever helps them. No address, name, server or key: only what was found, which settings are on, and the
  /// last lines of the logs, scrubbed. The checks run first when they have not.
  Future<String> report() async {
    if (!state.done) await run();
    List<LogLine> log = const [];
    var logs = true;
    try {
      final r = await ref.read(apiProvider).logs().timeout(const Duration(seconds: 5));
      log = LogLine.parseAll(r.lines, [for (final t in r.atMs) t.toInt()]);
    } catch (_) {
      logs = false;
    }
    var network = '';
    try {
      network = (await ref.read(nativeProvider).networkNow().timeout(const Duration(seconds: 5))).kind; // the kind only: Wi-Fi, never which
    } catch (_) {}
    final p = ref.read(prefsProvider), status = ref.read(syncProvider).status, servers = ref.read(serversProvider), rules = ref.read(rulesProvider);
    final server = servers.servers.where((s) => s.id == ref.read(effectiveServerIdProvider)).firstOrNull;
    final names = ref.read(ownNamesProvider), app = AppLog.instance.lines;
    String on(PrefKey<bool> k) => p.get(k) ? 'on' : 'off';
    String set(PrefKey<String> k) => p.get(k).isEmpty ? 'default' : 'custom';
    List<String> part(String title, List<LogLine> lines) => lines.isEmpty ? const [] : ['', title, scrubLines(lines, names)];
    return [
      'Split Route $kAppVersion, service ${status?.version ?? 'not running'} (${status?.apiRev ?? 0})',
      scrub('${Platform.operatingSystem} ${Platform.operatingSystemVersion}'),
      'Network: ${network.isEmpty ? 'unknown' : network}',
      'Mode: ${p.get(D.proxyMode) ? 'proxy' : 'TUN'}, ${ref.read(connectionProvider).phase.name}',
      'Server: ${server?.kind ?? 'none'}${p.get(D.autoGroup).isEmpty ? '' : ', auto'}, ${servers.servers.length} in all',
      'WARP: ${p.get(K.warp).isEmpty ? 'off' : p.get(K.warp)}, kill switch: ${!p.get(K.killSwitch) ? 'off' : (p.get(K.killSwitchAlways) ? 'always' : 'on')}',
      'Rules: ${rules.rules.length}, the rest: ${rules.finalAction.name}',
      'DNS: servers ${set(K.dnsList)}, direct ${set(K.dnsDirect)}, hosts ${set(K.dnsHosts)}, server\'s own ${on(K.preferServerDns)}, fake IP ${on(K.fakeIp)}, mDNS ${on(K.mdns)}, cache ${on(K.dnsCache)}, stale ${on(K.dnsStale)}',
      'TUN: stack ${p.get(K.tunStack).isEmpty ? 'default' : p.get(K.tunStack)}, MTU ${p.get(K.tunMtu) == 0 ? 'default' : p.get(K.tunMtu)}, excluded networks ${p.get(K.tunExclude).trim().isEmpty ? 'none' : 'some'}, other VPNs ${p.get(K.otherVpn).trim().isEmpty ? 'none' : 'some'}',
      'Blocked: STUN ${on(K.blockStun)}, DNS bypass ${on(K.blockDnsBypass)}, QUIC ${on(K.blockQuic)}; TLS: fingerprint ${set(K.tlsFingerprint)}, fragment ${on(K.tlsFragment)}, record fragment ${on(K.tlsRecordFragment)}',
      '',
      for (final c in state.checks) '${c.step.name}: ${c.mark.name}${c.why.isEmpty ? '' : ' (${c.why})'}',
      if (state.total > 0) 'Other ways tried: ${state.tried} of ${state.total}',
      for (final f in state.fixes) 'fix: ${f.kind.name}${f.ms > 0 ? ' (${f.ms} ms)' : ''}',
      if (state.error.isNotEmpty) ...['', 'Error: ${state.error}'],
      ...part('App log', app.sublist(max(0, app.length - 50))),
      // The first errors may be older than the last lines.
      ...part('Recent errors', log.where((x) => x.level == LogLevel.error).toList().reversed.take(20).toList().reversed.toList()),
      ...part('Service log', log.sublist(max(0, log.length - 200))),
      if (!logs) ...['', 'Service log: not available'],
    ].join('\n');
  }
}

final diagnosisProvider = NotifierProvider<DiagnosisNotifier, Diagnosis>(DiagnosisNotifier.new);
