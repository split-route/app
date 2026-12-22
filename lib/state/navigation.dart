

import 'package:flutter_riverpod/flutter_riverpod.dart';


// ───────────────────────── Navigation

enum Destination { home, servers, routing, statistics, more, general, advanced, about, connections }

const mainPages = [Destination.home, Destination.servers, Destination.routing, Destination.statistics, Destination.more];
/// `connections` is in neither list: it opens from More, which is chosen in the navigation meanwhile, and from Statistics.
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
Destination navOf(Destination d) => d == Destination.connections ? Destination.more : d;

/// Bumped when the open page's button is pressed again: the page scrolls to its top.
class ScrollTopNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void request() => state++;
}

final scrollTopProvider = NotifierProvider<ScrollTopNotifier, int>(ScrollTopNotifier.new);

