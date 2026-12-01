import 'dart:convert';
import 'dart:typed_data';

import '../store/database.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;

/// Credentials the app holds for a server, by server id: this session's or the saved ones. Never stored by the service.
class Secret {
  const Secret({this.username = '', this.password = '', this.keyPassword = ''});
  final String username, password, keyPassword;
  bool get hasSignIn => username.isNotEmpty || password.isNotEmpty;
}

/// Everything a snapshot is built from. The builder is a pure function of this: the same input gives the same snapshot.
class SnapshotInput {
  const SnapshotInput({
    required this.vpn,
    required this.servers,
    required this.rules,
    this.listsOn = true,
    this.selectedId,
    this.finalAction = 'tunnel',
    this.finalServerId,
    this.blockQuic = false,
    this.blockStun = false,
    this.blockIpv6 = true,
    this.stats = true,
    this.tlsFingerprint = '',
    this.bootstrap = '',
    this.dnsType = '',
    this.dnsServer = '',
    this.tunStack = '',
    this.tunMtu = 0,
    this.killSwitch = false,
    this.killSwitchLan = false,
    this.secrets = const {},
    this.retry = const {},
    this.loadAll = false,
    this.suspended = false,
    this.serviceRev,
    this.listText = _noText,
    this.listData = _noData,
  });

  final bool vpn;
  final List<Server> servers;
  final List<Rule> rules;
  final bool listsOn;
  final String? selectedId;
  final String finalAction;
  final String? finalServerId;
  final bool blockQuic, blockStun, blockIpv6, stats;
  final String tlsFingerprint, bootstrap, dnsType, dnsServer, tunStack;
  final int tunMtu;
  final bool killSwitch, killSwitchLan;
  final Map<String, Secret> secrets;

  /// Server ids (or `*`) the user asked to try again. A failed server is never retried without it: retrying bad credentials
  /// locks accounts.
  final Set<String> retry;

  /// The connectivity test's: the service loads every server, OpenVPN ones too.
  final bool loadAll;

  /// The Mac sleeps with "disconnect on sleep": the snapshot says off, the saved switch is untouched.
  final bool suspended;

  /// The service's API revision; null when it hasn't answered yet.
  final int? serviceRev;

  /// A rule's downloaded or imported text, and an imported rule-set's bytes; null when there is none yet.
  final String? Function(Rule) listText;
  final Uint8List? Function(Rule) listData;
}

String? _noText(Rule _) => null;
Uint8List? _noData(Rule _) => null;

class BuiltSnapshot {
  const BuiltSnapshot(this.snapshot, this.problems);
  final pb.Snapshot snapshot;

  /// Servers that were left out, and why (shown on the server, never silent).
  final Map<String, String> problems;
}

/// The API revision that has chains and ShadowTLS (`tunnels[].via`, the `shadowtls` options object). An older service ignores
/// the route and would connect straight out, so such a server is never sent to it.
const chainRev = 25;

bool _shadowTls(Server s) {
  try {
    final o = jsonDecode(s.options);
    return o is Map && o.containsKey('shadowtls');
  } catch (_) {
    return false;
  }
}

