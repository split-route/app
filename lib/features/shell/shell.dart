
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../control/approvals.dart';
import '../../core/platform.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/swipe_pager.dart';
import '../../core/widgets/toast.dart';
import '../../core/widgets/window_drag_zone.dart';
import '../../domain/deep_link.dart' show AppCommand, LinkImport;
import '../../domain/subscription_alert.dart' show SubscriptionAlert;
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/deep_links.dart';
import '../../state/native_events.dart';
import '../../state/notices.dart';
import '../../state/opened_files.dart';
import '../../state/prefs.dart';
import '../../state/server_risk.dart' show UnsafeQuestion, unsafeServersProvider;
import '../../state/service_install.dart' show serviceInstallProvider, serviceUpdateDueProvider;
import '../../state/services.dart' show killAlwaysProvider, nativeProvider;
import '../../state/speed_test.dart' show speedTestProvider;
import '../../state/subscription_alert.dart';
import '../../state/threats.dart';
import '../../state/whats_new.dart';
import '../connections/connections_page.dart';
import '../home/home_page.dart';
import '../more/approval_dialog.dart';
import '../more/control_page.dart';
import '../more/diagnosis_page.dart';
import '../more/leak_page.dart';
import '../more/more_page.dart';
import '../more/security_page.dart';
import '../more/speed_page.dart';
import '../more/threats_page.dart';
import '../more/tool_page.dart';
import '../more/warp_page.dart';
import '../routing/routing_page.dart';
import '../servers/add_flow.dart' show importFromLink, importOpenedFiles, pasteAndImport, qrScreenAndImport;
import '../servers/servers_page.dart';
import '../servers/sign_in.dart' show showSignIn;
import '../servers/unsafe_server.dart' show showUnsafeQuestion;
import '../servers/warp_server.dart' show showWarpSetup;
import '../settings/about_page.dart';
import '../settings/advanced_page.dart';
import '../settings/general_page.dart';
import '../settings/licenses_page.dart';
import '../settings/logs_page.dart';
import '../settings/settings_tabs.dart';
import '../shared/actions.dart' show setProxyMode;
import '../shared/whats_new_dialog.dart';
import '../statistics/statistics_page.dart';
import '../statistics/usage_page.dart';
import 'bottom_nav.dart';
import 'link_command.dart';
import 'notices.dart';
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
    final c = await showQuitDialog(context, l, note: ref.read(killAlwaysProvider) ? l.quitBlockedMsg : '');
    await ref.read(nativeEventsProvider.notifier).answerQuit(c);
  }

  /// A phone has the settings pages as the tabs of one.
  Widget _page(Destination d, {bool phone = false}) =>
      phone && settingsPages.contains(d)
      ? SettingsScreen(tab: d)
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
          Destination.speedTest => const SpeedPage(),
          Destination.leakTest => const LeakPage(),
          Destination.warp => const WarpPage(),
          Destination.diagnosis => const DiagnosisPage(),
          Destination.licenses => const LicensesPage(),
          Destination.logs => const LogsPage(),
          Destination.usage => const UsagePage(),
          Destination.control => const ControlPage(),
          Destination.threats => const ThreatsPage(),
          Destination.security => const SecurityPage(),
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
    // A phone's settings pages are one page, which changes its own tabs.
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
        int tab(Destination d) => bottomNavPages.indexOf(phoneTabOf(d));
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

  /// WARP is about to be used for the first time: it gets its account, and what was asked for goes on.
  Future<void> _askWarpSetup(BuildContext context, WidgetRef ref, void Function()? then) async {
    final n = ref.read(warpSetupProvider.notifier);
    if (then == null || !n.open()) return;
    final ok = await showWarpSetup(context);
    n.clear();
    if (ok) then();
  }

  /// A server that is not safe is about to be used for the first time: what was asked for goes on once the person agrees.
  Future<void> _askUnsafe(BuildContext context, WidgetRef ref, UnsafeQuestion? q) async {
    final n = ref.read(unsafeServersProvider.notifier);
    if (q == null || !n.show()) return;
    await n.answer(await showUnsafeQuestion(context, ref, q));
  }

  /// Data or days running out: one subscription's own page is a tap away, where its provider named one.
  Future<void> _showSubscriptionAlerts(BuildContext context, WidgetRef ref, List<SubscriptionAlert> alerts) async {
    if (alerts.isEmpty) return;
    ref.read(subscriptionAlertProvider.notifier).clear();
    final l = AppL10n.of(context);
    final page = alerts.length == 1 ? alerts.single.sub.webPageUrl : '';
    final yes = (await showConfirm(
      context,
      title: l.subAlertTitle,
      message: subscriptionAlertText(l, alerts),
      confirmLabel: page.isEmpty ? l.goToServers : l.webPage,
      cancelLabel: l.close,
    )).ok;
    if (!yes || !context.mounted) return;
    page.isEmpty ? ref.read(navProvider.notifier).go(Destination.servers) : await launchUrl(Uri.parse(page), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.watch(navProvider);
    ref.listen(quitAskProvider, (_, _) => _askQuit(context, ref));
    ref.listen(serviceUpdateDueProvider, (_, due) {
      if (due) ref.read(serviceInstallProvider.notifier).updateOnce();
    });
    ref.listen(approvalsProvider, (_, a) {
      if (a != null) showApprovals(context, ref);
    });
    // Asked while there was no window yet (the app started by the command line).
    if (ref.read(approvalsProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) showApprovals(context, ref);
      });
    }
    ref.listen(modeAskProvider, (_, _) => setProxyMode(context, ref, true));
    // Wherever the person is by then: a test goes on while another page is open.
    ref.listen(speedTestProvider, (was, s) {
      if ((was?.running ?? false) && !s.running && s.error != null) showErrorToast(context, AppL10n.of(context).speedFailedPlain, s.error);
    });
    ref.listen(skippedServersProvider, (_, s) => showErrorToast(context, AppL10n.of(context).serversSkipped(s.length), s.first));
    ref.listen(importAskProvider, (_, ask) => ask.$2 == 'screen' ? qrScreenAndImport(context, ref) : pasteAndImport(context, ref));
    ref.listen(signInRequestProvider, (_, id) => _askSignIn(context, ref, id));
    ref.listen(warpSetupProvider, (_, then) => _askWarpSetup(context, ref, then));
    if (ref.read(warpSetupProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) _askWarpSetup(context, ref, ref.read(warpSetupProvider));
      });
    }
    ref.listen(unsafeServersProvider, (_, q) => _askUnsafe(context, ref, q));
    if (ref.read(unsafeServersProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) _askUnsafe(context, ref, ref.read(unsafeServersProvider));
      });
    }
    ref.listen(unseenThreatsProvider, (_, t) {
      if (t.isNotEmpty) unawaited(showUnseenThreats(context, ref));
    });
    // Those from before there was a Shell.
    if (ref.read(unseenThreatsProvider).isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) unawaited(showUnseenThreats(context, ref));
      });
    }
    ref.listen(noticesProvider, (_, n) {
      if (n.isNotEmpty) unawaited(showNotices(context, ref));
    });
    if (ref.read(noticesProvider).isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) unawaited(showNotices(context, ref));
      });
    }
    ref.listen(threatWatchProvider, (_, t) {
      if (t != null) showToast(context, AppL10n.of(context).threatToast(t.site));
    });
    ref.listen(whatsNewProvider, (_, s) async {
      final notes = s.value ?? const [];
      if (notes.isEmpty) return;
      final prefs = ref.read(prefsProvider.notifier);
      await showWhatsNew(context, notes);
      await prefs.set(D.seenVersion, notes.first.version);
    });
    ref.listen(subscriptionAlertProvider, (_, s) => _showSubscriptionAlerts(context, ref, s));
    // One asked for before there was a screen (Android: the tile's attempt, the app opened for it): asked once the first frame is up.
    if (ref.read(signInRequestProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) _askSignIn(context, ref, ref.read(signInRequestProvider));
      });
    }
    void openLink(LinkImport? link) {
      if (link == null) return;
      ref.read(deepLinkProvider.notifier).clear();
      unawaited(ref.read(nativeProvider).showWindow());
      importFromLink(context, ref, link);
    }

    ref.listen(deepLinkProvider, (_, link) => openLink(link));
    // One that came before there was a Shell (the app opened by it, or during the first-run page): opened once the first frame is up.
    if (ref.read(deepLinkProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) openLink(ref.read(deepLinkProvider));
      });
    }
    void openCommand(AppCommand? cmd) {
      if (cmd == null) return;
      ref.read(linkCommandProvider.notifier).clear();
      unawaited(runLinkCommand(context, ref, cmd));
    }

    ref.listen(linkCommandProvider, (_, cmd) => openCommand(cmd));
    if (ref.read(linkCommandProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) openCommand(ref.read(linkCommandProvider));
      });
    }
    void openFiles(List<String> paths) {
      if (paths.isEmpty) return;
      ref.read(openedFilesProvider.notifier).clear();
      importOpenedFiles(context, ref, paths);
    }

    ref.listen(openedFilesProvider, (_, paths) => openFiles(paths));
    // The same for files the app was opened with.
    if (ref.read(openedFilesProvider).isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) openFiles(ref.read(openedFilesProvider));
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
      // A scope: focus that a field or a closed page gives up stays inside it, where the keys are heard.
      child: FocusScope(
        autofocus: true,
        // Paste, on the pages about servers, imports the clipboard. A text field keeps its own paste, and an open dialog is not under here.
        onKeyEvent: (_, event) {
          if (toolPages.contains(nav.page) && isEscape(event)) {
            escape(() => leaveTool(ref));
            return KeyEventResult.handled;
          }
          final paste = SingleActivator(LogicalKeyboardKey.keyV, meta: mod == LogicalKeyboardKey.meta, control: mod == LogicalKeyboardKey.control, includeRepeats: false);
          if (!paste.accepts(event, HardwareKeyboard.instance)) return KeyEventResult.ignored;
          if (nav.page != Destination.home && nav.page != Destination.servers) return KeyEventResult.ignored;
          if (primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) return KeyEventResult.ignored;
          pasteAndImport(context, ref);
          return KeyEventResult.handled;
        },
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
                          current: settingsPages.contains(nav.page) ? Destination.general : nav.page,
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
