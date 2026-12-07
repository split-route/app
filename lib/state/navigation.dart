

import 'package:flutter_riverpod/flutter_riverpod.dart';


// ───────────────────────── Navigation

enum Destination { home, servers, routing, statistics, tools, general, advanced, about }

const mainPages = [Destination.home, Destination.servers, Destination.routing, Destination.statistics, Destination.tools];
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

/// Bumped when the open page's button is pressed again: the page scrolls to its top.
class ScrollTopNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void request() => state++;
}

final scrollTopProvider = NotifierProvider<ScrollTopNotifier, int>(ScrollTopNotifier.new);

