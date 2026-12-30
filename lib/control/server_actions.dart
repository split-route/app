import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../domain/credentials.dart' show takeOvpnSignIn;
import '../domain/deep_link.dart' show AppAction, defaultPauseMinutes, isSubscriptionLink, maxPauseMinutes;
import '../domain/describe.dart' show needsSignIn, sessionProtocols;
import '../domain/server_file.dart';
import '../domain/server_form.dart' as form;
import '../domain/server_risk.dart' show ServerRisk;
import '../domain/snapshot_builder.dart' show Secret, autoMembers, autoMinServers, overrideRemote;
import '../domain/warp.dart' show warpServer;
import '../models/models.dart' show Phase;
import '../state/app_state.dart';
import '../state/commands.dart';
import '../state/pause.dart';
import '../state/prefs.dart';
import '../state/server_risk.dart' show serverRisksProvider;
import '../state/services.dart';
import '../store/database.dart' as db;
import 'action.dart';
import 'lookup.dart';
import 'undo.dart';

final _serverFile = RegExp(r'\.(ovpn|conf|json|ya?ml|txt|mobileconfig|sswan|pcf|pbk|xml)$', caseSensitive: false);

const _name = {'type': 'string', 'minLength': 1, 'maxLength': 256};
const _server = {..._name, 'description': 'A server, by id or name'};
const _group = {..._name, 'description': 'A subscription, by id or name, or "added" for the servers added by hand'};
const _subscription = {..._name, 'description': 'A subscription, by id or name'};
const _forced = {'type': 'string', 'enum': ['', 'on', 'off']};

Future<Map<String, Object?>> statusOf(Ref ref) async {
  final c = ref.read(connectionProvider), s = ref.read(syncProvider), p = ref.read(prefsProvider);
  final names = {for (final x in await ref.repo.servers()) x.id: x.name};
  final undo = ref.read(undoProvider);
  final auto = p.get(D.autoGroup);
  final st = s.status;
  return {
    'connection': c.phase.name,
    'why': ?c.error,
    if (c.since != null && c.phase == Phase.on) 'connected_since': c.since!.toIso8601String(),
    'mode': p.get(D.proxyMode) ? 'proxy' : 'tun',
    'server': names[ref.read(connectionProvider.notifier).server],
    if (auto.isNotEmpty) 'auto_group': auto == '-' ? 'added' : (await ref.repo.subscriptions()).where((x) => x.id == auto).firstOrNull?.name,
    'profile': (await ref.repo.profiles()).where((x) => x.id == p.get(D.profile)).firstOrNull?.name,
    'kill_switch': {
      'on': p.get(K.killSwitch),
      'now': !(st?.killSwitch.armed ?? false) ? 'not_active' : c.phase == Phase.on ? 'only_the_vpn_gets_out' : 'everything_is_blocked',
      if (st != null && st.killSwitch.error.isNotEmpty) 'error': st.killSwitch.error,
    },
    if (p.get(D.pausedUntil) != 0) 'paused_until': DateTime.fromMillisecondsSinceEpoch(p.get(D.pausedUntil)).toIso8601String(),
    'service': {'link': s.link.name, 'version': st?.version, 'refused': ?s.error, if (st != null && st.warnings.isNotEmpty) 'warnings': [...st.warnings]},
    if (undo.at != null) 'changes_undone_at': undo.at!.toIso8601String(),
    if (undo.undone != null) 'last_undone_at': undo.undone!.toIso8601String(),
  };
}

Map<String, Object?> _serverRow(Ref ref, db.Server s, Map<String, String> groups) {
  final st = ref.read(serversProvider), sync = ref.read(syncProvider);
  return {
    'id': s.id,
    'name': s.name,
    'protocol': s.protocol,
    'group': s.subscriptionId == null ? 'added' : groups[s.subscriptionId],
    if (s.country.isNotEmpty) 'country': s.country,
    if (s.id == ref.pref(D.selectedServer) && ref.pref(D.autoGroup).isEmpty) 'selected': true,
    if (sync.status?.tunnels[s.id] case final t?) 'state': t.state,
    ..._tested(ref, s, st.pings.containsKey(s.id), st.pings[s.id], st.pingErrors[s.id]),
    'problem': ?sync.problems[s.id],
    if (s.needsAuth) 'credentials_saved': ref.read(secretsProvider).serverSecret(s.id)?.hasSignIn ?? false,
    if (s.warning.isNotEmpty) 'warning': s.warning,
    if (ref.read(serverRisksProvider)[s.id] case final risks?) 'risks': [for (final r in risks) _riskText(r)],
  };
}

String _riskText(ServerRisk r) => switch (r) {
  ServerRisk.identity => 'the server is not verified, so someone on the way can stand in for it',
  ServerRisk.plain => 'the traffic to it is not encrypted',
  ServerRisk.weak => 'its encryption is old and weak',
};

