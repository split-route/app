

import 'package:flutter_riverpod/flutter_riverpod.dart';


// ───────────────────────── Navigation

enum Destination { home, servers, routing, statistics, more, general, advanced, about, connections, speedTest, leakTest, warp, diagnosis, licenses, logs, usage, control, threats, security }

const mainPages = [Destination.home, Destination.servers, Destination.routing, Destination.statistics, Destination.more];
/// The rest, the tools, are in neither list: they open from More (the licenses from About, the logs from Advanced, the usage from Statistics), which is chosen in the
/// navigation meanwhile.
const toolPages = [Destination.connections, Destination.speedTest, Destination.leakTest, Destination.warp, Destination.diagnosis, Destination.licenses, Destination.logs, Destination.usage, Destination.control, Destination.threats, Destination.security];

const settingsPages = [Destination.general, Destination.advanced, Destination.about];

/// The open page, and the one before it (the page change slides toward the new one, in the sidebar's order).
class Nav {
  const Nav(this.page, this.previous);
  final Destination page;
  final Destination previous;
  bool get forward => page.index >= previous.index;
}

class NavNotifier extends Notifier<Nav> {
  @override
  Nav build() => const Nav(Destination.home, Destination.home);
  void go(Destination d) => state = Nav(d, state.page);
}

final navProvider = NotifierProvider<NavNotifier, Nav>(NavNotifier.new);

/// The navigation's button for a page: its own, or More's for the pages that open from there.
Destination navOf(Destination d) => switch (d) {
  Destination.licenses => Destination.about,
  Destination.logs => Destination.advanced,
  Destination.usage => Destination.statistics,
  _ => toolPages.contains(d) ? Destination.more : d,
};

/// The same for a phone's bottom bar, which has one button for all of Settings and none for Statistics (it opens from More).
Destination phoneTabOf(Destination d) => settingsPages.contains(navOf(d)) ? Destination.general : (navOf(d) == Destination.statistics ? Destination.more : navOf(d));

/// Bumped when the open page's button is pressed again: the page scrolls to its top.
class ScrollTopNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void request() => state++;
}

final scrollTopProvider = NotifierProvider<ScrollTopNotifier, int>(ScrollTopNotifier.new);

