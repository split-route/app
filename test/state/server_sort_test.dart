import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';
import 'connection_test.dart' show until;

/// The list is sorted by the results of a group or full test, not by a test of one server: that one keeps its row where it is.
void main() {
  test('a test of one server shows its result without changing the order; a full test and opening the page sort again', () async {
    final h = await harness(prefsValues: {'selectedServer': 's1'});
    final c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(serversProvider, (_, _) {});
    final n = c.read(serversProvider.notifier);
    await until(() => c.read(serversProvider).servers.isNotEmpty);

    await n.test(all: true);
    final st = c.read(serversProvider);
    expect(st.pings, isNotEmpty);
    expect(st.sortPings, st.pings, reason: 'a full test sorts by its results');

    final id = st.servers.first.id;
    final before = {...st.sortPings};
    h.service.latency[id] = 9999; // a different result from the full test's (those are 40-540 ms or a timeout)
    await n.test(serverId: id);
    expect(c.read(serversProvider).pings[id], 9999, reason: 'its new result is shown');
    expect(c.read(serversProvider).sortPings, before, reason: 'a single test leaves the order alone');

    c.read(navProvider.notifier).go(Destination.servers);
    expect(c.read(serversProvider).sortPings, c.read(serversProvider).pings, reason: 'opening the page sorts by the latest results');
  });
}
