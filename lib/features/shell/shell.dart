
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/swipe_pager.dart';
import '../../core/widgets/window_drag_zone.dart';
import '../../domain/deep_link.dart' show LinkImport;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart' show Phase;
import '../../state/app_state.dart';
import '../../state/deep_links.dart';
import '../../state/native_events.dart';
import '../../state/prefs.dart';
import '../connections/connections_page.dart';
import '../home/home_page.dart';
import '../more/more_page.dart';
import '../routing/routing_page.dart';
import '../servers/add_flow.dart' show importFromLink;
import '../servers/servers_page.dart';
import '../servers/sign_in.dart' show showSignIn;
import '../settings/about_page.dart';
import '../settings/advanced_page.dart';
import '../settings/general_page.dart';
import '../shared/actions.dart' show confirmKillSwitchStop;
import '../statistics/statistics_page.dart';
import 'bottom_nav.dart';
import 'sidebar.dart';

const _digits = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
];

/// The window: the sidebar and the open page. Pages fade out while the new one slides 20 px toward its place and fades in
/// (the direction is the sidebar's order).
class Shell extends ConsumerWidget {
  const Shell({super.key});

  Future<void> _askQuit(BuildContext context, WidgetRef ref) async {
    final l = AppL10n.of(context);
    var c = await showQuitDialog(context, l);
    if (c.choice == QuitChoice.turnOff && ref.read(prefsProvider).get(K.killSwitch) && !ref.read(prefsProvider).get(D.proxyMode) && context.mounted) {
      // Turning the connection off lifts the kill switch's block: that is asked every time, and "remember" never skips it.
      if (!await confirmKillSwitchStop(context)) c = (choice: QuitChoice.cancel, remember: false);
    }
    await ref.read(nativeEventsProvider.notifier).answerQuit(c.choice);
    if (c.remember && c.choice != QuitChoice.cancel) {
      await ref
          .read(prefsProvider.notifier)
          .set(
            K.quitAction,
            c.choice == QuitChoice.turnOff ? 'disconnect' : 'keep',
          );
    }
  }

  Future<void> _askStop(BuildContext context, WidgetRef ref) async {
    if (!await confirmKillSwitchStop(context)) return;
    // Still a stop? The connection may have gone off or failed while the question was open.
    final phase = ref.read(connectionProvider).phase;
    if (phase == Phase.on || phase == Phase.connecting) ref.read(connectionProvider.notifier).toggle();
  }

  /// A phone opens Settings as a page of its own over the app (`openSettings`); a settings page chosen here anyway (a tablet turned
  /// to a phone's width) shows More, where Settings opens from.
  Widget _page(Destination d, {bool phone = false}) =>
      phone && settingsPages.contains(d)
      ? const MorePage()
      : switch (d) {
          Destination.home => const HomePage(),
          Destination.servers => const ServersPage(),
          Destination.routing => const RoutingPage(),
          Destination.statistics => const StatisticsPage(),
          Destination.more => const MorePage(),
          Destination.general => const GeneralPage(),
          Destination.advanced => const AdvancedPage(),
          Destination.about => const AboutPage(),
          Destination.connections => const ConnectionsPage(),
        };

  /// A page change follows the navigation that was used. With the sidebar the pages are in a column, so the new page slides in from
  /// below when it is further down the sidebar (from above going back) and the old one leaves the other way, both fading. With the
  /// bottom bar (a small window) the pages are in a row: they slide left or right, without fading. Reduce Motion turns it off.
  Widget _pages(
    Nav nav,
    bool reduce, {
    required bool bottomBar,
    required bool isRtl,
  }) {
    // On a phone a settings page shows More (see `_page`).
    final key = bottomBar && settingsPages.contains(nav.page)
        ? Destination.more
        : nav.page;
    // A swipe has already slid the page in under the finger: this change is instant (the flag is spent on the build it was for).
    final instant = _swiped.value;
    if (instant) WidgetsBinding.instance.addPostFrameCallback((_) => _swiped.value = false);
    return AnimatedSwitcher(
      duration: reduce || instant
          ? Duration.zero
          : Duration(milliseconds: bottomBar ? 200 : 210),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      // Even with no duration the old page stays for the frame of the change, and the new one (see-through where nothing is drawn) shows
      // it behind: after a swipe that frame, a long one the first time, was a flash of the old page. Instant means only the new page.
      layoutBuilder: (current, previous) => instant
          ? (current ?? const SizedBox.shrink())
          : Stack(alignment: Alignment.center, children: [...previous, ?current]),
      transitionBuilder: (child, anim) {
        final incoming = child.key == ValueKey(key);
        // The bottom bar slides by the bar's tab order, which differs from the sidebar's.
        int tab(Destination d) => bottomNavPages.indexOf(settingsPages.contains(d) ? Destination.more : navOf(d));
        final forward = bottomBar ? tab(nav.page) >= tab(nav.previous) : nav.forward;
        final dir = (forward ? 1.0 : -1.0) * (isRtl ? -1.0 : 1.0);
        // The incoming page starts a step to the side it comes from; the outgoing one (its animation runs backwards) ends a step on
        // the other. A column's step is the height, a row's the width.
        final step = (incoming ? dir : -dir) * (bottomBar ? 1.0 : 0.05);
        final slide = SlideTransition(
          position: Tween(
            begin: bottomBar ? Offset(step, 0) : Offset(0, step),
            end: Offset.zero,
          ).animate(anim),
          child: child,
        );
        return bottomBar ? slide : FadeTransition(opacity: anim, child: slide);
      },
      child: KeyedSubtree(
        key: ValueKey(key),
        child: _page(nav.page, phone: bottomBar),
      ),
    );
  }

