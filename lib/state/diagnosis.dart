import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError, StatusCode;

import '../core/app_version.dart';
import '../domain/scrub.dart';
import '../domain/warp.dart' show warpServer;
import '../link/daemon_link.dart' show LinkState;
import '../models/models.dart';
import 'connection.dart';
import 'latency.dart';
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

class Diagnosis {
  const Diagnosis({this.checks = const [], this.running = false, this.error = ''});
  final List<Check> checks;
  final bool running;

  /// The service's own words for what failed, scrubbed. For the report.
  final String error;

  bool get done => !running && checks.isNotEmpty;

  /// What to tell first: the first step that failed, else the first with a warning; null when nothing is wrong.
  Check? get finding => checks.where((c) => c.mark == CheckMark.fail).firstOrNull ?? checks.where((c) => c.mark == CheckMark.warn).firstOrNull;
}

const _probe = 'https://www.gstatic.com/generate_204';

class DiagnosisNotifier extends Notifier<Diagnosis> {
  @override
  Diagnosis build() => const Diagnosis();

  Future<void> run() async {
    if (state.running) return;
    final found = <CheckStep, Check>{};
    var error = '';
    void show({CheckStep? now, bool running = true}) => state = Diagnosis(
      running: running,
      error: error,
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
        if (detail != null && error.isEmpty) error = scrub(detail, known: ref.read(serversProvider).servers.map((s) => s.name));
        // An internet that answers nothing but the VPN's server is a filtered one, not a broken one.
        final net = found[CheckStep.internet];
        if (s == CheckStep.connection && mark == CheckMark.ok && net?.why == 'offline') found[CheckStep.internet] = const Check(CheckStep.internet, CheckMark.warn, 'filtered');
        // Nothing after these can work.
        if (mark == CheckMark.fail && (s == CheckStep.service || s == CheckStep.server || s == CheckStep.signIn || why == 'no_network' || why == 'blocked')) break;
      }
    } finally {
      if (ref.mounted) show(running: false);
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
          if (!n.internet) return (CheckMark.fail, 'offline', null);
          return n.dns ? ok : (CheckMark.warn, 'dns', null);
        } on GrpcError catch (e) {
          if (e.code == StatusCode.unimplemented) return skipped;
          return (CheckMark.warn, 'unknown', e.message);
        }
      case CheckStep.server:
        if (server.isEmpty) return (CheckMark.fail, 'no_server', null);
        if (ref.read(warpSetupProvider.notifier).neededToConnect(server)) return (CheckMark.fail, 'warp_setup', null);
        final problem = sync.problems[server];
        return problem == null ? ok : (CheckMark.fail, 'server_settings', problem);
      case CheckStep.signIn:
        if (conn.error == 'needs_auth' || conn.error == 'auth_refused') return (CheckMark.fail, conn.error!, null);
        return on ? ok : skipped;
      case CheckStep.connection:
        // A pool has no one server to ask, and what the service refuses is said by the connection.
        final failed = on && conn.phase == Phase.failed;
        if (!pooled) {
          final r = (await api.test([server])).results[server];
          if (r == null || r.error.isNotEmpty) return (CheckMark.fail, 'no_answer', failed ? conn.error : r?.error);
          if (!failed) return on ? (CheckMark.ok, 'ms:${r.ms}', null) : (CheckMark.warn, 'off', null);
        }
        if (failed) return (CheckMark.fail, 'failed', conn.error);
        return on ? ok : (CheckMark.warn, 'off', null);
      case CheckStep.warp:
        final s = sync.status;
        if (!on || s == null || !s.hasWarp() || server == warpServer) return skipped;
        return switch (s.warp.state) { 'down' => (CheckMark.fail, 'warp_down', s.warp.error), 'connecting' => (CheckMark.warn, 'warp_waiting', null), _ => ok };
      case CheckStep.websites:
        if (!on || conn.phase != Phase.on) return skipped;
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

  /// What a person can send to whoever helps them. No address, name, server or key: only what was found and which settings are on.
  String report() {
    final p = ref.read(prefsProvider), status = ref.read(syncProvider).status, server = ref.read(serversProvider).servers.where((s) => s.id == ref.read(effectiveServerIdProvider)).firstOrNull;
    return [
      'Split Route $kAppVersion, service ${status?.version ?? 'not running'} (${status?.apiRev ?? 0})',
      scrub('${Platform.operatingSystem} ${Platform.operatingSystemVersion}'),
      'Mode: ${p.get(D.proxyMode) ? 'proxy' : 'TUN'}, ${ref.read(connectionProvider).phase.name}',
      'Server: ${server?.kind ?? 'none'}${p.get(D.autoGroup).isEmpty ? '' : ', auto'}',
      'WARP: ${p.get(K.warp).isEmpty ? 'off' : p.get(K.warp)}, kill switch: ${!p.get(K.killSwitch) ? 'off' : (p.get(K.killSwitchAlways) ? 'always' : 'on')}',
      '',
      for (final c in state.checks) '${c.step.name}: ${c.mark.name}${c.why.isEmpty ? '' : ' (${c.why})'}',
      if (state.error.isNotEmpty) ...['', 'Error: ${state.error}'],
    ].join('\n');
  }
}

final diagnosisProvider = NotifierProvider<DiagnosisNotifier, Diagnosis>(DiagnosisNotifier.new);
