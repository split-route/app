import 'resolver_address.dart';

/// One resolver of a list, in the text the settings keep: `type|text`, where text is [ResolverEndpoint.text]. The system's own is
/// `system|`, and the ones the network's DHCP names `dhcp|` (only a direct list has them).
class DnsEntry {
  const DnsEntry(this.type, this.text);

  /// udp, tcp, tls, https, h3, quic, [systemType] or [dhcpType].
  final String type;
  final String text;

  static const systemType = 'system';
  static const system = DnsEntry(systemType, '');
  static const dhcpType = 'dhcp';
  static const dhcp = DnsEntry(dhcpType, '');

  bool get isSystem => type == systemType;

  /// The network's own, with no address to show or send.
  bool get isNetwork => isSystem || type == dhcpType;

  /// The resolver this names, or null for the network's own or for one the service would refuse.
  ResolverEndpoint? get endpoint => isNetwork ? null : parseResolverEndpoint(text, type: type);

  String get encoded => '$type|$text';

  @override
  bool operator ==(Object other) => other is DnsEntry && other.type == type && other.text == text;

  @override
  int get hashCode => Object.hash(type, text);
}

/// The most resolvers in one list (core's `config.MaxResolvers`).
const maxDnsResolvers = 8;

/// The entries kept in [raw] (one per line), in order: what the service would refuse, and repeats, are dropped. [allowSystem] is for
/// a direct list. The text kept is canonical, so a stored entry is always one the service accepts.
List<DnsEntry> parseDnsList(String raw, {required bool allowSystem}) {
  final out = <DnsEntry>[];
  for (final line in raw.split('\n')) {
    final i = line.indexOf('|');
    if (i <= 0) continue;
    final type = line.substring(0, i), text = line.substring(i + 1);
    DnsEntry? e;
    if (type == DnsEntry.systemType || type == DnsEntry.dhcpType) {
      if (allowSystem) e = DnsEntry(type, '');
    } else {
      final ep = parseResolverEndpoint(text, type: type);
      if (ep != null) e = DnsEntry(ep.type, ep.text);
    }
    if (e != null && !out.contains(e) && out.length < maxDnsResolvers) out.add(e);
  }
  return out;
}

String encodeDnsList(Iterable<DnsEntry> entries) => entries.map((e) => e.encoded).join('\n');

/// The tunnels' list until the person chooses one: the resolvers, in the order, the service finds proxy servers by (core's
/// `config.BootstrapMembers`): plain UDP first (the fastest), then TCP for a network that drops UDP, then encrypted ones.
const defaultTunnelDns = [
  DnsEntry('udp', '1.1.1.1'),
  DnsEntry('udp', '8.8.8.8'),
  DnsEntry('tcp', '1.1.1.1'),
  DnsEntry('https', '1.1.1.1'),
  DnsEntry('https', '8.8.8.8'),
  DnsEntry('tls', '1.1.1.1'),
];

/// The resolvers the tunnels use: the list the person chose, else [defaultTunnelDns], else (a setting from before lists that was
/// changed) the single resolver the settings kept ([legacyType] and [legacyServer]; a server the service would refuse, or none, is
/// 1.1.1.1, asked the same way). The old defaults, TCP to 8.8.8.8, were never a choice: they get the new list.
List<DnsEntry> tunnelDnsEntries(String raw, {required String legacyType, required String legacyServer}) {
  final list = parseDnsList(raw, allowSystem: false);
  if (list.isNotEmpty) return list;
  if (legacyType == 'tcp' && legacyServer == '8.8.8.8') return defaultTunnelDns;
  final ep = parseResolverEndpoint(legacyServer, type: legacyType) ?? parseResolverEndpoint('1.1.1.1', type: legacyType)!;
  return [DnsEntry(ep.type, ep.text)];
}

/// The direct list until the person chooses one: the network's own resolvers (local answers for local sites), then
/// [defaultTunnelDns] for a network whose resolvers fail or are slow.
const defaultDirectDns = [DnsEntry.system, ...defaultTunnelDns];

/// The resolvers for direct names: the list the person chose, else [defaultDirectDns].
List<DnsEntry> directDnsEntries(String raw) {
  final list = parseDnsList(raw, allowSystem: true);
  return list.isEmpty ? defaultDirectDns : list;
}
