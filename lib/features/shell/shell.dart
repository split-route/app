import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../state/app_state.dart';
import '../home/home_page.dart';
import '../routing/routing_page.dart';
import '../servers/servers_page.dart';
import '../settings/about_page.dart';
import '../settings/advanced_page.dart';
import '../settings/general_page.dart';
import '../statistics/statistics_page.dart';
import '../../core/widgets/dialogs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/native_events.dart';
import '../../state/prefs.dart';
import 'bottom_nav.dart';
import 'legacy_offer.dart';
import '../settings/settings_tabs.dart';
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
    final c = await showQuitDialog(context, l);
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

  Widget _page(Destination d, {bool phone = false}) =>
      phone && settingsPages.contains(d)
      ? SettingsHost(page: _page)
      : switch (d) {
          Destination.home => const HomePage(),
          Destination.servers => const ServersPage(),
          Destination.routing => const RoutingPage(),
          Destination.statistics => const StatisticsPage(),
          Destination.general => const GeneralPage(),
          Destination.advanced => const AdvancedPage(),
          Destination.about => const AboutPage(),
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
    // On a phone the three settings pages are one page (tabs inside it slide their own content), so the key is the same for them.
    final key = bottomBar && settingsPages.contains(nav.page)
        ? Destination.general
        : nav.page;
    return AnimatedSwitcher(
      duration: reduce
          ? Duration.zero
          : Duration(milliseconds: bottomBar ? 200 : 210),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) {
        final incoming = child.key == ValueKey(key);
        final dir = (nav.forward ? 1.0 : -1.0) * (isRtl ? -1.0 : 1.0);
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.watch(navProvider);
    ref.listen(quitAskProvider, (_, _) => _askQuit(context, ref));
    final reduce = MediaQuery.of(context).disableAnimations;
    final mod = defaultTargetPlatformIsApple(context)
        ? LogicalKeyboardKey.meta
        : LogicalKeyboardKey.control;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return LegacyOffer(
      child: CallbackShortcuts(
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
                        if (Platform.isMacOS)
                          SizedBox(height: 36, width: double.infinity),
                        Expanded(
                          child: ClipRect(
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
                  PositionedDirectional(
                    top: 0,
                    start: 0,
                    end: 0,
                    height: 60,
                    child: DragToMoveArea(child: SizedBox.expand()),
                  ),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }
}

bool defaultTargetPlatformIsApple(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.macOS ||
    Theme.of(context).platform == TargetPlatform.iOS;
