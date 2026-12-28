import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_version.dart' show kAppVersion;
import '../domain/log_line.dart';
import '../domain/stats.dart';
import '../domain/threats.dart';
import '../domain/usage.dart';
import '../domain/warp.dart' show validWarpLicense;
import '../models/models.dart' show Phase, StatsRange;
import '../state/app_state.dart';
import '../state/diagnosis.dart';
import '../state/leak_test.dart';
import '../state/prefs.dart' show K;
import '../state/service_install.dart';
import '../state/services.dart';
import '../state/speed_test.dart';
import '../state/test_history.dart' show maskedAddress;
import '../state/updates.dart';
import '../state/warp.dart';
import 'action.dart';
import 'changes.dart';
import 'lookup.dart';
import 'settings.dart';
import 'undo.dart';

const _range = {'type': 'string', 'enum': ['today', 'week', 'month', 'three_months']};
StatsRange _rangeOf(Args a) => switch (a['range']) { 'week' => StatsRange.week, 'month' => StatsRange.month, 'three_months' => StatsRange.threeMonths, _ => StatsRange.today };

String _iso(int ms) => DateTime.fromMillisecondsSinceEpoch(ms).toIso8601String();

DateTime _since(StatsRange r) {
  final (count, step) = rangeShape(r);
  return rangeStart(r, DateTime.now(), count, step);
}

void _needsConnection(Ref ref) {
  if (ref.read(connectionProvider).phase != Phase.on) throw const ControlError('Not connected: connect first.');
}

