import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/builtin_rules.dart';
import '../domain/releases.dart';
import '../domain/snapshot_builder.dart' show ruleSpecFromJson;
import '../models/models.dart' show RuleAction;
import '../state/app_state.dart';
import '../state/prefs.dart';
import '../state/services.dart';
import '../store/database.dart' as db;
import 'action.dart';
import 'lookup.dart';

const _name = {'type': 'string', 'minLength': 1, 'maxLength': 256};
const _profile = {..._name, 'description': 'A routing profile, by id or name'};
const _rule = {..._name, 'description': 'A rule of the profile in use, by id or name'};
const _action = {'type': 'string', 'enum': ['direct', 'block', 'tunnel'], 'description': 'direct: past the VPN; tunnel: through a server; block: refused'};
const _server = {..._name, 'description': 'With tunnel: the server, by id or name; without it, the server in use'};
const _position = {'type': 'integer', 'minimum': 1, 'description': 'Its place: rules are asked in order, 1 is first'};
const _texts = {'type': 'array', 'items': {'type': 'string', 'minLength': 1}};
const _match = {
  'type': 'object',
  'additionalProperties': false,
  'minProperties': 1,
  'description': 'What a custom rule matches, in sing-box\'s fields. domain is the exact name; domain_suffix is a site with everything under it.',
  'properties': {
    'domain': _texts, 'domain_suffix': _texts, 'domain_keyword': _texts, 'domain_regex': _texts, 'ip_cidr': _texts,
    'port': {'type': 'array', 'items': {'type': 'integer', 'minimum': 1, 'maximum': 65535}}, 'port_range': _texts,
    'applications': {..._texts, 'description': 'Paths of app bundles, such as /Applications/Safari.app'},
    'process_name': _texts, 'process_path': _texts, 'process_path_regex': _texts,
    'network': {..._texts, 'description': 'tcp, udp or icmp'}, 'protocol': {..._texts, 'description': 'tls, http, quic, dns, bittorrent, ...'}, 'client': _texts,
    'ip_version': {'type': 'integer', 'enum': [4, 6]},
    'network_type': {..._texts, 'description': 'wifi, cellular, ethernet or other'}, 'wifi_ssid': _texts, 'wifi_bssid': _texts, 'gateway_mac_address': _texts,
    'mode': {'type': 'string', 'enum': ['', 'and'], 'description': 'and: every field must match'},
    'invert': {'type': 'boolean', 'description': 'Matches everything else'},
  },
};

RuleAction _actionOf(Object? v) => RuleAction.values.byName(v! as String);

Future<List<Map<String, Object?>>> _rows(Ref ref) async {
  final names = {for (final s in await ref.repo.servers()) s.id: s.name};
  final state = {for (final r in ref.read(rulesProvider).rules) r.id: r};
  return [
    for (final (i, r) in (await ref.repo.rules(ref.profileId)).indexed)
      if (r.builtin == null || (BuiltinRule.of(r.builtin)?.offered ?? false))
        {
          'position': i + 1,
          'id': r.id,
          'name': r.name,
          'action': r.action,
          if (r.action == 'tunnel') 'server': names[r.serverId] ?? '(the one in use)',
          'on': r.enabled,
          'kind': switch (r.source) { 'release' => 'ready_made', 'import' => 'url', 'file' || 'ruleset' => 'file', 'builtin' => 'built_in', _ => 'custom' },
          'entries': r.entryCount,
          if (state[r.id]?.progress != null) 'downloading': true,
          if (r.lastError.isNotEmpty) 'problem': r.lastError,
          if (r.builtin == BuiltinRule.country.name && r.url != null) 'country': countryOf(r.url!),
          if (r.builtin == BuiltinRule.apps.name) 'apps': appsOf(r.spec),
        },
  ];
}

Future<Map<String, Object?>> _row(Ref ref, String id) async => (await _rows(ref)).firstWhere((r) => r['id'] == id);