  /// The server has no sign-in, or refused the one of the person's attempt: one is asked for (saying it was refused). Cancelled, a
  /// saved one stays.
  void _askSignIn(BuildContext context, WidgetRef ref, String? id) {
    if (id == null) return;
    final n = ref.read(signInRequestProvider.notifier);
    n.clear();
    if (id.isNotEmpty) showSignIn(context, id, rejected: n.rejected);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.watch(navProvider);
    ref.listen(quitAskProvider, (_, _) => _askQuit(context, ref));
    ref.listen(stopAskProvider, (_, _) => _askStop(context, ref));
    ref.listen(signInRequestProvider, (_, id) => _askSignIn(context, ref, id));
    // One asked for before there was a screen (Android: the tile's attempt, the app opened for it): asked once the first frame is up.
    if (ref.read(signInRequestProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) _askSignIn(context, ref, ref.read(signInRequestProvider));
      });
    }
    void openLink(LinkImport? link) {
      if (link == null) return;
      ref.read(deepLinkProvider.notifier).clear();
      importFromLink(context, ref, link);
    }

    ref.listen(deepLinkProvider, (_, link) => openLink(link));
    // One that came before there was a Shell (the app opened by it, or during the first-run page): opened once the first frame is up.
    if (ref.read(deepLinkProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) openLink(ref.read(deepLinkProvider));
      });
    }
    final reduce = MediaQuery.of(context).disableAnimations;
    final mod = defaultTargetPlatformIsApple(context)
        ? LogicalKeyboardKey.meta
        : LogicalKeyboardKey.control;
    final isRtl = context.isRtl;

    return CallbackShortcuts(
      bindings: {
        for (var i = 0; i < _digits.length; i++)
          SingleActivator(
            _digits[i],
            meta: mod == LogicalKeyboardKey.meta,
            control: mod == LogicalKeyboardKey.control,
          ): () =>
              ref.read(navProvider.notifier).go(Destination.values[i]),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: context.c.ground,
          body: switch (context.sizeClass) {
            // A phone: the page over a bottom bar. On macOS the traffic lights need a strip of their own.
            // The bar floats over the page (no strip of its own): the page shows around the capsule, and its content has room to
            // scroll clear of it (PageScaffold's bottom padding).
            SizeClass.compact => SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Column(
                    children: [
                      // On macOS the traffic lights sit over the page's top here (there is no sidebar to hold them): room for them, with a margin.
                      if (isMacOS)
                        SizedBox(height: 36, width: double.infinity),
                      Expanded(
                        child: SprSwipePager<Destination>(
                          pages: bottomNavPages,
                          current: nav.page,
                          handedOver: _swiped,
                          onGo: (d) => ref.read(navProvider.notifier).go(d),
                          pageOf: (d) => _page(d, phone: true),
                          child: _pages(
                            nav,
                            reduce,
                            bottomBar: true,
                            isRtl: isRtl,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Align(
                    alignment: Alignment.bottomCenter,
                    child: BottomNav(),
                  ),
                  // The top strip drags the window here too (the strip for the traffic lights and the top of the page).
                  if (isDesktop)
                    const PositionedDirectional(top: 0, start: 0, end: 0, height: 60, child: SprWindowDragZone()),
                ],
              ),
            ),
            // The whole top edge drags the window: the 10 px of window background above the sidebar panel and the page.
            _ => Stack(
              children: [
                Row(
                  children: [
                    Sidebar(rail: context.sizeClass == SizeClass.medium),
                    Expanded(
                      child: _pages(
                        nav,
                        reduce,
                        bottomBar: false,
                        isRtl: isRtl,
                      ),
                    ),
                  ],
                ),
                if (isDesktop)
                  PositionedDirectional(
                    top: 0,
                    start: 0,
                    end: 0,
                    height: 60,
                    child: SprWindowDragZone(),
                  ),
              ],
            ),
          },
        ),
      ),
    );
  }
}

bool defaultTargetPlatformIsApple(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.macOS ||
    Theme.of(context).platform == TargetPlatform.iOS;


/// Set just before a swipe hands over to the navigation: the page has already slid into place under the finger, so the switcher must
/// not slide it in a second time.
final _swiped = ValueNotifier(false);
