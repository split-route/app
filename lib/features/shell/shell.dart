
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/window_drag_zone.dart';
import '../../domain/deep_link.dart' show LinkImport;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart' show Phase;
import '../../state/app_state.dart';
import '../../state/deep_links.dart';
import '../../state/native_events.dart';
import '../../state/prefs.dart';
import '../home/home_page.dart';
import '../routing/routing_page.dart';
import '../servers/add_flow.dart' show importFromLink;
import '../servers/servers_page.dart';
import '../servers/sign_in.dart' show showSignIn;
import '../settings/about_page.dart';
import '../settings/advanced_page.dart';
import '../settings/general_page.dart';
import '../settings/settings_tabs.dart';
import '../shared/actions.dart' show confirmKillSwitchStop;
import '../statistics/statistics_page.dart';
import '../tools/tools_page.dart';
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

  Widget _page(Destination d, {bool phone = false}) =>
      phone && settingsPages.contains(d)
      ? SettingsHost(page: _page)
      : switch (d) {
          Destination.home => const HomePage(),
          Destination.servers => const ServersPage(),
          Destination.routing => const RoutingPage(),
          Destination.statistics => const StatisticsPage(),
          Destination.tools => const ToolsPage(),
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
        int tab(Destination d) => bottomNavPages.indexOf(settingsPages.contains(d) ? Destination.general : d);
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
                        child: _SwipeNav(
                          page: nav.page,
                          isRtl: isRtl,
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

/// A phone: the page follows a horizontal drag, with the next or previous page of the bottom bar sliding in beside it (built only
/// while dragging). Let go past a third of the width, or fast, and it moves on; otherwise it springs back. Right-to-left layouts
/// mirror the order. A child that takes a horizontal drag itself (a slider, a swipeable row) wins the gesture, and a drag that starts at
/// the screen's edge is left to the system's back gesture. The settings pages count as the bar's last tab.
class _SwipeNav extends StatefulWidget {
  const _SwipeNav({required this.page, required this.isRtl, required this.onGo, required this.pageOf, required this.child});
  final Destination page;
  final bool isRtl;
  final ValueChanged<Destination> onGo;

  /// The page for a destination, built for the neighbor shown during a drag.
  final Widget Function(Destination) pageOf;
  final Widget child;

  @override
  State<_SwipeNav> createState() => _SwipeNavState();
}

class _SwipeNavState extends State<_SwipeNav> with SingleTickerProviderStateMixin {
  static const _edge = 24.0;
  static const _minVelocity = 350.0;
  late final AnimationController _anim = AnimationController(vsync: this);
  double _dx = 0;
  bool _fromEdge = false;
  bool _active = false;

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  int get _index => bottomNavPages.indexOf(settingsPages.contains(widget.page) ? Destination.general : widget.page);

  /// The index the drag toward [sign] (+1: the page moves right) would reveal, or null at an end.
  int? _neighbor(double sign) {
    // Dragging right shows the previous page in a left-to-right layout, the next in a right-to-left one.
    final j = _index + ((sign > 0) != widget.isRtl ? -1 : 1);
    return j < 0 || j >= bottomNavPages.length ? null : j;
  }

  void _animateTo(double target, double width, {VoidCallback? done}) {
    final from = _dx;
    _anim
      ..stop()
      ..duration = Duration(milliseconds: (220 * ((target - from).abs() / width).clamp(0.25, 1.0)).round())
      ..reset();
    final tween = Tween(begin: from, end: target).chain(CurveTween(curve: Curves.easeOutCubic));
    void tick() => setState(() => _dx = tween.evaluate(_anim));
    _anim.addListener(tick);
    _anim.forward().whenComplete(() {
      _anim.removeListener(tick);
      done?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final sign = _dx == 0 ? 0.0 : _dx.sign;
        final j = sign == 0 ? null : _neighbor(sign);
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (d) {
            _anim.stop();
            _fromEdge = d.globalPosition.dx < _edge || d.globalPosition.dx > MediaQuery.sizeOf(context).width - _edge;
            _active = !_fromEdge;
          },
          onHorizontalDragUpdate: (d) {
            if (!_active) return;
            var next = _dx + d.delta.dx;
            // Past either end of the bar there is nothing to show: the page only gives a little.
            if (next != 0 && _neighbor(next.sign) == null) next = _dx + d.delta.dx * 0.25;
            setState(() => _dx = next.clamp(-width, width));
          },
          onHorizontalDragEnd: (d) {
            if (!_active) return;
            _active = false;
            final v = d.primaryVelocity ?? 0;
            final target = _dx == 0 ? null : _neighbor(_dx.sign);
            final go = target != null && (_dx.abs() > width / 3 || (v.abs() > _minVelocity && v.sign == _dx.sign));
            if (!go) return _animateTo(0, width);
            _animateTo(_dx.sign * width, width, done: () {
              if (!mounted) return;
              _swiped.value = true;
              setState(() => _dx = 0);
              widget.onGo(bottomNavPages[target]);
            });
          },
          onHorizontalDragCancel: () {
            if (_active) {
              _active = false;
              _animateTo(0, width);
            }
          },
          child: ClipRect(
            child: Stack(
              children: [
                Transform.translate(offset: Offset(_dx, 0), child: widget.child),
                if (j != null)
                  Transform.translate(
                    offset: Offset(_dx - sign * width, 0),
                    child: KeyedSubtree(key: ValueKey('swipe-${bottomNavPages[j]}'), child: widget.pageOf(bottomNavPages[j])),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