/// Moves rule [id] to [position], counted as list_rules shows them.
Future<void> _place(Ref ref, String id, int position) async {
  final ids = [for (final r in await ref.repo.rules(ref.profileId)) r.id]..remove(id);
  await ref.repo.reorderRules(ref.profileId, ids..insert((position - 1).clamp(0, ids.length), id));
}

/// The server of a route: null is the one in use. Refuses one that is not for this action.
Future<db.Server?> _via(Ref ref, Args a, String action) async {
  if (a['server'] == null || a['server'] == '') return null;
  if (action != 'tunnel') throw const ControlError('Only the action "tunnel" has a server.');
  final s = await ref.server(a['server']! as String);
  ref.needsWarp(s.id);
  return s;
}

String _route(String action, String? server) => server == null ? action : '$action (${shownName(server)})';

List<String> _matchLines(Map<String, Object?> spec) => [
  for (final MapEntry(:key, :value) in spec.entries)
    '$key: ${shownName(value is List ? '${value.take(5).join(', ')}${value.length > 5 ? ' (+${value.length - 5})' : ''}' : '$value')}',
];

List<String> _urls(Object? v) => [
  for (final u in v as List? ?? const [])
    switch (Uri.tryParse((u as String).trim())) {
      final x? when (x.scheme == 'https' || x.scheme == 'http') && x.host.isNotEmpty && !u.trim().contains(RegExp(r'\s')) => u.trim(),
      _ => throw ControlError('"$u" is not an http or https address.'),
    },
];

Future<List<String>> _catalog(Ref ref) => releaseNames(ref.read(fetcherProvider));

