import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../store/database.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'builtin_rules.dart';
import 'dns_list.dart';
import 'fake_ip_range.dart';
import 'names.dart';
import 'resolver_address.dart';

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
    this.blockQuic = false,
    this.blockStun = false,
    this.finalAction = 'tunnel',
    this.finalServerId,
    this.stats = true,
    this.tlsFingerprint = '',
    this.tlsFragment = false,
    this.tlsRecordFragment = false,
    this.dnsType = '',
    this.dnsServer = '',
    this.dnsPort = 0,
    this.dnsPath = '',
    this.dnsFallback = const [],
    this.dnsDirect = const [],
    this.fakeIp = false,
    this.fakeIpRange = '',
    this.preferServerDns = true,
    this.tunStack = '',
    this.tunMtu = 0,
    this.killSwitch = false,
    this.killSwitchLan = false,
    this.proxyPort = 0,
    this.proxyLan = false,
    this.proxyUser = '',
    this.proxyPass = '',
    this.secrets = const {},
    this.retry = const {},
    this.loadAll = false,
    this.suspended = false,
    this.serviceRev,
    this.appsOutsideVpn = false,
    this.auto,
    this.testUrl = '',
    this.testTimeoutSec = 0,
    this.listText = _noText,
    this.listData = _noData,
    this.listSets = _noSets,
  });

  final bool vpn;

  /// Auto select on one group (null: off). Ignored in proxy mode (the service refuses both).
  final AutoPlan? auto;

  /// How the service measures the default server by itself; the test settings. Empty method is a request through the server.
  final String testUrl;
  final int testTimeoutSec;
  final List<Server> servers;
  final List<Rule> rules;
  final bool listsOn;
  final String? selectedId;
  final bool blockQuic, blockStun, stats, tlsFragment, tlsRecordFragment;

  /// The profile's default route: where traffic no rule matches goes (direct, block, or tunnel: [finalServerId], or the active one).
  final String finalAction;
  final String? finalServerId;
  final String tlsFingerprint,
      dnsType,
      dnsServer,
      dnsPath,
      fakeIpRange,
      tunStack;
  /// The resolvers after the first one the tunnels use ([dnsType] and the rest), asked in turn; and the ones for direct names (empty:
  /// the service's default, the system's own). Sent from [dnsListsRev] on.
  final List<DnsEntry> dnsFallback, dnsDirect;
  final bool preferServerDns, fakeIp;
  final int tunMtu, dnsPort;
  final bool killSwitch, killSwitchLan;

  /// Proxy mode: a port (not 0) runs the local proxy in place of the tun. The login goes with it, or none (a loopback proxy only).
  final int proxyPort;
  final bool proxyLan;
  final String proxyUser, proxyPass;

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

  /// Android: the apps rule's apps are left out of the VPN (`exclude_apps`) instead of being a rule; elsewhere they are a rule that
  /// matches the applications.
  final bool appsOutsideVpn;

  /// A rule's downloaded or imported text, and an imported rule-set's bytes; null when there is none yet.
  final String? Function(Rule) listText;
  final Uint8List? Function(Rule) listData;

  /// A custom rule's downloaded rule-sets, in the order of its addresses; null when there are none yet.
  final List<Uint8List>? Function(Rule) listSets;
}

String? _noText(Rule _) => null;
Uint8List? _noData(Rule _) => null;
List<Uint8List>? _noSets(Rule _) => null;

/// The service revision from which lists apply in the order sent and route the LAN themselves (`Snapshot.ordered`). An older one applies
/// block, direct, then tunnel lists, and keeps the LAN direct: it is sent the lists in that order.
const orderedRev = 38;

class BuiltSnapshot {
  const BuiltSnapshot(this.snapshot, this.problems);
  final pb.Snapshot snapshot;

  /// Servers that were left out, and why (shown on the server, never silent).
  final Map<String, String> problems;
}

/// The API revision that has chains and ShadowTLS (`tunnels[].via`, the `shadowtls` options object). An older service ignores
/// the route and would connect straight out, so such a server is never sent to it.
const chainRev = 25;

/// The service revision from which the tunnels' resolvers and the direct ones are lists (`dns.fallback`, `dns.direct`). An older service
/// has one resolver for the tunnels and asks the system's resolver for direct names.
const dnsListsRev = 37;