BuiltSnapshot buildSnapshot(SnapshotInput i) {
  final problems = <String, String>{};
  final tunnels = <pb.TunnelSpec>[];
  final kept = <Server>[];

  for (final s in i.servers) {
    if ((i.serviceRev ?? 0) < chainRev && (s.via != null || _shadowTls(s))) {
      problems[s.id] = 'This server needs a newer service. Update it from Settings > Advanced.';
      continue;
    }
    final spec = pb.TunnelSpec(id: s.id, name: s.name, protocol: s.protocol, needsAuth: s.needsAuth);
    if (s.via != null) spec.via = s.via!;
    final secret = i.secrets[s.id];
    if (s.protocol == 'openvpn') {
      spec.profile = s.serverOverride.isEmpty ? s.options : overrideRemote(s.options, s.serverOverride);
      if (secret != null) {
        if (s.needsAuth && secret.hasSignIn) {
          spec
            ..username = secret.username
            ..password = secret.password;
        }
        if (s.keyEncrypted && secret.keyPassword.isNotEmpty) spec.keyPassword = secret.keyPassword;
      }
    } else {
      try {
        jsonDecode(s.options);
      } catch (_) {
        problems[s.id] = 'The saved options of this server are not valid. Import it again.';
        continue;
      }
      spec.options = utf8.encode(s.options);
      // OpenConnect: the options hold no sign-in; the service adds it in memory for the one login.
      if (s.protocol == 'openconnect' && s.needsAuth && secret != null && secret.hasSignIn) {
        spec
          ..username = secret.username
          ..password = secret.password;
      }
    }
    tunnels.add(spec);
    kept.add(s);
  }

  // What goes through a server that was left out is left out too: a server never falls back to connecting directly.
  for (var again = true; again;) {
    again = false;
    final have = {for (final t in tunnels) t.id};
    for (final t in [...tunnels]) {
      if (t.via.isNotEmpty && !have.contains(t.via)) {
        problems[t.id] = "It goes through a server that can't be used, so it is left out too.";
        tunnels.removeWhere((x) => x.id == t.id);
        kept.removeWhere((x) => x.id == t.id);
        again = true;
      }
    }
  }

  final names = {for (final s in kept) s.id: s.name};
  final selected = i.selectedId != null && names.containsKey(i.selectedId) ? i.selectedId! : '';

  final lists = <pb.ListSpec>[];
  for (final r in i.rules) {
    if (r.action == 'none') continue; // a rule with no action isn't sent: the service never sees it
    final l = pb.ListSpec(name: r.name, action: r.action);
    if (r.action == 'tunnel' && r.serverId != null) l.tunnel = names[r.serverId] ?? '';
    switch (r.source) {
      case 'ruleset':
        final data = i.listData(r);
        if (data == null) continue;
        l
          ..format = 'ruleset'
          ..data = data;
      case 'custom':
        final spec = r.builder == null ? null : ruleSpecFromJson(jsonDecode(r.builder!) as Map<String, dynamic>);
        if (spec == null || _emptySpec(spec)) continue; // a rule with no values yet applies nothing
        l
          ..format = 'rules'
          ..rules = spec;
      case 'import' || 'file':
        l
          ..format = 'import'
          ..text = i.listText(r) ?? '';
      default: // release: not downloaded yet is sent empty, so the lists that are downloaded still apply
        l
          ..format = 'release'
          ..text = i.listText(r) ?? '';
    }
    lists.add(l);
  }

  // Nothing is sent for the default (the selected server): an older snapshot shape stays valid.
  pb.FinalSpec? finalSpec;
  if (!(i.finalAction == 'tunnel' && i.finalServerId == null)) {
    finalSpec = pb.FinalSpec(action: i.finalAction, tunnel: i.finalServerId == null ? '' : (names[i.finalServerId] ?? ''));
  }

  final snap = pb.Snapshot(
    vpn: i.vpn && !i.suspended,
    listsOn: i.listsOn,
    selected: selected,
    blockQuic: i.blockQuic,
    blockStun: i.blockStun,
    blockIpv6: i.blockIpv6,
    stats: i.stats,
    tlsFingerprint: i.tlsFingerprint,
    bootstrap: i.bootstrap,
    killSwitch: i.killSwitch,
    killSwitchLan: i.killSwitchLan,
    retry: i.retry,
    loadAll: i.loadAll,
    tunnels: tunnels,
    lists: lists,
  );
  if (finalSpec != null) snap.final_4 = finalSpec;
  if (i.dnsType.isNotEmpty || i.dnsServer.isNotEmpty) snap.dns = pb.DnsSpec(type: i.dnsType, server: i.dnsServer);
  if (i.tunStack.isNotEmpty || i.tunMtu != 0) snap.tun = pb.TunSpec(stack: i.tunStack, mtu: i.tunMtu);
  return BuiltSnapshot(snap, problems);
}

bool _emptySpec(pb.RuleSpec s) =>
    s.domain.isEmpty &&
    s.domainSuffix.isEmpty &&
    s.domainKeyword.isEmpty &&
    s.domainRegex.isEmpty &&
    s.ipCidr.isEmpty &&
    s.port.isEmpty &&
    s.portRange.isEmpty &&
    s.processName.isEmpty &&
    s.processPath.isEmpty &&
    s.processPathRegex.isEmpty &&
    s.applications.isEmpty &&
    s.network.isEmpty &&
    s.protocol.isEmpty &&
    s.client.isEmpty &&
    s.ipVersion == 0;

/// A custom rule is stored as sing-box's field names (the core's `RuleSpec` JSON); the wire has the same names.
pb.RuleSpec ruleSpecFromJson(Map<String, dynamic> j) {
  List<String> strs(String k) => [for (final v in (j[k] as List? ?? const [])) '$v'];
  return pb.RuleSpec(
    mode: j['mode'] as String? ?? '',
    invert: j['invert'] as bool? ?? false,
    domain: strs('domain'),
    domainSuffix: strs('domain_suffix'),
    domainKeyword: strs('domain_keyword'),
    domainRegex: strs('domain_regex'),
    ipCidr: strs('ip_cidr'),
    port: [for (final v in (j['port'] as List? ?? const [])) (v as num).toInt()],
    portRange: strs('port_range'),
    processName: strs('process_name'),
    processPath: strs('process_path'),
    processPathRegex: strs('process_path_regex'),
    applications: strs('applications'),
    network: strs('network'),
    protocol: strs('protocol'),
    client: strs('client'),
    ipVersion: (j['ip_version'] as num?)?.toInt() ?? 0,
  );
}

/// An OpenVPN server override ("host", "host:port" or "[v6]:port") replaces every `remote` line of the profile; the profile
/// file and its stored hash never change. The first remote's port and protocol are kept when none is given.
String overrideRemote(String profile, String override) {
  final lines = profile.split('\n');
  final remote = RegExp(r'^\s*remote\s+(\S+)(?:\s+(\d+))?(?:\s+(\S+))?', multiLine: false);
  String host = override, port = '';
  final v6 = RegExp(r'^\[(.+)\](?::(\d+))?$').firstMatch(override);
  if (v6 != null) {
    host = v6.group(1)!;
    port = v6.group(2) ?? '';
  } else if (override.split(':').length == 2) {
    final parts = override.split(':');
    host = parts[0];
    port = parts[1];
  }
  var done = false;
  final out = <String>[];
  for (final line in lines) {
    final m = remote.firstMatch(line);
    if (m == null) {
      out.add(line);
      continue;
    }
    if (done) continue; // every remote line is replaced by the one
    done = true;
    out.add('remote $host ${port.isNotEmpty ? port : (m.group(2) ?? '1194')}${m.group(3) != null ? ' ${m.group(3)}' : ''}');
  }
  return out.join('\n');
}
