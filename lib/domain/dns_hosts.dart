import 'dart:io' show InternetAddress, InternetAddressType;

/// Names the person gives addresses, typed like a hosts file: an address, then its names, one address per line; `#` starts a comment.
/// [hosts] are what the service accepts (core: `config.ValidateHosts`), by name; [bad] is the first line it would refuse.
/// [text] is the same without comments and repeats, as it is kept.
({Map<String, List<String>> hosts, String? bad, String text}) parseDnsHosts(String raw) {
  final hosts = <String, List<String>>{};
  String? bad;
  for (final line in raw.split('\n')) {
    final parts = line.split('#').first.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) continue;
    final address = _address(parts.first);
    final names = [for (final n in parts.skip(1)) n.toLowerCase().replaceFirst(RegExp(r'\.$'), '')];
    if (address == null || names.isEmpty || !names.every(_validName)) {
      bad ??= line.trim();
      continue;
    }
    for (final n in names) {
      if (!hosts.containsKey(n) && hosts.length >= maxDnsHosts) {
        bad ??= line.trim();
        break;
      }
      final to = hosts.putIfAbsent(n, () => []);
      if (to.contains(address)) continue;
      if (to.length >= 16) {
        bad ??= line.trim();
        break;
      }
      to.add(address);
    }
  }
  return (hosts: hosts, bad: bad, text: [for (final e in hosts.entries) for (final a in e.value) '$a ${e.key}'].join('\n'));
}

const maxDnsHosts = 1000;

String? _address(String s) {
  final a = s.contains('%') ? null : InternetAddress.tryParse(s);
  if (a == null || a.type == InternetAddressType.unix) return null;
  final raw = a.rawAddress;
  if (raw.length == 16 && raw.take(10).every((b) => b == 0) && raw[10] == 0xff && raw[11] == 0xff) return null; // IPv4 written as IPv6
  return InternetAddress.fromRawAddress(raw).address;
}

final _label = RegExp(r'^[a-z0-9_]([a-z0-9_-]{0,61}[a-z0-9_])?$');
bool _validName(String s) => s.isNotEmpty && s.length <= 253 && InternetAddress.tryParse(s) == null && s.split('.').every(_label.hasMatch);