final routingActions = <ControlAction>[
  ControlAction('list_profiles', 'The routing profiles: each has its own rules and default route.', (ref, _) async => Plan(() async {
    final names = {for (final s in await ref.repo.servers()) s.id: s.name};
    return [
      for (final p in await ref.repo.profiles())
        {'id': p.id, 'name': p.name, if (p.id == ref.profileId) 'in_use': true, 'default_route': p.finalAction, if (p.finalAction == 'tunnel') 'server': names[p.finalServerId] ?? '(the one in use)'},
    ];
  }), reads: true),
  ControlAction('add_profile', 'Adds a routing profile with the built-in rules, or a copy of another one ("copy_of"), and uses it from now on. The person is asked.', (ref, a) async {
    final from = a['copy_of'] == null ? null : await ref.profile(a['copy_of']! as String);
    final name = textOf(a, 'name');
    if ((await ref.repo.profiles()).any((p) => p.name.toLowerCase() == name.toLowerCase())) throw const ControlError('Another profile already has this name.');
    return Plan(() async {
      final n = ref.read(rulesProvider.notifier);
      from == null ? await n.addProfile(name) : await n.copyProfile(from.id, name);
      return {'id': ref.profileId, 'name': name};
    }, ask: Ask(AskKind.profile, name: shownName(name)));
  }, properties: const {'name': {'type': 'string', 'minLength': 1, 'maxLength': 64, 'pattern': r'\S'}, 'copy_of': _profile}, required: const ['name'], cuts: true),
  ControlAction('rename_profile', 'Renames a routing profile.', (ref, a) async {
    final p = await ref.profile(a['profile']! as String);
    return Plan(() async {
      await ref.read(rulesProvider.notifier).renameProfile(p.id, textOf(a, 'name'));
      return 'Renamed.';
    });
  }, properties: const {'profile': _profile, 'name': {'type': 'string', 'minLength': 1, 'maxLength': 64, 'pattern': r'\S'}}, required: const ['profile', 'name']),
  ControlAction('use_profile', 'Uses another routing profile. The person is asked.', (ref, a) async {
    final p = await ref.profile(a['profile']! as String);
    return Plan(() async {
      await ref.setPref(D.profile, p.id);
      return {'profile': p.name};
    }, ask: Ask(AskKind.profile, name: shownName(p.name)));
  }, properties: const {'profile': _profile}, required: const ['profile'], cuts: true),
  ControlAction('remove_profile', 'Removes a routing profile and its rules for good. The person is asked.', (ref, a) async {
    final p = await ref.profile(a['profile']! as String);
    if ((await ref.repo.profiles()).length < 2) throw const ControlError('The last profile can not be removed.');
    return Plan(() async {
      await ref.read(rulesProvider.notifier).removeProfile(p.id);
      return 'Removed.';
    }, ask: Ask(AskKind.removeProfile, name: shownName(p.name)));
  }, properties: const {'profile': _profile}, required: const ['profile']),
  ControlAction('set_default_route', 'Where traffic goes that no rule of the profile in use matches. The person is asked.', (ref, a) async {
    final action = a['action']! as String, s = await _via(ref, a, action);
    return Plan(() async {
      await ref.read(rulesProvider.notifier).setFinal(_actionOf(action), s?.id);
      return {'default_route': action, 'server': ?s?.name};
    }, ask: Ask(AskKind.defaultRoute, name: _route(action, s?.name)));
  }, properties: const {'action': _action, 'server': _server}, required: const ['action'], cuts: true),

  ControlAction('list_rules', 'The rules of the profile in use, in the order they are asked: the first that matches decides.', (ref, _) async => Plan(() => _rows(ref)), reads: true),
  ControlAction('get_rule', 'One rule with what it matches.', (ref, a) async {
    final r = await ref.rule(a['rule']! as String);
    return Plan(() async {
      final built = await ref.read(rulesProvider.notifier).builderOf(r.id);
      return {...(await _rows(ref)).firstWhere((x) => x['id'] == r.id), if (built != null) ...{'match': built.$1, if (built.$2.isNotEmpty) 'rule_set_urls': built.$2}, if (r.source == 'import' || r.source == 'release') 'source': r.url};
    });
  }, properties: const {'rule': _rule}, required: const ['rule'], reads: true),
  ControlAction('list_ready_rules', 'Ready-made lists that add_rule can add: ads, malware, countries, services and more.', (ref, _) async => Plan(() async => [
    for (final n in await _catalog(ref))
      if (describeRelease(n) case final c) {'name': n, 'title': c.title, if (c.description.isNotEmpty) 'about': c.description, 'usual_action': c.action},
  ]), reads: true),
  ControlAction('add_rule', 'Adds a rule to the profile in use from exactly one of: match (and rule_set_urls), ready, url, or text. The person is asked when it goes direct or to a server of its own. Without a position it goes with the others of its action: block, then direct, then tunnel; a match of sites, addresses or apps goes ahead of the built-in rules, anything else after them. "asked_before" in the answer names the rules of other actions that come after it: where they match the same site, the new one wins now.', (ref, a) async {
    final custom = a['match'] != null || a['rule_set_urls'] != null;
    if ([custom, a['ready'] != null, a['url'] != null, a['text'] != null].where((x) => x).length != 1) throw const ControlError('Give one of match (and rule_set_urls), ready, url or text.');
    final action = a['action']! as String, s = await _via(ref, a, action);
    final spec = (a['match'] as Map? ?? const {}).cast<String, dynamic>(), urls = _urls(a['rule_set_urls']);
    final ready = a['ready'] as String?;
    if (ready == null && textOf(a, 'name').isEmpty) throw const ControlError('The rule needs a name.');
    if (ready != null && !(await _catalog(ref)).contains(ready)) throw ControlError('There is no ready-made list "$ready"; list_ready_rules has them all.');
    final url = a['url'] == null ? '' : _urls([a['url']]).single;
    final name = ready == null ? textOf(a, 'name') : describeRelease(ready).title;
    return Plan(() async {
      final n = ref.read(rulesProvider.notifier), before = {for (final r in await ref.repo.rules(ref.profileId)) r.id};
      final to = _actionOf(action);
      orThrow(ready != null
          ? await n.addRelease(ready, action: to, serverId: s?.id)
          : url.isNotEmpty
          ? await n.addUrl(name, url, action: to, serverId: s?.id)
          : custom
          ? await n.addCustom(name, spec, urls, action: to, serverId: s?.id)
          : await n.addText(name, a['text']! as String, action: to, serverId: s?.id));
      final id = (await ref.repo.rules(ref.profileId)).firstWhere((r) => !before.contains(r.id)).id;
      if (a['position'] case final int p) await _place(ref, id, p);
      final after = (await ref.repo.rules(ref.profileId)).skipWhile((r) => r.id != id).skip(1).where((r) => r.builtin == null && r.enabled && r.action != action);
      return {...await _row(ref, id), if (after.isNotEmpty) 'asked_before': [for (final r in after.take(20)) r.name]};
    }, ask: action == 'direct' || s != null
        ? Ask(AskKind.addRule, name: shownName(name), details: [_route(action, s?.name), ..._matchLines(spec), for (final u in urls) 'rule_set: ${shownName(u)}', if (url.isNotEmpty) 'url: ${shownName(url)}', if (a['text'] != null) 'text: ${LineSplitter.split(a['text']! as String).length} lines'])
        : null);
  }, properties: const {
    'name': {'type': 'string', 'maxLength': 64},
    'action': _action,
    'server': _server,
    'position': _position,
    'match': _match,
    'rule_set_urls': {..._texts, 'description': 'sing-box rule-sets (.srs or JSON) that match too'},
    'ready': {..._name, 'description': 'The name of a list from list_ready_rules'},
    'url': {'type': 'string', 'description': 'A list of names and addresses to download and keep up to date'},
    'text': {'type': 'string', 'minLength': 1, 'description': 'Names and addresses, one a line'},
  }, required: const ['action'], cuts: true),
  ControlAction('edit_rule', 'Changes a rule of the profile in use: its name, action, server, whether it is on, or what it matches. Block IPv6 and Threat protection are turned on or off in every profile. The person is asked for anything but a name.', (ref, a) async {
    final r = await ref.rule(a['rule']! as String), b = BuiltinRule.of(r.builtin);
    final n = ref.read(rulesProvider.notifier);
    final action = a['action'] as String? ?? r.action;
    final routes = a['action'] != null || a['server'] != null;
    final s = await _via(ref, a, action);
    // A server that is not named stays; "" is the one in use.
    final serverId = a['server'] == null && a['action'] == null ? r.serverId : s?.id;
    final edits = a['match'] != null || a['rule_set_urls'] != null;
    if (b != null && (a['name'] != null || edits)) throw const ControlError('A built-in rule can not be renamed or matched differently; add a rule of your own.');
    if (b != null && b.isSetting && routes) throw const ControlError('This rule only blocks; it can be turned on or off.');
    if (edits && r.source != 'custom') throw const ControlError('Only a custom rule has a match to change.');
    if (a['country'] != null && b != BuiltinRule.country) throw const ControlError('Only the built-in country rule has a country.');
    if (a['apps'] != null && b != BuiltinRule.apps) throw const ControlError('Only the built-in apps rule has apps; use match.applications.');
    final had = edits ? await n.builderOf(r.id) : null;
    final spec = (a['match'] as Map?)?.cast<String, dynamic>() ?? had?.$1 ?? const <String, dynamic>{};
    final urls = a['rule_set_urls'] == null ? had?.$2 ?? const <String>[] : _urls(a['rule_set_urls']);
    // Checked by the service before the person is asked.
    if (edits) await ref.read(apiProvider).checkRules(ruleSpecFromJson(spec));
    final apps = (a['apps'] as List?)?.cast<String>(), country = (a['country'] as String?)?.toLowerCase(), on = a['on'] as bool?;
    final moves = routes || edits || apps != null || country != null || (on != null && on != r.enabled);
    return Plan(() async {
      if (edits) {
        orThrow(await n.editCustom(r.id, textOf(a, 'name').isEmpty ? r.name : textOf(a, 'name'), spec, urls));
      } else if (textOf(a, 'name').isNotEmpty) {
        orThrow(await n.rename(r.id, textOf(a, 'name')));
      }
      if (routes) await n.setAction(r.id, _actionOf(action), serverId: serverId);
      if (country != null) await n.setCountry(r.id, countryRuleSets(country));
      if (apps != null) await n.setApps(r.id, apps);
      if (on != null) await n.setEnabled(r.id, on);
      return _row(ref, r.id);
    }, ask: moves
        ? Ask(AskKind.changeRule, name: shownName(r.name), details: [
            if (routes) _route(action, s?.name),
            if (on != null) on ? 'on' : 'off',
            if (a['match'] != null) ..._matchLines(spec),
            if (a['rule_set_urls'] != null) for (final u in urls) 'rule_set: ${shownName(u)}',
            if (country != null) 'country: $country',
            if (apps != null) 'apps: ${shownName(apps.join(', '))}',
          ])
        : null);
  }, properties: const {
    'rule': _rule,
    'name': {'type': 'string', 'minLength': 1, 'maxLength': 64},
    'action': _action,
    'server': {'type': 'string', 'maxLength': 256, 'description': 'With tunnel: the server, by id or name; "" for the server in use'},
    'on': {'type': 'boolean'},
    'match': _match,
    'rule_set_urls': _texts,
    'country': {'type': 'string', 'pattern': r'^[A-Za-z]{2}$', 'description': 'The built-in country rule: a two-letter code'},
    'apps': {..._texts, 'description': 'The built-in apps rule: paths of app bundles'},
  }, required: const ['rule'], cuts: true),
  ControlAction('move_rule', 'Moves a rule of the profile in use to another place in the order. The person is asked.', (ref, a) async {
    final r = await ref.rule(a['rule']! as String), p = a['position']! as int;
    if (r.builtin == BuiltinRule.ipv6.name) throw const ControlError('This rule is always first.');
    return Plan(() async {
      await _place(ref, r.id, p);
      return _row(ref, r.id);
    }, ask: Ask(AskKind.changeRule, name: shownName(r.name), details: ['position: $p']));
  }, properties: const {'rule': _rule, 'position': _position}, required: const ['rule', 'position'], cuts: true),
  ControlAction('remove_rule', 'Removes a rule for good. The person is asked. A built-in one can only be turned off.', (ref, a) async {
    final r = await ref.rule(a['rule']! as String);
    if (r.builtin != null) throw const ControlError('A built-in rule can not be removed; turn it off with edit_rule.');
    return Plan(() async {
      await ref.read(rulesProvider.notifier).remove(r.id);
      return 'Removed.';
    }, ask: Ask(AskKind.removeRule, name: shownName(r.name)));
  }, properties: const {'rule': _rule}, required: const ['rule']),
  ControlAction('update_rule', 'Downloads a rule\'s list again now and waits for it.', (ref, a) async {
    final r = await ref.rule(a['rule']! as String);
    if (r.url == null && BuiltinRule.of(r.builtin)?.ruleSets == null) throw const ControlError('This rule downloads nothing.');
    return Plan(() async {
      if (!await ref.read(rulesProvider.notifier).download(r.id)) {
        throw ControlError((await ref.rule(r.id)).lastError.isEmpty ? 'It could not be downloaded.' : (await ref.rule(r.id)).lastError);
      }
      return _row(ref, r.id);
    });
  }, properties: const {'rule': _rule}, required: const ['rule']),
  ControlAction('test_route', 'Which rule decides for a site or an address, and where it goes. Good to check a change.', (ref, a) async => Plan(() async {
    final r = await ref.read(apiProvider).routeTest(textOf(a, 'target'));
    final names = {for (final s in await ref.repo.servers()) s.id: s.name};
    return {
      'decided_by': r.kind, if (r.list.isNotEmpty) 'rule': r.list, 'action': r.action,
      if (r.tunnel.isNotEmpty) 'server': names[r.tunnel] ?? r.tunnel,
      if (r.address.isNotEmpty) 'address': r.address, if (r.unresolved.isNotEmpty) 'not_looked_up': r.unresolved, if (r.notes.isNotEmpty) 'notes': [...r.notes],
    };
  }), properties: const {'target': {'type': 'string', 'minLength': 1, 'maxLength': 2048, 'description': 'A name, an address or a web address'}}, required: const ['target'], reads: true),
];