/// The last test in words that tell a server that failed from one that was never tried.
Map<String, Object?> _tested(Ref ref, db.Server s, bool done, int? ms, String? why) {
  if (!done) return const {'test': 'not_tested'};
  if (ms != null) return {'test': 'ok', 'latency_ms': ms};
  if (why == null) return const {'test': 'timeout'};
  const notLoaded = 'Not loaded';
  if (!why.startsWith(notLoaded)) return {'test': 'failed', 'test_error': why};
  final detail = why.substring(notLoaded.length).replaceFirst(RegExp('^: '), '');
  final signIn = s.needsAuth && !(ref.read(secretsProvider).serverSecret(s.id)?.hasSignIn ?? false);
  return {
    'test': 'not_tested',
    'test_error': signIn ? 'It has no sign-in yet.' : detail.isEmpty ? 'The service does not run this server.' : detail,
    'next': signIn
        ? 'The person can enter it in the app (Servers, the server\'s menu), or use sign_in_server.'
        : detail.isEmpty && sessionProtocols.contains(s.protocol)
        ? 'The background service is older than the app and tests such a server only while it is in use: update it with service "install", or use use_server.'
        : 'use_server loads it; diagnose then says what is wrong.',
  };
}

/// What an OpenVPN [profile] asks for that is left out, as the app decides it.
List<String> _leftOut(String profile) => [
  if (RegExp(r'^\s*redirect-(gateway|private)\b', multiLine: true).hasMatch(profile)) 'redirect-gateway is ignored: the app\'s rules and default route decide what goes through the VPN.',
];

/// Waits until server [s], just chosen, is up or has failed, 20 seconds at most.
Future<Map<String, Object?>> _inUse(Ref ref, db.Server s) async {
  if (!ref.pref(D.vpnOn)) return {'server': s.name, 'state': 'not_connected', 'next': 'The VPN is off: call connect to use it.'};
  final sync = ref.read(syncProvider.notifier).sync..retry([s.id]);
  if (await sync.flush() case final why?) return {'server': s.name, 'state': 'unknown', 'error': why};
  for (final clock = Stopwatch()..start();;) {
    final t = sync.state.status?.tunnels[s.id], problem = sync.state.problems[s.id];
    if (problem != null) return {'server': s.name, 'state': 'failed', 'error': problem};
    switch (t?.state) {
      case 'connected' || 'ready':
        return {'server': s.name, 'state': t!.state};
      case 'failed':
        return {'server': s.name, 'state': 'failed', 'error': t!.error, 'next': 'Nothing goes through it. diagnose says more, and use_server with another server goes back.'};
      case 'needs_auth':
        return {'server': s.name, 'state': 'needs_auth', 'next': 'It waits for its sign-in: the person can enter it in the app, or use sign_in_server.'};
    }
    if (clock.elapsed > const Duration(seconds: 20)) return {'server': s.name, 'state': t?.state ?? 'unknown', 'next': 'It is still connecting: call status in a few seconds.'};
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await sync.poll();
  }
}

/// [options] for reading: without certificates, and an OpenVPN profile's many remotes counted.
Map<String, Object?> _short(db.Server s) {
  if (s.protocol != 'openvpn') {
    Object? walk(Object? v, [String key = '']) => switch (v) {
      final Map<String, dynamic> m => {for (final e in m.entries) e.key: walk(e.value, e.key)},
      final List<dynamic> l when key.contains('certificate') => '(${l.length} lines)',
      final String t when key.contains('certificate') && t.contains('\n') => '(${LineSplitter.split(t).length} lines)',
      final List<dynamic> l => [for (final x in l) walk(x)],
      _ => v,
    };
    return {'options': walk(jsonDecode(s.options))};
  }
  final text = s.options.replaceAll(RegExp(r'^[ \t]*<([\w-]+)>[\s\S]*?^[ \t]*</\1>[ \t]*\r?$', multiLine: true), '');
  final lines = [for (final x in LineSplitter.split(text)) if (x.trim() case final t when t.isNotEmpty && !t.startsWith('#') && !t.startsWith(';')) t];
  final remotes = [for (final x in lines) if (x.startsWith('remote ')) x.substring(7).trim()];
  return {
    'remotes': {'count': remotes.length, 'first': remotes.take(3).toList()},
    'options': [for (final x in lines) if (!x.startsWith('remote ')) x],
  };
}

Future<Map<String, String>> _groups(Ref ref) async => {for (final s in await ref.repo.subscriptions()) s.id: s.name};

