import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'servers.dart';
import 'services.dart' show syncProvider;

/// An address the internet sees, and the servers that leave from it.
typedef PoolExit = ({String ip, String country, String provider, List<Server> servers});

/// Where the traffic of Auto's active set leaves.
class PoolExits {
  const PoolExits({this.known = const [], this.unknown = const []});
  final List<PoolExit> known;

  /// The servers whose address is not found out yet.
  final List<Server> unknown;

  /// The countries the addresses are in, each once.
  List<String> get countries => {for (final x in known) if (x.country.isNotEmpty) x.country}.toList();

  /// Whether every server leaves from the same address.
  bool get single => known.length == 1 && unknown.isEmpty;
}

/// The service finds each server's address itself, through that server, after a successful test: nothing is looked up here.
final poolExitsProvider = Provider<PoolExits>((ref) {
  final servers = ref.watch(serversProvider.select((s) => s.servers));
  final active = ref.watch(serversProvider.select((s) => s.autoActive));
  final exits = ref.watch(syncProvider.select((s) => s.status?.exits)) ?? const <String, pb.ExitInfo>{};
  final known = <String, PoolExit>{};
  final unknown = <Server>[];
  for (final s in servers) {
    if (!active.contains(s.id)) continue;
    final x = exits[s.id];
    if (x == null || x.ip.isEmpty) {
      unknown.add(s);
    } else {
      known.putIfAbsent(x.ip, () => (ip: x.ip, country: x.country, provider: x.provider, servers: [])).servers.add(s);
    }
  }
  return PoolExits(known: [...known.values], unknown: unknown);
});