/// The service revision from which a resolver may be a name, with its own port and DoH path.
const dnsEndpointRev = 28;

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
    if ((i.serviceRev ?? 0) < chainRev && (s.viaServerId != null || _shadowTls(s))) {
      problems[s.id] = 'This server needs a newer service. Update it from Settings > Advanced.';
      continue;
    }
    final spec = pb.TunnelSpec(
      id: s.id,
      name: capName(s.name),
      protocol: s.protocol,
      needsAuth: s.needsAuth,
    );
    if (s.viaServerId != null) spec.via = s.viaServerId!;
    final secret = i.secrets[s.id];
    if (s.protocol == 'openvpn') {
      if (!i.preferServerDns) spec.noServerDns = true;
      try {
        spec.profile = s.remoteOverride.isEmpty
            ? s.options
            : overrideRemote(s.options, s.remoteOverride);
      } on FormatException catch (e) {
        problems[s.id] = "The server override isn't valid: ${e.message}";
        continue;
      }
      if (secret != null) {
        if (s.needsAuth && secret.hasSignIn) {
          spec
            ..username = secret.username
            ..password = secret.password;
        }
        if (s.keyEncrypted && secret.keyPassword.isNotEmpty) {
          spec.keyPassword = secret.keyPassword;
        }
      }
    } else {
      try {
        jsonDecode(s.options);
      } catch (_) {
        problems[s.id] =
            'The saved options of this server are not valid. Import it again.';
        continue;
      }
      spec.options = utf8.encode(s.options);
      // OpenConnect: the options hold no sign-in; the service adds it in memory for the one login.
      if (s.protocol == 'openconnect' &&
          s.needsAuth &&
          secret != null &&
          secret.hasSignIn) {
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

  // A rule or the default route names a server by its stored name even when that server was left out: the service then
  // finds no such tunnel and blocks it. An empty name would mean "the selected server", sending its traffic somewhere else.
  final names = {for (final s in i.servers) s.id: capName(s.name)};
  final sent = {for (final s in kept) s.id};
  final selected = i.selectedId != null && sent.contains(i.selectedId)
      ? i.selectedId!
      : '';

  final lists = <pb.ListSpec>[];
  final excludeApps = <String>[];
  final ordered = (i.serviceRev ?? 0) >= orderedRev;
  for (final r in i.rules) {
    // A rule turned off isn't sent: the service never sees it. Block IPv6 is no list (see blockIpv6 below).
    if (!r.enabled || r.builtin == BuiltinRule.ipv6.name) continue;
    if (r.builtin == BuiltinRule.apps.name && i.appsOutsideVpn) {
      if (i.listsOn) excludeApps.addAll(appsOf(r.spec)); // routing off: everything goes through the VPN, these apps too
      continue;
    }
    final l = pb.ListSpec(name: capName(r.name), action: r.action);
    if (r.action == 'tunnel' && r.serverId != null) {
      l.tunnel = names[r.serverId] ?? '';
    }
    // A built-in rule is a custom one: its fields are the app's, or it is its rule-sets alone.
    final builtin = BuiltinRule.of(r.builtin);
    final source = builtin != null ? 'custom' : r.source;
    switch (source) {
      case 'ruleset':
        final data = i.listData(r);
        if (data == null) continue;
        l
          ..format = 'ruleset'
          ..data = data;
      case 'custom':
        final json = builtin?.spec ?? (r.spec == null ? (builtin != null ? const <String, dynamic>{} : null) : jsonDecode(r.spec!) as Map<String, dynamic>);
        final spec = json == null ? null : ruleSpecFromJson(json);
        // Its addresses' rule-sets: an older service would drop them and match the other fields alone, so it is not sent the rule. Not
        // downloaded yet, the other fields alone still match a part of what the rule does, unless they must all match (and) or the
        // rule is inverted: then the rule waits for them.
        if ((r.url ?? '').trim().isNotEmpty && spec != null) {
          final sets = i.listSets(r);
          if (!ordered || (sets == null && (spec.mode == 'and' || spec.invert))) continue;
          spec.ruleSets.addAll(sets ?? const []);
        }
        if (spec == null || _emptySpec(spec)) {
          continue; // a rule with no values yet applies nothing
        }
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
  if (!ordered) {
    // What an older service does anyway, so what it reports matches what it applies; each kind keeps the person's order.
    const tier = {'block': 0, 'direct': 1};
    final indexed = lists.indexed.toList()..sort((a, b) => (tier[a.$2.action] ?? 2) != (tier[b.$2.action] ?? 2) ? (tier[a.$2.action] ?? 2) - (tier[b.$2.action] ?? 2) : a.$1 - b.$1);
    lists
      ..clear()
      ..addAll([for (final (_, l) in indexed) l]);
  }

  final snap = pb.Snapshot(
    vpn: i.vpn && !i.suspended,
    listsOn: i.listsOn,
    selected: selected,
    blockQuic: i.blockQuic,
    blockStun: i.blockStun,
    blockIpv6: i.rules.any((r) => r.builtin == BuiltinRule.ipv6.name && r.enabled),
    ordered: ordered,
    excludeApps: excludeApps,
    final_4: pb.FinalSpec(action: i.finalAction, tunnel: i.finalAction == 'tunnel' && i.finalServerId != null ? names[i.finalServerId] ?? '' : ''),
    stats: i.stats,
    tlsFingerprint: i.tlsFingerprint,
    tlsFragment: i.tlsFragment,
    tlsRecordFragment: i.tlsRecordFragment,
    // The kill switch guards the tun; the service refuses it with the proxy.
    killSwitch: i.killSwitch && i.proxyPort == 0,
    killSwitchLan: i.killSwitchLan && i.proxyPort == 0,
    retry: i.retry,
    loadAll: i.loadAll,
    tunnels: tunnels,
    lists: lists,
  );
  // The service accepts one spelling of each default: '' (never 'udp', 'system' or 'auto'), so the settings' own words are mapped.
  final dnsType = i.dnsType == 'udp' ? '' : i.dnsType;
  // The default range is sent as empty: the service has one spelling of each default.
  final fakeRange = i.fakeIpRange == defaultFakeIpRange ? '' : i.fakeIpRange;
  // An older service refuses the whole snapshot for a name, a port or a path, so it is sent the default resolver instead.
  final oldService = (i.serviceRev ?? 0) < dnsEndpointRev && (i.dnsPort != 0 || i.dnsPath.isNotEmpty || (i.dnsServer.isNotEmpty && canonicalResolver(i.dnsServer) == null));
  final dnsServer = oldService ? '' : i.dnsServer;
  // The lists need a service that has them; an older one is sent the first resolver alone.
  final dnsLists = (i.serviceRev ?? 0) >= dnsListsRev;
  final fallback = dnsLists ? [for (final e in i.dnsFallback) ?_resolver(e)] : const <pb.DnsResolver>[];
  // The default, the system's own, is sent as nothing: the service has one spelling of each default.
  final direct = dnsLists && !(i.dnsDirect.length == 1 && i.dnsDirect.first.isSystem) ? [for (final e in i.dnsDirect) ?_resolver(e)] : const <pb.DnsResolver>[];
  if (dnsType.isNotEmpty || dnsServer.isNotEmpty || i.fakeIp || fallback.isNotEmpty || direct.isNotEmpty) {
    snap.dns = pb.DnsSpec(type: dnsType, server: dnsServer, port: oldService ? 0 : i.dnsPort, path: oldService ? '' : i.dnsPath, fakeIp: i.fakeIp, fakeIpRange: i.fakeIp ? fakeRange : '', fallback: fallback, direct: direct);
  }
  snap.latency = pb.LatencySpec(
    url: i.testUrl,
    timeoutMs: i.testTimeoutSec * 1000,
  );
  final plan = i.auto;
  if (plan != null && i.proxyPort == 0 && i.vpn) {
    final spec = plan.spec([for (final s in kept) s], url: i.testUrl, timeoutSec: i.testTimeoutSec);
    if (spec != null) snap.auto = spec;
  }
  if (i.proxyPort != 0) {
    snap.proxy = pb.ProxySpec(port: i.proxyPort, lan: i.proxyLan, user: i.proxyUser, pass: i.proxyPass);
  }
  final stack = i.tunStack == 'system' ? '' : i.tunStack;
  if (stack.isNotEmpty || i.tunMtu != 0) {
    snap.tun = pb.TunSpec(stack: stack, mtu: i.tunMtu);
  }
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
    s.ipVersion == 0 &&
    s.ruleSets.isEmpty;

/// A custom rule is stored as sing-box's field names (the core's `RuleSpec` JSON); the wire has the same names.
pb.RuleSpec ruleSpecFromJson(Map<String, dynamic> j) {
  List<String> strs(String k) => [
    for (final v in (j[k] as List? ?? const [])) '$v',
  ];
  return pb.RuleSpec(
    mode: j['mode'] as String? ?? '',
    invert: j['invert'] as bool? ?? false,
    domain: strs('domain'),
    domainSuffix: strs('domain_suffix'),
    domainKeyword: strs('domain_keyword'),
    domainRegex: strs('domain_regex'),
    ipCidr: strs('ip_cidr'),
    port: [
      for (final v in (j['port'] as List? ?? const [])) (v as num).toInt(),
    ],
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
/// file and its stored hash never change. The first remote's port and protocol are kept when none is given. A value that is
/// not a host name or address, or has a port outside 1-65535, throws a [FormatException]: the text goes into a profile the
/// service runs, so nothing but a host and a port may pass.
String overrideRemote(String profile, String override) {
  var host = override.trim(), port = '';
  final v6 = RegExp(r'^\[([0-9A-Fa-f:.]+)\](?::(\d+))?$').firstMatch(host);
  if (v6 != null) {
    host = v6.group(1)!;
    port = v6.group(2) ?? '';
    if (InternetAddress.tryParse(host)?.type != InternetAddressType.IPv6) {
      throw const FormatException('not an IPv6 address');
    }
  } else {
    final parts = host.split(':');
    if (parts.length > 2) {
      throw const FormatException('an IPv6 address needs brackets');
    }
    if (parts.length == 2) {
      host = parts[0];
      port = parts[1];
    }
    if (!RegExp(r'^[A-Za-z0-9]([A-Za-z0-9.-]{0,251}[A-Za-z0-9])?$')
        .hasMatch(host)) {
      throw const FormatException('not a host name or address');
    }
  }
  if (port.isNotEmpty) {
    final n = int.tryParse(port);
    if (!RegExp(r'^\d{1,5}$').hasMatch(port) || n == null || n < 1 || n > 65535) {
      throw const FormatException('the port must be 1 to 65535');
    }
  }
  final remote = RegExp(r'^\s*remote\s+(\S+)(?:\s+(\d+))?(?:\s+(\S+))?');
  var done = false;
  final out = <String>[];
  for (final line in profile.split('\n')) {
    final m = remote.firstMatch(line);
    if (m == null) {
      out.add(line);
      continue;
    }
    if (done) continue; // every remote line is replaced by the one
    done = true;
    out.add(
      'remote $host ${port.isNotEmpty ? port : (m.group(2) ?? '1194')}${m.group(3) != null ? ' ${m.group(3)}' : ''}',
    );
  }
  if (!done) throw const FormatException('the profile has no remote line');
  return out.join('\n');
}

/// Auto select for one group: the mode's strategy and numbers, and the group (a subscription id, null for the servers with none) it
/// works on. The members are worked out with the servers that are sent, so one left out is never a member.
class AutoPlan {
  const AutoPlan({
    required this.groupId,
    required this.strategy,
    this.subset = const {},
    this.hasSubset = false,
    this.activeCount = 0,
    this.toleranceMs = 0,
    this.tolerancePct = 0,
    this.minStayS = 0,
    this.intervalS = 0,
    this.jitterWeight = 0,
    this.maxSwitches = 0,
    this.stickyTtlS = 0,
  });
  final String? groupId;
  final String strategy;
  final bool hasSubset;
  final Set<String> subset;
  final int activeCount, toleranceMs, tolerancePct, minStayS, intervalS, jitterWeight, maxSwitches, stickyTtlS;

  /// The service wants at least two members; fewer is no Auto (null).
  pb.AutoSpec? spec(List<Server> sent, {required String url, required int timeoutSec}) {
    final members = [for (final s in autoMembers(sent, groupId)) if (!hasSubset || subset.contains(s.id)) s.id];
    if (members.length < 2) return null;
    return pb.AutoSpec(
      strategy: strategy,
      members: members,
      activeCount: activeCount,
      toleranceMs: toleranceMs,
      tolerancePct: tolerancePct,
      minStaySec: minStayS,
      intervalSec: intervalS == 0 ? autoDefaultIntervalS(strategy) : intervalS,
      jitterWeight: jitterWeight,
      maxSwitches: maxSwitches,
      stickyTtlSec: strategy == 'sticky' && stickyTtlS == 0 ? autoDefaultStickyTtlS : stickyTtlS,
      url: url,
      timeoutSec: timeoutSec,
    );
  }
}

/// What a mode runs with while its full-test interval or sticky time is left at the default (stored as 0): the app owns the numbers
/// and sends the service a concrete one.
int autoDefaultIntervalS(String strategy) => strategy == 'gaming' ? 60 : 300;
const autoDefaultStickyTtlS = 600;

/// The servers of a group Auto can move between: not a session protocol (OpenVPN, OpenConnect sign in and hold one connection).
List<Server> autoMembers(Iterable<Server> servers, String? groupId) => [
      for (final s in servers)
        if (s.subscriptionId == groupId && s.protocol != 'openvpn' && s.protocol != 'openconnect') s,
    ];

/// A group shows an Auto row from this many usable servers.
const autoMinServers = 3;

/// A list entry as the service's resolver; null for one it would refuse.
pb.DnsResolver? _resolver(DnsEntry e) {
  if (e.isSystem) return pb.DnsResolver(type: DnsEntry.systemType);
  final ep = e.endpoint;
  if (ep == null) return null;
  return pb.DnsResolver(type: ep.type == 'udp' ? '' : ep.type, server: ep.host, port: ep.port, path: ep.path);
}