Map<String, Object?> _modeRow(AutoModeWithServersView m) => {
  'id': m.mode.id,
  'name': m.mode.name,
  'strategy': m.mode.strategy,
  'built_in': m.mode.builtin,
  'chosen': m.mode.chosen,
  if (!m.mode.builtin) ...{
    'active_count': m.mode.activeCount,
    'tolerance_ms': m.mode.toleranceMs,
    'tolerance_percent': m.mode.tolerancePct,
    'min_stay_seconds': m.mode.minStayS,
    'interval_seconds': m.mode.intervalS,
    'jitter_weight': m.mode.jitterWeight,
    'max_switches': m.mode.maxSwitches,
    'sticky_seconds': m.mode.stickyTtlS,
    if (m.mode.country.isNotEmpty) 'country': m.mode.country,
    if (m.servers.isNotEmpty) 'servers': m.servers,
  },
};

typedef AutoModeWithServersView = ({db.AutoMode mode, List<String> servers});

Future<List<AutoModeWithServersView>> _modes(Ref ref, String? group) async {
  await ref.repo.ensureAutoModes(group);
  final names = {for (final s in await ref.repo.servers()) s.id: s.name};
  return [
    for (final m in await ref.repo.autoModes())
      if (m.mode.subscriptionId == group) (mode: m.mode, servers: [for (final s in m.servers) ?names[s]]),
  ];
}

Future<db.AutoMode> _mode(Ref ref, String? group, String what) async =>
    (await _modes(ref, group)).map((m) => m.mode).where((m) => m.id == what || m.name.toLowerCase() == what.toLowerCase()).firstOrNull ??
    (throw ControlError('The group has no mode "$what".'));

Future<Object?> _command(Ref ref, AppAction a, {int minutes = 0}) async {
  orThrow(await ref.read(commandsProvider.notifier).run((action: a, name: '', minutes: minutes)));
  return statusOf(ref);
}

String _httpAddress(String url) => isSubscriptionLink(url) ? url.trim() : throw const ControlError('A subscription address must be an http or https address.');

