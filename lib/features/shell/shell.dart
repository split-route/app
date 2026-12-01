import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/drag_area.dart';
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
    if (c.remember && c.choice != QuitChoice.cancel) await ref.read(prefsProvider.notifier).set(K.quitAction, c.choice == QuitChoice.turnOff ? 'disconnect' : 'keep');
  }

  Widget _page(Destination d) => switch (d) {
        Destination.home => const HomePage(),
        Destination.servers => const ServersPage(),
        Destination.routing => const RoutingPage(),
        Destination.statistics => const StatisticsPage(),
        Destination.general => const GeneralPage(),
        Destination.advanced => const AdvancedPage(),
        Destination.about => const AboutPage(),
      };

  /// A page change slides sideways: the new page comes in from the right and the old one leaves to the left (the other way when
  /// going back up the sidebar), both fading, so the motion reads as one move. Reduce Motion turns it off.
  Widget _pages(Nav nav, bool reduce) => AnimatedSwitcher(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, anim) {
          final incoming = child.key == ValueKey(nav.page);
          final dir = nav.forward ? 1.0 : -1.0;
          // The incoming page starts a step to the side it comes from; the outgoing one (its animation runs backwards) ends a step on the other.
          final begin = Offset((incoming ? dir : -dir) * 0.06, 0);
          return FadeTransition(opacity: anim, child: SlideTransition(position: Tween(begin: begin, end: Offset.zero).animate(anim), child: child));
        },
        child: KeyedSubtree(key: ValueKey(nav.page), child: _page(nav.page)),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.watch(navProvider);
    ref.listen(quitAskProvider, (_, _) => _askQuit(context, ref));
    final reduce = MediaQuery.of(context).disableAnimations;
    final mod = defaultTargetPlatformIsApple(context) ? LogicalKeyboardKey.meta : LogicalKeyboardKey.control;
    return LegacyOffer(child: CallbackShortcuts(
      bindings: {
        for (var i = 0; i < _digits.length; i++)
          SingleActivator(_digits[i], meta: mod == LogicalKeyboardKey.meta, control: mod == LogicalKeyboardKey.control): () => ref.read(navProvider.notifier).go(Destination.values[i]),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: context.c.ground,
          body: switch (context.sizeClass) {
            // A phone: the page over a bottom bar. On macOS the traffic lights need a strip of their own.
            SizeClass.compact => SafeArea(
                child: Column(children: [
                  if (Platform.isMacOS) const DragArea(child: SizedBox(height: 28, width: double.infinity)),
                  Expanded(child: _pages(nav, reduce)),
                  const BottomNav(),
                ]),
              ),
            _ => Row(children: [
                Sidebar(rail: context.sizeClass == SizeClass.medium),
                Expanded(child: _pages(nav, reduce)),
              ]),
          },
        ),
      ),
    ));
  }
}

bool defaultTargetPlatformIsApple(BuildContext context) => Theme.of(context).platform == TargetPlatform.macOS || Theme.of(context).platform == TargetPlatform.iOS;
