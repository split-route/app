import 'dart:io' show InternetAddress;

import '../state/connections.dart' show bundleOf;
import '../store/database.dart' show UsageRow;
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;

/// What the traffic is added up by. The names are the table's columns.
enum UsageBy { app, site, server }

/// How many a list has at most, the most used ones.
const usageListMax = 500;

/// What an app, a site or a server ([key], as stored) carried.
class UsageTotal {
  const UsageTotal(this.key, {required this.up, required this.down});
  final String key;
  final int up, down;
  int get total => up + down;
}

const usageSlotMs = 1800 * 1000;
int usageSlotOf(DateTime t) => t.millisecondsSinceEpoch ~/ usageSlotMs;

/// [UsageRow.server] of what went straight out, and of what went through Auto Select's set of servers.
const usageDirect = ':direct', usageAuto = ':auto';

/// [UsageRow.app] of the speed tests the service itself makes (the tool's and Auto Select's).
const usageSpeedTests = ':speed-tests';

/// [UsageRow.site] of sites the service folded together to stay small.
const usageOtherSites = '*';

/// Whether [site] is the address of something without a name. An older service leaves it empty.
bool isUsageAddress(String site) => InternetAddress.tryParse(site) != null;

/// The service's entries as they are stored: an app's helper programs count as the app.
List<UsageRow> usageRowsOf(Iterable<pb.UsageEntry> entries) {
  final sums = <(int, String, String, String), (int, int)>{};
  for (final e in entries) {
    final key = (e.slot.toInt(), bundleOf(e.app) ?? e.app, e.site, e.direct ? usageDirect : (e.pooled ? usageAuto : e.tunnel));
    final (up, down) = sums[key] ?? (0, 0);
    sums[key] = (up + e.up.toInt(), down + e.down.toInt());
  }
  return [for (final MapEntry(key: (slot, app, site, server), value: (up, down)) in sums.entries) UsageRow(slot: slot, app: app, site: site, server: server, up: up, down: down)];
}
