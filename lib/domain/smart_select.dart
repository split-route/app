import '../store/database.dart';

/// Auto Select keeps the default route on the best server. A proxy server has no session of its own, so it never reports failed
/// when its server goes down: the only way to know is to ask it. Rules, ported from the Swift app:
///  * Only the default selection moves. A rule or the default route that names a server is never touched: it stays blocked while
///    that server is down, never sent elsewhere.
///  * Servers with a session (OpenVPN, OpenConnect) are never chosen or left: switching to one could send a sign-in the person
///    hasn't allowed. While one is active, Auto Select does nothing.
///  * A server is replaced only by one faster by more than the tolerance, so similar servers don't take turns.
///  * A server that was just left isn't tried again for ten minutes; at most three automatic switches in half an hour.
const probesToSwitch = 3;
const maxSwitches = 3;
const switchWindow = Duration(minutes: 30);
const leftServerCooldown = Duration(minutes: 10);

bool hasSession(Server s) => s.protocol == 'openvpn' || s.protocol == 'openconnect';

/// The server to move to, or null to stay. [results] holds the time of each server that answered (the active one included when it
/// did). The active one is left when it didn't answer, or when another is faster by more than [tolerance] ms.
String? smartPick({required String? active, required Map<String, int> results, required int tolerance}) {
  if (results.isEmpty) return null;
  final best = results.entries.reduce((a, b) => a.value != b.value ? (a.value < b.value ? a : b) : (a.key.compareTo(b.key) <= 0 ? a : b));
  if (active == null) return best.key;
  if (best.key == active) return null;
  final current = results[active];
  if (current == null) return best.key;
  return current - best.value > tolerance ? best.key : null;
}

enum SmartScope { all, group, custom }

/// The servers to compare: the active one first (its time is the one to beat), then proxy servers only, from the scope, none left in
/// the last ten minutes. Its own group comes first when the scope is every server.
List<Server> smartPool(List<Server> all, {required Server active, required SmartScope scope, Set<String> custom = const {}, required Map<String, DateTime> leftAt, required DateTime now}) {
  var others = [
    for (final s in all)
      if (!hasSession(s) && s.id != active.id && now.difference(leftAt[s.id] ?? DateTime.fromMillisecondsSinceEpoch(0)) > leftServerCooldown) s
  ];
  final same = others.where((s) => s.subscriptionId == active.subscriptionId).toList();
  others = switch (scope) {
    SmartScope.group => same,
    SmartScope.custom => others.where((s) => custom.contains(s.id)).toList(),
    SmartScope.all => [...same, ...others.where((s) => s.subscriptionId != active.subscriptionId)],
  };
  return [active, ...others];
}