/// Waits while [running]; throws when it takes longer than [limit].
Future<void> _wait(bool Function() running, Duration limit) async {
  for (final clock = Stopwatch()..start(); running();) {
    if (clock.elapsed > limit) throw const ControlError('It takes too long; its page in the app shows how it goes.');
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}

/// WARP's answers, for a question or an account.
Plan _warp(Ref ref, Ask ask, Future<(WarpFailure, String)?> Function(WarpNotifier n) work) {
  if (ref.read(warpProvider) != null) throw const ControlError('WARP is busy with another change.');
  return Plan(() async {
    final failed = await work(ref.read(warpProvider.notifier));
    if (failed != null) throw ControlError('${failed.$1.name}: ${failed.$2}');
    return _warpStatus(ref);
  }, ask: ask);
}

Map<String, Object?> _warpStatus(Ref ref) {
  final a = ref.read(secretsProvider).warpAccount, s = ref.read(syncProvider).status;
  return {
    'set_up': a != null,
    if (a != null) ...{'account': a.type, 'has_license': a.license.isNotEmpty},
    'position': controlSetting('warp_position').get(ref),
    'protocol': controlSetting('warp_protocol').get(ref),
    if (s != null && s.hasWarp()) 'state': s.warp.state,
  };
}

Object? _shown(Ref ref, ControlSetting s) => s.secret ? '(never shown)' : (s.private && !ref.pref(K.controlPrivate) ? '(private)' : s.get(ref));

final toolActions = <ControlAction>[
  ControlAction('list_settings', 'Every setting of the app: its key, value, type and what it does.', (ref, _) async => Plan(() async => [
    for (final s in controlSettings) {'key': s.key, 'value': _shown(ref, s), 'type': s.type, if (s.choices != null) 'choices': s.choices, 'about': s.about},
  ]), reads: true),
  ControlAction('set_settings', 'Changes settings, all or none: {"dns_cache": true, "tun_mtu": 1400}. Keys and values are as in list_settings. The person is asked for the ones that take protection away or move traffic.', (ref, a) async {
    final given = (a['values']! as Map).cast<String, Object?>();
    for (final k in given.keys) {
      controlSetting(k); // an unknown one is named before anything is set
    }
    final changes = <(ControlSetting, Object)>[
      for (final s in controlSettings)
        if (given.containsKey(s.key)) (s, s.check(ref, given[s.key] ?? (throw ControlError('${s.key}: a value.')))),
    ];
    final ask = [
      for (final (s, v) in changes)
        if ((s.asks?.call(v) ?? false) && (s.secret || '${s.get(ref)}' != '${given[s.key]}')) s.secret ? s.key : '${s.key}: ${shownName('${s.get(ref)}')} → ${shownName('${given[s.key]}')}',
    ];
    return Plan(() async {
      for (final (s, v) in changes) {
        await s.set(ref, v);
      }
      return {for (final (s, _) in changes) s.key: _shown(ref, s)};
    }, ask: ask.isEmpty ? null : Ask(AskKind.settings, details: ask));
  }, properties: const {'values': {'type': 'object', 'minProperties': 1}}, required: const ['values'], cuts: true),
  ControlAction('keep_changes', 'Keeps the changes that would be undone by themselves. Call it once you have seen that you still get through.', (ref, _) async => Plan(() async => ref.read(undoProvider.notifier).keep() ? 'Kept.' : 'Nothing was waiting: either all is kept, or it was undone already (see status).')),
  ControlAction('undo_changes', 'Undoes at once the changes that wait to be kept.', (ref, _) async => Plan(() async => await ref.read(undoProvider.notifier).undo() ? 'Undone.' : 'Nothing was waiting.')),

  ControlAction('recent_changes', 'What changed lately, the newest first: servers, subscriptions, rules and profiles added, removed or changed, what is in use, and questions the person declined, each with who did it. Since the app started.', (ref, a) async =>
      Plan(() async => ref.read(changeLogProvider).last(a['limit'] as int? ?? 30)), properties: const {'limit': {'type': 'integer', 'minimum': 1, 'maximum': 200}}, reads: true),

  ControlAction('warp_status', 'Cloudflare WARP: whether it is set up, and how it is used.', (ref, _) async => Plan(() async => _warpStatus(ref)), reads: true),
  ControlAction('set_up_warp', 'Makes a free Cloudflare WARP account for this device and adds WARP to the servers. The person is asked: it accepts Cloudflare\'s terms.', (ref, _) async {
    if (ref.read(secretsProvider).warpAccount != null) throw const ControlError('WARP is set up already.');
    return _warp(ref, const Ask(AskKind.warp, details: ['https://www.cloudflare.com/application/terms/']), (n) => n.create());
  }),
  ControlAction('set_warp_license', 'Uses a WARP+ license key, or with "" goes back to a free account. The person is asked.', (ref, a) async {
    final key = textOf(a, 'license');
    if (ref.read(secretsProvider).warpAccount == null) throw const ControlError('WARP is not set up yet: use set_up_warp first.');
    if (key.isNotEmpty && !validWarpLicense(key)) throw const ControlError('A license key looks like xxxxxxxx-xxxxxxxx-xxxxxxxx.');
    return _warp(ref, Ask(AskKind.warp, details: [key.isEmpty ? 'license: -' : 'license: WARP+']), (n) => key.isEmpty ? n.removeLicense() : n.setLicense(key));
  }, properties: const {'license': {'type': 'string'}}, required: const ['license']),
  ControlAction('renew_warp', 'Replaces the WARP account ("account") or only its keys ("keys"). The person is asked.', (ref, a) async {
    if (ref.read(secretsProvider).warpAccount == null) throw const ControlError('WARP is not set up yet: use set_up_warp first.');
    return _warp(ref, Ask(AskKind.warp, details: ['renew: ${a['what']}']), (n) => a['what'] == 'keys' ? n.newKeys() : n.renew());
  }, properties: const {'what': {'type': 'string', 'enum': ['keys', 'account']}}, required: const ['what']),

  ControlAction('exit_address', 'The address and country websites see while connected.', (ref, _) async {
    _needsConnection(ref);
    return Plan(() async {
      final r = await ref.read(apiProvider).exitIp();
      return {'ip': r.ip, 'country': r.country, if (r.provider.isNotEmpty) 'provider': r.provider};
    });
  }, reads: true),
  ControlAction('test_speed', 'Measures the speed and waits for the result, up to 3 minutes. It uses the person\'s data.', (ref, _) async {
    if (ref.read(speedTestProvider).running) throw const ControlError('A speed test is running already.');
    return Plan(() async {
      ref.read(speedTestProvider.notifier).start();
      await _wait(() => ref.read(speedTestProvider).running, const Duration(minutes: 3));
      final s = ref.read(speedTestProvider), r = s.run;
      if (s.error != null || r == null) throw ControlError('The speed test failed. ${s.error ?? ''}'.trim());
      return {'download_mbps': (r.down * 8 / 1e6).toStringAsFixed(1), 'upload_mbps': (r.up * 8 / 1e6).toStringAsFixed(1), 'latency_ms': r.ping, 'jitter_ms': r.jitter, 'used_bytes': r.used, 'direct': r.direct};
    });
  }, reads: true),
  ControlAction('test_leaks', 'Checks whether the real address shows: by address, DNS, WebRTC and IPv6. The person\'s own address is masked.', (ref, _) async {
    _needsConnection(ref);
    if (ref.read(leakProvider).running) throw const ControlError('A leak test is running already.');
    return Plan(() async {
      await ref.read(leakProvider.notifier).start();
      final s = ref.read(leakProvider);
      if (!s.done) throw const ControlError('The connection changed under the test; try again.');
      final own = maskedAddress(s.own);
      return {
        'verdict': s.verdict.name,
        'checks': {for (final e in s.answers.entries) e.key.name: e.value.verdict.name},
        if (s.exit != null && s.exit!.ip != s.own?.ip) 'exit': '${s.exit!.ip} (${s.exit!.country})',
        if (own != null) 'own': '${own.ip} (${own.country})',
      };
    });
  }, reads: true),
  ControlAction('diagnose', 'Finds why the connection does not work: checks the service, internet, server, sign-in, WARP, websites and rules in turn, and tries what gets around it. It changes nothing.', (ref, _) async => Plan(() async {
    await ref.read(diagnosisProvider.notifier).run();
    final d = ref.read(diagnosisProvider);
    return {'finding': d.finding?.step.name ?? 'nothing is wrong', if (d.error.isNotEmpty) 'error': d.error, if (d.fixes.isNotEmpty) 'fixes': [for (final f in d.fixes) {'fix': f.kind.name, if (f.kind == FixKind.server) 'server': f.name, if (f.ms > 0) 'latency_ms': f.ms}], 'checks': [for (final c in d.checks) {'step': c.step.name, 'result': c.mark.name, if (c.why.isNotEmpty) 'why': c.why}]};
  }), reads: true),
  ControlAction('traffic', 'How much went through in a range, by the VPN and past it, in bytes.', (ref, a) async => Plan(() async {
    final r = _rangeOf(a);
    await ref.read(trafficLogProvider.notifier).pull();
    final b = aggregateStats(await ref.repo.trafficSince(_since(r).millisecondsSinceEpoch ~/ 300000), r, DateTime.now());
    return {
      'since': _since(r).toIso8601String(),
      'vpn_down': b.fold(0, (n, x) => n + x.proxyDown), 'vpn_up': b.fold(0, (n, x) => n + x.proxyUp),
      'direct_down': b.fold(0, (n, x) => n + x.directDown), 'direct_up': b.fold(0, (n, x) => n + x.directUp),
    };
  }), properties: const {'range': _range}, reads: true),
  ControlAction('reset_statistics', 'Deletes all recorded traffic and usage. The person is asked.', (ref, _) async => Plan(() async {
    await ref.read(trafficLogProvider.notifier).reset();
    return 'Deleted.';
  }, ask: const Ask(AskKind.resetStatistics))),

  ControlAction('service', 'The background service: "install" installs or updates it (the system asks for a password), "restart" restarts it, "uninstall" removes it. The person is asked.', (ref, a) async {
    final what = a['do']! as String;
    return switch (what) {
      'install' => Plan(() async {
        await ref.read(serviceInstallProvider.notifier).run();
        final s = ref.read(serviceInstallProvider);
        if (s?.error case final why?) throw ControlError(why);
        return statusLine(ref);
      }, ask: const Ask(AskKind.serviceInstall)),
      'restart' => Plan(() async {
        final before = ref.read(syncProvider).status?.bootId, sync = ref.read(syncProvider.notifier).sync;
        await ref.read(apiProvider).restart();
        for (final clock = Stopwatch()..start(); clock.elapsed < const Duration(seconds: 20);) {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          await sync.poll();
          if (sync.state.status != null && sync.state.status!.bootId != before) return statusLine(ref);
        }
        throw const ControlError('The service did not come back within 20 seconds.');
      }, ask: const Ask(AskKind.serviceRestart)),
      _ => Plan(() async {
        orThrow(await ref.read(installerProvider).uninstall());
        return 'Uninstalled.';
      }, ask: const Ask(AskKind.serviceUninstall)),
    };
  }, properties: const {'do': {'type': 'string', 'enum': ['install', 'restart', 'uninstall']}}, required: const ['do']),
  ControlAction('check_app_update', 'Looks for a new version of the app.', (ref, _) async => Plan(() async {
    await ref.read(updateProvider.notifier).check();
    final s = ref.read(updateProvider);
    if (s.failure != null) throw ControlError(s.failure!);
    return {'installed': kAppVersion, 'newest': s.info?.version ?? kAppVersion, 'downloaded': s.staged};
  }), reads: true),
  ControlAction('install_app_update', 'Downloads the new version of the app if needed, and installs it: the app closes and opens again. The person is asked.', (ref, _) async {
    final u = ref.read(updateProvider).info;
    if (u == null) throw const ControlError('No new version is known: use check_app_update first.');
    return Plan(() async {
      final n = ref.read(updateProvider.notifier);
      if (!ref.read(updateProvider).staged) await n.download();
      if (!ref.read(updateProvider).staged) throw ControlError(ref.read(updateProvider).failure ?? 'It could not be downloaded.');
      // After the answer is on its way: installing ends this process.
      Timer(const Duration(seconds: 1), () => unawaited(n.install()));
      return 'Installing ${u.version}: the app closes and opens again.';
    }, ask: Ask(AskKind.appUpdate, name: u.version));
  }),

  ControlAction('list_connections', 'The open connections, the ones closed lately and what rules blocked: site, app, rule, server.', (ref, a) async => Plan(() async {
    final r = await ref.read(apiProvider).connections(), max = a['limit'] as int? ?? 100, find = textOf(a, 'find').toLowerCase();
    final names = {for (final s in await ref.repo.servers()) s.id: s.name};
    bool hit(String host, String address, String app) => find.isEmpty || '$host $address $app'.toLowerCase().contains(find);
    final all = [for (final c in r.connections) if (hit(c.host, c.address, c.app)) c]..sort((x, y) => y.startedMs.compareTo(x.startedMs));
    return {
      'connections': [
        for (final c in all.take(max))
          {'id': c.id, 'open': c.closedMs.isZero, 'site': c.host.isEmpty ? c.address : c.host, 'port': c.port, 'app': c.app, 'rule': c.list.isEmpty ? c.rule : c.list, 'to': c.direct ? 'direct' : names[c.tunnel] ?? 'auto', 'down': c.down.toInt(), 'up': c.up.toInt()},
      ],
      'blocked': [for (final b in r.blocked.where((b) => hit(b.host, b.address, b.app)).take(max)) {'site': b.host.isEmpty ? b.address : b.host, 'app': b.app, 'rule': b.list.isEmpty ? b.rule : b.list, 'count': b.count.toInt()}],
    };
  }), properties: const {'find': {'type': 'string', 'description': 'Part of a site, address or app'}, 'limit': {'type': 'integer', 'minimum': 1, 'maximum': 1000}}, reads: true, private: true),
  ControlAction('list_threats', 'The known malware, phishing and miner sites that threat protection blocked in the last 30 days, by program, the latest first.', (ref, a) async => Plan(() async => [
    for (final t in threatsOf(await ref.repo.threats()).take(a['limit'] as int? ?? 50))
      {'site': t.site, 'app': t.app, 'browser': t.byBrowser, 'addresses': [...t.addresses], 'ports': [...t.ports], 'protocols': [for (final (network, protocol) in t.kinds) protocol.isEmpty ? network : '$network/$protocol'], 'attempts': t.attempts, 'first': _iso(t.first), 'last': _iso(t.last)},
  ]), properties: const {'limit': {'type': 'integer', 'minimum': 1, 'maximum': 1000}}, reads: true, private: true),
  ControlAction('close_connections', 'Ends connections by their ids from list_connections. The person is asked.', (ref, a) async {
    final ids = (a['ids']! as List).cast<String>();
    return Plan(() async {
      await ref.read(apiProvider).closeConnections(ids);
      return 'Closed.';
    }, ask: Ask(AskKind.closeConnections, name: '${ids.length}'));
  }, properties: const {'ids': {'type': 'array', 'items': {'type': 'string'}, 'minItems': 1}}, required: const ['ids'], private: true),
  ControlAction('usage', 'What each app, site or server used in a range, the most first, in bytes.', (ref, a) async => Plan(() async {
    await ref.read(trafficLogProvider.notifier).pull();
    final by = UsageBy.values.byName(a['by'] as String? ?? 'app');
    final names = {for (final s in await ref.repo.servers()) s.id: s.name};
    return [
      for (final u in (await ref.repo.usageSince(usageSlotOf(_since(_rangeOf(a))), by)).take(a['limit'] as int? ?? 50))
        {by.name: u.key.isEmpty ? '(unknown)' : names[u.key] ?? u.key, 'down': u.down, 'up': u.up},
    ];
  }), properties: const {'range': _range, 'by': {'type': 'string', 'enum': ['app', 'site', 'server']}, 'limit': {'type': 'integer', 'minimum': 1, 'maximum': usageListMax}}, reads: true, private: true),
  ControlAction('logs', 'The service\'s log, the newest last, with repeated lines counted once. Narrow it by server, level, minutes or text.', (ref, a) async {
    final s = a['server'] == null ? null : await ref.server(a['server']! as String);
    return Plan(() async {
      final r = await ref.read(apiProvider).logs(), find = textOf(a, 'find').toLowerCase(), minutes = a['minutes'] as int?;
      final least = LogLevel.values.byName(a['level'] as String? ?? 'info').index, after = minutes == null ? null : DateTime.now().subtract(Duration(minutes: minutes));
      final tag = s == null ? null : RegExp('\\bt-${RegExp.escape(s.id)}(?![a-z0-9_-])');
      final out = <(LogLine, int)>[];
      for (final x in LogLine.parseAll(r.lines, [for (final t in r.atMs) t.toInt()])) {
        if (x.level.index < least || (after != null && (x.at?.isBefore(after) ?? false)) || !x.text.toLowerCase().contains(find)) continue;
        if (s != null && !tag!.hasMatch(x.text) && !x.text.contains(s.name)) continue;
        final same = out.isNotEmpty && out.last.$1.text == x.text;
        same ? out.last = (x, out.last.$2 + 1) : out.add((x, 1));
      }
      final n = a['lines'] as int? ?? 100;
      return out.isEmpty ? 'No line matches.' : [for (final (x, times) in out.skip(out.length > n ? out.length - n : 0)) '$x${times > 1 ? ' (x$times)' : ''}'].join('\n');
    });
  }, properties: const {
    'server': {'type': 'string', 'minLength': 1, 'maxLength': 256, 'description': 'Only lines about this server, by id or name'},
    'level': {'type': 'string', 'enum': ['info', 'warn', 'error'], 'description': 'This level and worse'},
    'minutes': {'type': 'integer', 'minimum': 1, 'maximum': 10080, 'description': 'Only the last minutes'},
    'find': {'type': 'string', 'description': 'Only lines with this text'},
    'lines': {'type': 'integer', 'minimum': 1, 'maximum': 2000, 'description': 'At most this many; 100 by default'},
  }, reads: true, private: true),
];

/// The service in a line, for what replaced it.
String statusLine(Ref ref) {
  final s = ref.read(syncProvider);
  return 'The service is ${s.link.name}${s.status == null ? '' : ', version ${s.status!.version}'}.';
}