final serverActions = <ControlAction>[
  ControlAction('status', 'The connection, server, routing profile, kill switch and service as they are now. Call it first.', (ref, _) async => Plan(() => statusOf(ref)), reads: true),
  ControlAction('connect', 'Turns the VPN (or the proxy, in proxy mode) on and waits until it is up, 25 seconds at most.', (ref, _) async {
    final p = ref.read(prefsProvider);
    if (p.get(D.autoGroup).isEmpty && ref.read(warpSetupProvider.notifier).neededToConnect(p.get(D.selectedServer))) throw const ControlError('WARP is not set up yet: use set_up_warp, or turn warp_position off.');
    return Plan(() => _command(ref, AppAction.connect));
  }),
  ControlAction('disconnect', 'Turns the connection off. The person is asked.', (ref, _) async => Plan(() => _command(ref, AppAction.disconnect), ask: ref.pref(D.vpnOn) || ref.read(pauseProvider) != null ? const Ask(AskKind.disconnect) : null), cuts: true),
  ControlAction('pause', 'Turns the connection off for some minutes; it comes back by itself. The person is asked.', (ref, a) async {
    final m = a['minutes'] as int? ?? defaultPauseMinutes;
    return Plan(() => _command(ref, AppAction.pause, minutes: m), ask: Ask(AskKind.pause, name: '$m'));
  }, properties: const {'minutes': {'type': 'integer', 'minimum': 1, 'maximum': maxPauseMinutes}}),

  ControlAction('list_servers', 'The servers: id, name, protocol, group, country, and the last test ("ok" with latency_ms, "timeout", "failed", or "not_tested"). "state" is what the engine has now: only "connected" proves a sign-in, "credentials_saved" does not.', (ref, a) async {
    final find = textOf(a, 'find').toLowerCase();
    final all = a['group'] == null, g = all ? null : await ref.group(a['group']! as String);
    return Plan(() async {
      final groups = await _groups(ref);
      return [for (final s in await ref.repo.servers()) if ((all || s.subscriptionId == g) && '${s.name} ${s.protocol} ${s.country}'.toLowerCase().contains(find)) _serverRow(ref, s, groups)];
    });
  }, properties: const {'group': _group, 'find': {'type': 'string', 'description': 'Part of a name, protocol or country code'}}, reads: true),
  ControlAction('get_server', 'One server with its settings (sing-box options, or an OpenVPN profile). Passwords and keys are never included; certificates and most remotes are left out unless "full" is true.', (ref, a) async {
    final s = await ref.server(a['server']! as String);
    return Plan(() async => {
      ..._serverRow(ref, s, await _groups(ref)),
      if (s.viaServerId != null) 'through': (await ref.repo.servers()).where((x) => x.id == s.viaServerId).firstOrNull?.name,
      if (s.remoteOverride.isNotEmpty) 'remote': s.remoteOverride,
      // As the database has them: the credentials are kept apart, in the keychain.
      if (a['full'] == true) 'options': s.protocol == 'openvpn' ? s.options : jsonDecode(s.options) else ..._short(s),
    });
  }, properties: const {'server': _server, 'full': {'type': 'boolean'}}, required: const ['server'], reads: true),
  ControlAction('add_servers', 'Adds servers from text: share links (vless://, vmess://, trojan://, ss://, hysteria2://, ...), a sing-box, Clash or WireGuard configuration. For a file use add_server_file, without reading it. For a subscription address use add_subscription.', (ref, a) async {
    final text = a['text']! as String;
    if (isSubscriptionLink(text)) throw const ControlError('This is a web address: use add_subscription.');
    return Plan(() async {
      final r = await ref.read(serversProvider.notifier).addFromText(text, wireGuardName: a['name'] as String?);
      if (r.added == 0) throw ControlError(r.skipped.isEmpty ? 'No server was found in the text.' : r.skipped.join('\n'));
      final groups = await _groups(ref);
      return {'added': [for (final s in await ref.repo.servers()) if (r.ids.contains(s.id)) _serverRow(ref, s, groups)], if (r.skipped.isNotEmpty) 'skipped': r.skipped};
    });
  }, properties: const {'text': {'type': 'string', 'minLength': 1}, 'name': {..._name, 'description': 'Name of a WireGuard configuration, which has none of its own'}}, required: const ['text']),
  ControlAction('add_server_file', 'Adds the servers of a file on this computer: OpenVPN (.ovpn), WireGuard (.conf), sing-box (.json), Clash (.yaml), share links (.txt), or the file of another VPN client: an Apple profile (.mobileconfig), strongSwan (.sswan), Cisco (.pcf, .xml) or Windows (.pbk). Give the path and do not read the file yourself: it holds private keys, which then stay on this computer. The engine checks each server first and one it can not run is refused with the reason; test_servers then shows whether it connects.', (ref, a) async {
    var path = a['path']! as String;
    if (path.startsWith('~/')) path = '${Platform.environment['HOME'] ?? ''}${path.substring(1)}';
    if (!p.isAbsolute(path)) throw const ControlError('Give the full path of the file.');
    final String real;
    try {
      real = await File(path).resolveSymbolicLinks();
    } on FileSystemException {
      throw const ControlError('There is no such file, or the app may not open it.');
    }
    // Not any file: what the app says of one it can't use could tell what is in it.
    if (!_serverFile.hasMatch(real) || !FileSystemEntity.isFileSync(real)) throw const ControlError('Not a server file: .ovpn, .conf, .json, .yaml, .yml, .txt, .mobileconfig, .sswan, .pcf, .pbk or .xml.');
    return Plan(() async {
      final List<int> data;
      try {
        data = await readServerBytes(real);
      } on FileSystemException {
        throw const ControlError('The app may not open this file. macOS may have asked the person for access to its folder: they can allow it and you can try again.');
      }
      final text = serverText(data);
      final n = ref.read(serversProvider.notifier), name = textOf(a, 'name').isEmpty ? serverNameOf(path) : textOf(a, 'name');
      final List<String> ids;
      var skipped = 0;
      final notes = isOpenVpnFile(real, text) ? _leftOut(text) : const <String>[];
      if (isOpenVpnFile(real, text)) {
        ids = [await n.addOpenVpn(name, text)];
      } else {
        final nodes = await n.readFile(real, data);
        if (nodes.needsPassword) throw const ControlError('A certificate in the file needs its password: the person can import the file in the app, which asks for it.');
        final r = await n.addNodes(nodes, wireGuardName: isClientFile(real) ? null : name);
        ids = r.ids;
        skipped = r.skipped.length;
        if (ids.isEmpty) throw const ControlError('No server was found in the file.');
      }
      final groups = await _groups(ref);
      return {'added': [for (final s in await ref.repo.servers()) if (ids.contains(s.id)) _serverRow(ref, s, groups)], 'engine_accepts': true, if (notes.isNotEmpty) 'notes': notes, if (skipped > 0) 'skipped': skipped};
    });
  }, properties: const {'path': {'type': 'string', 'minLength': 1, 'maxLength': 4096}, 'name': {..._name, 'description': 'For OpenVPN and WireGuard; without it, the name of the file'}}, required: const ['path']),
  ControlAction('add_openvpn_server', 'Adds an OpenVPN server from the text of its profile. For an .ovpn file use add_server_file, without reading it: the text holds the person\'s private key.', (ref, a) async => Plan(() async {
    // One that is given replaces the profile's own; the two are never mixed.
    final own = a['username'] == null && a['password'] == null ? takeOvpnSignIn(a['profile']! as String) : null;
    final sign = Secret(username: a['username'] as String? ?? own?.username ?? '', password: a['password'] as String? ?? own?.password ?? '', keyPassword: a['key_password'] as String? ?? '');
    final id = await ref.read(serversProvider.notifier).addOpenVpn(textOf(a, 'name'), a['profile']! as String, signIn: sign);
    final notes = _leftOut(a['profile']! as String);
    return {..._serverRow(ref, await ref.server(id), await _groups(ref)), 'engine_accepts': true, if (notes.isNotEmpty) 'notes': notes};
  }), properties: const {'name': _name, 'profile': {'type': 'string', 'minLength': 1}, 'username': {'type': 'string'}, 'password': {'type': 'string'}, 'key_password': {'type': 'string'}}, required: const ['name', 'profile']),
  ControlAction('edit_server', 'Changes a server. The person is asked for anything but a new name. "options" are merged into its sing-box options (null removes a key), so credentials that are not named stay. It is not undone by itself.', (ref, a) async {
    final s = await ref.server(a['server']! as String);
    if (s.id == warpServer) throw const ControlError('WARP has settings of its own: see list_settings.');
    final secrets = ref.read(secretsProvider);
    final via = a['through'] as String?, remote = a['remote'] as String?, patch = a['options'] as Map?;
    final viaId = via == null || via.isEmpty ? null : (await ref.server(via)).id;
    if (viaId != null) {
      // A chain that comes back to this server would never connect.
      final all = {for (final x in await ref.repo.servers()) x.id: x.viaServerId};
      for (String? at = viaId; at != null; at = all.remove(at)) {
        if (at == s.id) throw const ControlError('A server can not go through itself.');
      }
    }
    if (remote != null) {
      if (s.protocol != 'openvpn') throw const ControlError('Only an OpenVPN server has a remote; change "options".');
      try {
        if (remote.trim().isNotEmpty) overrideRemote(s.options, remote);
      } on FormatException catch (e) {
        throw ControlError(e.message);
      }
    }
    db.ServersCompanion? changed;
    if (patch != null) {
      if (s.protocol == 'openvpn') throw const ControlError('An OpenVPN server has no options to change; add it again with another profile.');
      final now = jsonDecode(secrets.withCredentials(s.id, s.protocol, s.options)) as Map<String, dynamic>;
      final next = mergePatch(now, patch.cast<String, Object?>());
      final type = next['type'];
      final kind = type is String && type != now['type'] ? type : s.protocol;
      if (form.problem(kind, next) case final why?) throw ControlError(why);
      // The service's own importer applies every refusal (a key that reads a file, a detour).
      final nodes = await ref.read(apiProvider).parseLinks(form.wrapped(form.normalized(next)));
      if (nodes.nodes.isEmpty) throw ControlError(nodes.skipped.isEmpty ? 'These options are not valid.' : nodes.skipped.map((x) => x.reason).join('\n'));
      changed = db.ServersCompanion(protocol: Value(nodes.nodes.first.protocol), options: Value(utf8.decode(nodes.nodes.first.options)));
    }
    final moves = via != null || remote != null || patch != null;
    return Plan(() async {
      if (textOf(a, 'name').isNotEmpty) await ref.repo.renameServer(s.id, textOf(a, 'name'));
      if (changed != null) await ref.repo.updateServer(s.id, changed);
      if (remote != null) await ref.repo.updateServer(s.id, db.ServersCompanion(remoteOverride: Value(remote.trim())));
      if (via != null) await ref.repo.updateServer(s.id, db.ServersCompanion(viaServerId: Value(viaId)));
      if (moves) {
        ref.read(syncProvider.notifier).sync.retry([s.id]);
        unawaited(ref.read(serversProvider.notifier).testAfterSync([s.id]));
      }
      return _serverRow(ref, await ref.server(s.id), await _groups(ref));
    }, ask: moves
        ? Ask(AskKind.changeServer, name: shownName(s.name), details: [
            if (via != null) 'through: ${via.isEmpty ? '-' : shownName(via)}',
            if (remote != null) 'remote: ${shownName(remote)}',
            // The keys only: a value may be a password.
            if (patch != null) 'options: ${patch.keys.map((k) => shownName('$k')).join(', ')}',
            if (patch != null && patch['server'] is String) 'server: ${shownName(patch['server']! as String)}',
          ])
        : null);
  }, properties: const {
    'server': _server,
    'name': _name,
    'options': {'type': 'object', 'description': 'sing-box fields to change, for all but OpenVPN'},
    'remote': {'type': 'string', 'description': 'OpenVPN: host, host:port or [v6]:port in place of the profile\'s; "" is the profile\'s own'},
    'through': {'type': 'string', 'description': 'Another server this one connects through; "" for none'},
  }, required: const ['server']),
  ControlAction('sign_in_server', 'Saves the user name and password a server asks for. The person is asked. They pass through this program: the person can type them in the app instead.', (ref, a) async {
    final s = await ref.server(a['server']! as String);
    if (!s.needsAuth && !needsSignIn(s.protocol, s.options)) throw ControlError('"${s.name}" asks for no sign-in.');
    for (final k in const ['username', 'password', 'key_password']) {
      if (utf8.encode(a[k] as String? ?? '').length > 128) throw ControlError('$k: at most 128 bytes.');
    }
    return Plan(() async {
      final old = ref.read(secretsProvider).serverSecret(s.id);
      await ref.read(secretsProvider).saveServer(s.id, Secret(username: a['username'] as String? ?? old?.username ?? '', password: a['password'] as String? ?? old?.password ?? '', keyPassword: a['key_password'] as String? ?? old?.keyPassword ?? ''));
      ref.read(syncProvider.notifier).sync.retry([s.id]);
      return 'Saved.';
    }, ask: Ask(AskKind.signIn, name: shownName(s.name)));
  }, properties: const {'server': _server, 'username': {'type': 'string'}, 'password': {'type': 'string'}, 'key_password': {'type': 'string'}}, required: const ['server']),
  ControlAction('remove_servers', 'Removes servers for good. The person is asked. The server in use can not be removed.', (ref, a) async {
    final rows = [for (final x in a['servers']! as List) await ref.server(x as String)];
    return Plan(() async {
      orThrow(await ref.read(serversProvider.notifier).removeAll([for (final s in rows) s.id]));
      return 'Removed.';
    }, ask: Ask(AskKind.removeServers, name: '${rows.length}', details: [for (final s in rows) shownName(s.name)]));
  }, properties: const {'servers': {'type': 'array', 'items': _server, 'minItems': 1}}, required: const ['servers']),
  ControlAction('use_server', 'Chooses the server everything tunneled goes through (it leaves Auto), and waits until it is up or says why not. The person is asked.', (ref, a) async {
    final s = await ref.server(a['server']! as String);
    ref.needsWarp(s.id);
    return Plan(() async {
      await ref.read(serversProvider.notifier).select(s.id);
      ref.unsafeAsked();
      return _inUse(ref, s);
    }, ask: Ask(AskKind.server, name: shownName(s.name)));
  }, properties: const {'server': _server}, required: const ['server'], cuts: true),
  ControlAction('use_auto', 'Lets Auto choose among the servers of a group, with one of its modes. The person is asked.', (ref, a) async {
    final g = await ref.group(a['group']! as String);
    if (autoMembers(await ref.repo.servers(), g).length < autoMinServers) throw const ControlError('Auto needs $autoMinServers or more servers in the group.');
    final m = a['mode'] == null ? null : await _mode(ref, g, a['mode']! as String);
    return Plan(() async {
      if (m != null) await ref.repo.chooseAutoMode(m.id);
      await ref.read(serversProvider.notifier).selectAuto(g);
      ref.unsafeAsked();
      return statusOf(ref);
    }, ask: Ask(AskKind.auto, name: shownName(g == null ? 'added' : (await ref.subscription(g)).name), details: [if (m != null) shownName(m.name)]));
  }, properties: const {'group': _group, 'mode': {..._name, 'description': 'A mode of the group, by id or name (see list_auto_modes)'}}, required: const ['group'], cuts: true),
  ControlAction('list_auto_modes', 'The ways Auto can choose in a group.', (ref, a) async {
    final g = await ref.group(a['group']! as String);
    return Plan(() async => [for (final m in await _modes(ref, g)) _modeRow(m)]);
  }, properties: const {'group': _group}, required: const ['group'], reads: true),
  ControlAction('save_auto_mode', 'Adds a mode of Auto to a group, or changes one ("mode"). What is not given keeps its value. A built-in mode can not be changed.', (ref, a) async {
    final g = await ref.group(a['group']! as String);
    final old = a['mode'] == null ? null : await _mode(ref, g, a['mode']! as String);
    final had = old == null ? const <String>{} : (await ref.repo.autoModes()).firstWhere((m) => m.mode.id == old.id).servers;
    final servers = a['servers'] == null ? had : {for (final s in a['servers']! as List) (await ref.server(s as String)).id};
    if (old == null && textOf(a, 'name').isEmpty) throw const ControlError('A new mode needs a name.');
    int n(String k, int? was, int def) => a[k] as int? ?? was ?? def;
    return Plan(() async {
      final id = await ref.repo.saveAutoMode(
        id: old?.id,
        groupId: g,
        name: textOf(a, 'name').isEmpty ? old!.name : textOf(a, 'name'),
        strategy: a['strategy'] as String? ?? old?.strategy ?? 'fastest',
        activeCount: n('active_count', old?.activeCount, 5),
        toleranceMs: n('tolerance_ms', old?.toleranceMs, 30),
        tolerancePct: n('tolerance_percent', old?.tolerancePct, 20),
        minStayS: n('min_stay_seconds', old?.minStayS, 60),
        intervalS: n('interval_seconds', old?.intervalS, 0),
        jitterWeight: n('jitter_weight', old?.jitterWeight, 2),
        maxSwitches: n('max_switches', old?.maxSwitches, 6),
        stickyTtlS: n('sticky_seconds', old?.stickyTtlS, 0),
        servers: servers,
        country: (a['country'] as String? ?? old?.country ?? '').toUpperCase(),
      );
      return {'id': id};
    }, ask: old != null && old.chosen ? Ask(AskKind.auto, name: shownName(old.name)) : null);
  }, properties: const {
    'group': _group,
    'mode': {..._name, 'description': 'The mode to change; without it a new one is added'},
    'name': {'type': 'string', 'minLength': 1, 'maxLength': 64},
    'strategy': {'type': 'string', 'enum': ['fastest', 'stable', 'first_alive', 'gaming', 'speed', 'round_robin', 'sticky']},
    'servers': {'type': 'array', 'items': _server, 'description': 'Only these servers of the group; [] is all'},
    'country': {'type': 'string', 'pattern': r'^([A-Za-z]{2})?$', 'description': 'Only servers of this country; "" is any'},
    'active_count': {'type': 'integer', 'minimum': 1, 'maximum': 16},
    'tolerance_ms': {'type': 'integer', 'minimum': 0, 'maximum': 5000},
    'tolerance_percent': {'type': 'integer', 'minimum': 0, 'maximum': 100},
    'min_stay_seconds': {'type': 'integer', 'minimum': 0, 'maximum': 3600},
    'interval_seconds': {'type': 'integer', 'minimum': 0, 'maximum': 86400, 'description': '0 is the strategy\'s own, else 30 or more'},
    'jitter_weight': {'type': 'integer', 'minimum': 0, 'maximum': 5},
    'max_switches': {'type': 'integer', 'minimum': 0, 'maximum': 30},
    'sticky_seconds': {'type': 'integer', 'minimum': 0, 'maximum': 86400},
  }, required: const ['group']),
  ControlAction('remove_auto_mode', 'Removes a mode of Auto the person or a program made. The person is asked.', (ref, a) async {
    final m = await _mode(ref, await ref.group(a['group']! as String), a['mode']! as String);
    return Plan(() async {
      await ref.repo.removeAutoMode(m.id);
      return 'Removed.';
    }, ask: Ask(AskKind.removeMode, name: shownName(m.name)));
  }, properties: const {'group': _group, 'mode': _name}, required: const ['group', 'mode']),
  ControlAction('test_servers', 'Measures the latency of servers and waits for the results: also ones that are not in use, without touching the connection. The connection must be on. Without arguments: every server.', (ref, a) async {
    if (a['servers'] != null && a['group'] != null) throw const ControlError('Give servers or a group, not both.');
    final rows = await ref.repo.servers();
    final all = a['group'] == null, g = all ? null : await ref.group(a['group']! as String);
    final ids = a['servers'] == null
        ? [for (final s in rows) if ((all || s.subscriptionId == g) && s.id != warpServer) s.id]
        : [for (final s in a['servers']! as List) (await ref.server(s as String)).id];
    if (ref.read(connectionProvider).phase != Phase.on) throw const ControlError('Not connected: servers are tested through the engine. Connect first.');
    if (ref.read(serversProvider).testing.isNotEmpty) throw const ControlError('Another test is running.');
    return Plan(() async {
      await ref.read(serversProvider.notifier).test(ids: ids, connect: false);
      final groups = await _groups(ref);
      return [for (final s in await ref.repo.servers()) if (ids.contains(s.id)) _serverRow(ref, s, groups)];
    });
  }, properties: const {'servers': {'type': 'array', 'items': _server, 'minItems': 1}, 'group': _group}, reads: true),

  ControlAction('list_subscriptions', 'The subscriptions with their data and days left. Their addresses carry the person\'s token and are never included.', (ref, _) async => Plan(() async {
    final servers = await ref.repo.servers();
    return [
      for (final s in await ref.repo.subscriptions())
        {
          'id': s.id,
          'name': s.name,
          'servers': servers.where((x) => x.subscriptionId == s.id).length,
          if (s.updatedAt != null) 'updated_at': s.updatedAt!.toIso8601String(),
          if (s.lastError.isNotEmpty) 'last_error': s.lastError,
          'used_bytes': ?s.usedBytes,
          'total_bytes': ?s.totalBytes,
          if (s.expiresAt != null) 'expires_at': s.expiresAt!.toIso8601String(),
          'user_agent': s.userAgent, 'max_servers': s.maxServers, 'include': s.includeFilter, 'exclude': s.excludeFilter,
          'udp_relay': s.udpRelay, 'allow_insecure': s.allowInsecure, 'tcp_fast_open': s.tcpFastOpen,
        },
    ];
  }), reads: true),
  ControlAction('add_subscription', 'Adds a subscription (an http or https address that gives servers) and downloads its servers.', (ref, a) async {
    final url = _httpAddress(a['url']! as String);
    return Plan(() async {
      final n = ref.read(serversProvider.notifier);
      final sub = await n.addSubscription(textOf(a, 'name'), url,
          userAgent: textOf(a, 'user_agent'), max: a['max_servers'] as int? ?? 0, include: textOf(a, 'include'), exclude: textOf(a, 'exclude'),
          udpRelay: textOf(a, 'udp_relay'), allowInsecure: textOf(a, 'allow_insecure'), tcpFastOpen: textOf(a, 'tcp_fast_open'));
      if (sub == null) throw ControlError(ref.read(serversProvider).message ?? 'The subscription could not be added.');
      final groups = await _groups(ref);
      return {'id': sub.id, 'name': groups[sub.id], 'servers': [for (final s in await ref.repo.servers()) if (s.subscriptionId == sub.id) s.name]};
    }, ask: a['allow_insecure'] == 'on' ? Ask(AskKind.addSubscription, name: shownName(Uri.parse(url).host), details: const ['allow_insecure: on']) : null);
  }, properties: const {'url': {'type': 'string', 'minLength': 8}, 'name': _name, ..._subscriptionOptions}, required: const ['url']),
  ControlAction('edit_subscription', 'Changes a subscription and downloads it again. The person is asked for a new address or for allow_insecure.', (ref, a) async {
    final s = await ref.subscription(a['subscription']! as String);
    final url = a['url'] == null ? null : _httpAddress(a['url']! as String);
    Value<String> text(String k) => a[k] == null ? const Value.absent() : Value(textOf(a, k));
    return Plan(() async {
      if (textOf(a, 'name').isNotEmpty) await ref.repo.renameSubscription(s.id, textOf(a, 'name'));
      await ref.repo.updateSubscription(s.id, db.SubscriptionsCompanion(
        // So that the update has a column to write when nothing else was given.
        lastError: const Value(''),
        userAgent: text('user_agent'), includeFilter: text('include'), excludeFilter: text('exclude'), udpRelay: text('udp_relay'), allowInsecure: text('allow_insecure'), tcpFastOpen: text('tcp_fast_open'),
        maxServers: a['max_servers'] == null ? const Value.absent() : Value(a['max_servers']! as int),
      ));
      if (url != null) await ref.read(secretsProvider).saveSubscriptionUrl(s.id, url);
      orThrow(await ref.read(serversProvider.notifier).updateSubscription(s.id));
      return 'Changed and updated.';
    }, ask: url != null || a['allow_insecure'] == 'on'
        ? Ask(AskKind.changeSubscription, name: shownName(s.name), details: [if (url != null) 'url: ${shownName(Uri.parse(url).host)}', if (a['allow_insecure'] == 'on') 'allow_insecure: on'])
        : null);
  }, properties: const {'subscription': _subscription, 'name': _name, 'url': {'type': 'string', 'minLength': 8}, ..._subscriptionOptions}, required: const ['subscription']),
  ControlAction('update_subscriptions', 'Downloads subscriptions again now: one, or all of them.', (ref, a) async {
    final subs = a['subscription'] == null ? await ref.repo.subscriptions() : [await ref.subscription(a['subscription']! as String)];
    return Plan(() async {
      final why = await Future.wait([for (final s in subs) ref.read(serversProvider.notifier).updateSubscription(s.id)]);
      final failed = {for (final (i, w) in why.indexed) subs[i].name: ?w};
      if (failed.length == subs.length && subs.isNotEmpty) throw ControlError(failed.entries.map((e) => '${e.key}: ${e.value}').join('\n'));
      return {'updated': subs.length - failed.length, if (failed.isNotEmpty) 'failed': failed};
    });
  }, properties: const {'subscription': _subscription}),
  ControlAction('remove_subscription', 'Removes a subscription and its servers for good. The person is asked.', (ref, a) async {
    final s = await ref.subscription(a['subscription']! as String);
    return Plan(() async {
      orThrow(await ref.read(serversProvider.notifier).removeSubscription(s.id));
      return 'Removed.';
    }, ask: Ask(AskKind.removeSubscription, name: shownName(s.name)));
  }, properties: const {'subscription': _subscription}, required: const ['subscription']),
];

const _subscriptionOptions = {
  'user_agent': {'type': 'string', 'maxLength': 256},
  'max_servers': {'type': 'integer', 'minimum': 0, 'description': '0 is all'},
  'include': {'type': 'string', 'description': 'Keep only servers whose name matches'},
  'exclude': {'type': 'string', 'description': 'Leave out servers whose name matches'},
  'udp_relay': {..._forced, 'description': 'Forced on every server; "" is the provider\'s'},
  'allow_insecure': {..._forced, 'description': 'Accept any certificate: "on" lets others read the traffic'},
  'tcp_fast_open': _forced,
};

/// [patch] over [now], as RFC 7396 has it: null removes a key, an object goes into the one there, anything else replaces.
Map<String, dynamic> mergePatch(Map<String, dynamic> now, Map<String, Object?> patch) {
  final out = {...now};
  for (final MapEntry(:key, :value) in patch.entries) {
    if (value == null) {
      out.remove(key);
    } else if (value is Map) {
      final old = out[key];
      out[key] = mergePatch(old is Map ? old.cast<String, dynamic>() : const {}, value.cast<String, Object?>());
    } else {
      out[key] = value;
    }
  }
  return out;
}
