
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../../core/platform.dart' show isAndroid;
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/grid.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/describe.dart' show flagOf;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/pause.dart';
import '../../state/pool_exits.dart';
import '../../state/prefs.dart';
import '../../state/server_down.dart';
import '../../state/service_install.dart';
import '../../state/services.dart' show apiProvider, internetBlockedProvider, killAlwaysProvider, syncProvider;
import '../../state/services.dart' show autoModeRowsProvider;
import '../../store/database.dart' show AutoMode;
import '../../store/repository.dart' show AutoModeWithServers;
import '../more/warp_page.dart' show openWarp;
import '../servers/auto_select.dart' show autoModeLabel;
import '../servers/sign_in.dart';
import '../settings/kill_switch_section.dart' show showKillSwitch;
import '../settings/proxy_section.dart' show showConnectionMode;
import '../shared/actions.dart';
import '../shared/update_widgets.dart';
import 'exits_dialog.dart';
import 'home_widgets.dart';

/// Between one letter of the title and the next, as it rolls to another state.
const _titleStagger = Duration(milliseconds: 40);
const _copyDuration = Duration(milliseconds: 1500); // "Copied" stands

/// The address the world sees through the selected server, with the country of that address (not of the server: the two can differ, for
/// example behind a CDN or a gateway that exits elsewhere).
///
/// Looked up when the connection comes up or the server changes. Null for a pool, whose servers each have their own ([poolExitsProvider]).
/// Retries a few times, never on every connection poll.
/// Kept alive (not auto-disposed): leaving Home and coming back shows the address at once instead of looking it up again.
final exitIpProvider = FutureProvider<({String ip, String country, String provider})?>((ref) async {
  final phase = ref.watch(connectionProvider.select((c) => c.phase));
  ref.watch(prefsProvider.select((p) => p.get(D.selectedServer)));
  // The address follows the server Auto moves to. A pool has none to look up: its connections leave through several.
  ref.watch(effectiveServerIdProvider);
  if (ref.watch(_exitsByServerProvider)) return null;

  if (phase != Phase.on) return null;

  // A service with rev 34 looks it up itself and keeps it in its status, so the app has it the moment it opens. It is the answer only
  // while it is for the server the route is on; otherwise (or on an older service) the app asks.
  final kept = ref.watch(syncProvider.select((s) => s.status?.hasExit() == true ? (ip: s.status!.exit.ip, country: s.status!.exit.country, provider: s.status!.exit.provider, tunnel: s.status!.exit.tunnel) : (ip: '', country: '', provider: '', tunnel: '')));
  if (kept.ip.isNotEmpty && kept.tunnel == ref.read(effectiveServerIdProvider)) return (ip: kept.ip, country: kept.country, provider: kept.provider);

  for (var i = 0; i < 4; i++) {
    try {
      final result = await ref.read(apiProvider).exitIp();
      if (result.ip.isNotEmpty) return (ip: result.ip, country: result.country, provider: result.provider);
    } catch (_) {
      // Retry transient service or network failures.
    }

    await Future<void>.delayed(Duration(seconds: i + 1));
  }

  return null;
});

/// Whether the connections leave through several servers. With WARP after them they all leave through Cloudflare.
final _exitsByServerProvider = Provider<bool>((ref) => ref.watch(autoPooledProvider) && ref.watch(prefsProvider.select((p) => p.get(K.warp))) != 'after');

/// The first page: connection status, traffic, routing controls and latency.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _copied = false;
  Timer? _copyResetTimer;

  /// Handles the failed connection action.
  void _retry(BuildContext context) {
    switch (ref.read(connectionProvider).error) {
      case 'service_down' || 'service_old':
        ref.read(serviceInstallProvider.notifier).run();

      case 'needs_auth':
        final id = ref.read(prefsProvider).get(D.selectedServer);
        if (id.isNotEmpty) showSignIn(context, id);

      default:
        ref.read(connectionProvider.notifier).retry();
    }
  }

  Future<void> _copy(String ip) async {
    await Clipboard.setData(ClipboardData(text: ip));

    if (!mounted) return;

    _copyResetTimer?.cancel();

    setState(() => _copied = true);

    _copyResetTimer = Timer(_copyDuration, () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  void dispose() {
    _copyResetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);

    final conn = ref.watch(connectionProvider);
    final servers = ref.watch(serversProvider);
    final rules = ref.watch(rulesProvider);
    final profile = rules.profiles.where((p) => p.id == rules.profileId).firstOrNull ?? rules.profiles.firstOrNull;
    final server = servers.selected;

    final (proxyMode, wantsShare, kill) = ref.watch(prefsProvider.select((p) => (p.get(D.proxyMode), p.get(p.get(D.proxyMode) ? D.proxyLan : D.proxyShare), p.get(K.killSwitch))));
    final killAlways = ref.watch(killAlwaysProvider);
    final blocked = ref.watch(internetBlockedProvider);
    // Not one the service could not open (its port is taken).
    final sharing = wantsShare && ref.watch(syncProvider.select((s) => s.status?.proxyError ?? '')).isEmpty;

    final phase = conn.phase;
    final on = phase == Phase.on;
    final paused = phase == Phase.off ? ref.watch(pauseProvider) : null;
    final ip = ref.watch(exitIpProvider);
    // A pooled Auto mode spreads connections over its active set: Home names the mode and the set, not one server and one address.
    final pooled = on && ref.watch(autoPooledProvider);
    final autoGroup = ref.watch(prefsProvider.select((p) => p.get(D.autoGroup)));
    // Auto is on when a group is set: its chosen mode names the connection (a pool or a single server alike).
    final autoMode = !on || autoGroup.isEmpty
        ? null
        : (ref.watch(autoModeRowsProvider).value ?? const <AutoModeWithServers>[])
              .where((m) => m.mode.subscriptionId == (autoGroup == '-' ? null : autoGroup) && m.mode.chosen)
              .firstOrNull;
    final byServer = on && ref.watch(_exitsByServerProvider);
    final exits = byServer ? ref.watch(poolExitsProvider) : const PoolExits();
    final first = exits.known.firstOrNull;
    final poolText = pooled ? l.serverCount(servers.autoActive.length) : null;

    final title = switch (phase) {
      Phase.on => l.homeConnected,
      Phase.connecting => l.homeConnecting,
      _ => paused == null ? l.homeNotConnected : l.homePaused,
    };

    final needsAuth = conn.error == 'needs_auth';

    final pill = switch (phase) {
      Phase.on => (autoMode == null ? l.pillProtected : autoModeLabel(l, autoMode.mode), c.success),
      Phase.connecting => (l.pillEstablishing, c.accent),
      Phase.off when blocked => (l.pillBlocked, c.danger),
      Phase.off => (l.pillUnprotected, c.warning),
      // No sign-in: the dialog asks for one; cancelled, nothing failed, the VPN is only not on yet.
      Phase.failed when needsAuth => (l.pillUnprotected, c.warning),
      Phase.failed => (conn.error == 'auth_refused' ? l.pillSignInRejected : l.pillFailed, c.danger),
    };

    final down = ref.watch(serverDownProvider);
    final alert = switch ((phase, conn.error)) {
      (Phase.failed, 'needs_auth' || 'no_server') => null,
      (Phase.failed, 'auth_refused') => l.signInRejected,
      (Phase.failed, 'service_down') => l.homeServiceDown,
      (Phase.failed, 'service_old') => l.homeServiceOld,
      (Phase.failed, _) => l.homeFailed,
      (Phase.connecting, 'warp_down') => l.homeWarpDown,
      (Phase.connecting, 'no_answer') => l.homeNoAnswer,
      (Phase.connecting, 'no_internet') => l.homeNoInternet,
      (Phase.on, _) when down != null => down.auto ? l.serverDownAuto(down.name) : l.serverDownMsg(down.name),
      _ => null,
    };

    final ipText = !on
        ? '—'
        : byServer
        ? first?.ip ?? (autoMode?.mode.strategy == 'round_robin' ? l.exitIpVariesByConnection : l.exitIpVariesBySite)
        : ip.when(
      // Null after the retries all failed: the lookup is not repeated on every visit, so say so instead of looking forever.
      data: (value) => value?.ip ?? '—',
      loading: () => l.lookingUp,
      error: (_, _) => '—',
    );

    // One address of all of them is there to copy, as a single server's is; else the row opens the list.
    final canCopy = on && (byServer ? exits.single : ip.hasValue && ip.value != null);

    final modeTile = NavTile(
      title: proxyMode ? l.modeProxy : l.modeTun,
      note: sharing ? l.modeShared : (proxyMode ? l.modeProxyNote : l.modeTunNote),
      icon: proxyMode ? LucideIcons.waypoints : (isAndroid ? LucideIcons.smartphone : LucideIcons.laptop), // all of this device
      tone: proxyMode ? c.tagPink : c.accent,
      onTap: () => showConnectionMode(context),
    );
    final killTile = NavTile(
      title: l.killSwitch,
      note: !kill ? l.off : (proxyMode ? l.killSwitchProxyNote : (killAlways ? l.killSwitchTileAlways : l.killSwitchTileDrops)),
      icon: kill && !proxyMode ? LucideIcons.shieldCheck : LucideIcons.shieldOff,
      tone: kill && !proxyMode ? c.success : c.inkSecondary,
      onTap: () => showKillSwitch(context),
    );

    return SprPageScaffold(
      centerVertically: true,
      maxWidth: kDashboardMax,
      header: context.isCompact ? _phoneHeader(context, l) : null,
      children: [
        const UpdateBanner(),
        LayoutBuilder(
          builder: (context, box) {
            final stacked = box.maxWidth < kCardRowMin;
            return SprGrid(
              children: [
                SprSpan(
                  child: _hero(
                    context,
                    stacked: stacked,
                    // A row of three or two needs the room; past it the names in it get some of what there is.
                    detailsWidth: (box.maxWidth * .4).clamp(220.0, 360.0),
                    phase: phase,
                    title: title,
                    pill: pill,
                    showLatency: on && !pooled,
                    alert: alert,
                    error: conn.error,
                    since: conn.since,
                    paused: paused,
                    server: server,
                    poolText: poolText,
                    ipText: ipText,
                    profileName: profile?.name ?? '',
                    canCopy: canCopy,
                    ip: byServer ? first?.ip : ip.value?.ip,
                    exitFlag: flagOf((byServer ? first?.country : ip.value?.country) ?? ''),
                    exitNetwork: (byServer ? first?.provider : ip.value?.provider) ?? '',
                    exits: exits,
                    autoMode: autoMode?.mode,
                  ),
                ),
                SprSpan(wide: 4, narrow: 2, child: SpeedCard(download: true, live: on)),
                SprSpan(wide: 4, narrow: 2, child: SpeedCard(download: false, live: on)),
                // One under the other beside the speeds, or a row of their own.
                if (stacked) ...[
                  SprSpan(narrow: 2, child: modeTile),
                  SprSpan(narrow: 2, child: killTile),
                ] else
                  SprSpan(
                    wide: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: SprGrid.gutterOf(box.maxWidth),
                      children: [Expanded(child: modeTile), Expanded(child: killTile)],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  /// A phone's title bar: the app's icon and name, centered. Adding servers is the Servers page's.
  Widget _phoneHeader(BuildContext context, AppL10n l) => SizedBox(
        height: 44,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(Radii.row), child: Image.asset('assets/app_icon.png', width: 32, height: 32)),
            const SizedBox(width: Space.s),
            Flexible(child: Text(l.appName, style: wordmark(context.c.ink), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
      );

  Widget _hero(
      BuildContext context, {
        required bool stacked,
        required double detailsWidth,
        required Phase phase,
        required String title,
        required (String, Color) pill,
        required bool showLatency,
        required String? alert,
        required String? error,
        required DateTime? since,
        required DateTime? paused,
        required Server? server,
        required String? poolText,
        required String ipText,
        required String profileName,
        required bool canCopy,
        required String? ip,
        required String exitFlag,
        required String exitNetwork,
        required PoolExits exits,
        required AutoMode? autoMode,
      }) {
    final c = context.c;
    final l = AppL10n.of(context);
    final on = phase == Phase.on;
    final noServers = ref.watch(serversProvider).servers.isEmpty;

    const chevron = SprChevron(size: IconSize.s);
    final t = context.t;

    final status = Row(
      children: [
        PowerButton(phase: phase, onPressed: () => toggleConnection(context, ref)),
        const SizedBox(width: Space.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SprPill.status(pill.$1, tone: pill.$2, blink: phase == Phase.connecting),
              const SizedBox(height: Space.tight),
              _buildTitle(title, t.display.copyWith(color: c.ink)),
              const SizedBox(height: Space.xs),
              // One line, there in every state, so that the card is as high in all of them.
              SizedBox(
                height: t.body.fontSize! * t.body.height! + t.body.growth(context) + Space.xs,
                child: _metadataSwitcher(
                  child: on
                      ? _meta(const ValueKey('on'), LucideIcons.clock, SessionClock(since: since), showLatency ? const LatencyBadge() : null)
                      : paused != null
                      ? _meta(
                          const ValueKey('paused'),
                          LucideIcons.pause,
                          SessionClock(since: since, until: paused),
                          SprPressable(
                            onTap: () => ref.read(pauseProvider.notifier).end(),
                            semanticLabel: l.stayOff,
                            builder: (context, hover, _, focused) => focusRing(context, focused, Text(l.stayOff, style: t.bodyStrong.copyWith(color: c.accentText, decoration: hover ? TextDecoration.underline : null)), radius: Radii.control),
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey('none')),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    // Several countries: their flags say more than one address of them would.
    final countries = exits.countries;
    final details = AnimatedContainer(
      duration: Motion.medium,
      width: stacked ? null : detailsWidth,
      decoration: BoxDecoration(
        // Over the green connected tint the translucent inset reads muddy gray-green: a clean surface reads better.
        color: on ? c.surface : Color.alphaBlend(c.inset, c.surface),
        borderRadius: BorderRadius.circular(Radii.panel),
        border: Border.all(color: c.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _hoverRow(
            onTap: () {
              ref.read(navProvider.notifier).go(Destination.servers);
            },
            child: DetailRow(
              label: l.homeServer,
              // With no server at all the row invites adding one (a tap goes to the Servers tab either way).
              value: poolText ?? server?.name ?? (noServers ? l.addNewServer : l.noneSelected),
              icon: noServers ? LucideIcons.plus : LucideIcons.server,
              tone: noServers ? c.accent : c.inkSecondary,
              trailing: chevron,
            ),
          ),
          const SprHairline(),
          _hoverRow(
            onTap: canCopy ? () => _copy(ip!) : exits.known.isNotEmpty ? () => showPoolExits(context, autoMode) : null,
            childFor: (hover) => DetailRow(
              label: _copied ? l.copied : (hover && canCopy ? l.clickToCopy : l.exitIp),
              value: countries.length > 1 ? l.exitIpCount(exits.known.length) : ipText,
              flags: countries.length > 1 ? [for (final x in countries) flagOf(x)] : const [],
              icon: countries.length > 1 ? LucideIcons.globe : null,
              mono: on && (canCopy || exits.known.isNotEmpty),
              more: exits.known.length - 1,
              trailing: exits.known.isNotEmpty && !canCopy ? chevron : null,
              badge: on && exitFlag.isNotEmpty ? exitFlag : null,
              network: on ? exitNetwork : '',
              tone: c.inkSecondary,
              skeleton: !on,
            ),
          ),
          // A phone has the Routing page one tap away in the bar; here the row would only be one too many.
          if (!context.isCompact && profileName.isNotEmpty) ...[
            const SprHairline(),
            _hoverRow(
              onTap: () => ref.read(navProvider.notifier).go(Destination.routing),
              child: DetailRow(
                label: l.routing,
                value: profileName,
                icon: LucideIcons.gitBranch,
                tone: c.inkSecondary,
                trailing: chevron,
              ),
            ),
          ],
        ],
      ),
    );

    return SprCard(
      radius: Radii.hero,
      tone: on ? c.success : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (stacked) ...[
            status,
            const SizedBox(height: Space.m),
            details,
          ] else
            Row(
              children: [
                Expanded(child: status),
                const SizedBox(width: Space.l),
                details,
              ],
            ),
          // Slides out from under the card's content, and back.
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, a) => SizeTransition(sizeFactor: a, alignment: Alignment.bottomCenter, child: FadeTransition(opacity: a, child: child)),
            child: alert == null
                ? const SizedBox(width: double.infinity)
                : Padding(key: ValueKey(alert), padding: const EdgeInsets.only(top: Space.l), child: _alert(context, alert, phase: phase, error: error)),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(String title, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: SprRollText(
      title,
      style: style,
      options: const TextRollerOptions(motion: CurveMotion(time: Motion.medium), stagger: _titleStagger),
    ),
  );

  /// The line under the title: how long, and one thing beside it. Smaller where it does not fit.
  Widget _meta(Key key, IconData icon, Widget clock, Widget? beside) => FittedBox(
    key: key,
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: IconSize.s, color: context.c.inkSecondary),
        const SizedBox(width: Space.tight),
        clock,
        if (beside != null) ...[const SizedBox(width: Space.m), beside],
      ],
    ),
  );

  /// Why it isn't connected, or that the server doesn't answer, across the card, with what can be done about it.
  Widget _alert(BuildContext context, String text, {required Phase phase, required String? error}) {
    final l = AppL10n.of(context);
    final failed = phase == Phase.failed;
    final noAnswer = phase == Phase.on || error == 'no_answer';
    final down = noAnswer ? ref.read(serverDownProvider) : null;
    return SprAlert(
      text,
      error: failed,
      icon: error == 'no_internet' ? LucideIcons.wifiOff : LucideIcons.triangleAlert,
      actions: [
        if (error == 'warp_down') (l.homeWarpSettings, () => openWarp(context, ref)),
        if (down != null && down.auto) (l.serverDownSwitch, () => ref.read(serversProvider.notifier).selectAuto(down.groupId)),
        if (noAnswer) (l.goToServers, () => ref.read(navProvider.notifier).go(Destination.servers)),
        // The engine's own message, for whoever needs the reason: the codes the app words itself have none.
        if (failed && error != null && !const {'auth_refused', 'service_down', 'service_old', 'failed'}.contains(error)) (l.details, () => _details(context, error)),
        if (failed) (error == 'service_down' ? l.serviceInstall : (error == 'service_old' ? l.serviceUpdate : l.retry), () => _retry(context)),
      ],
    );
  }

  void _details(BuildContext context, String error) => showAppDialog<void>(context, (_) {
    final l = AppL10n.of(context);
    return SprDialog(
      title: l.pillFailed,
      width: 480,
      actions: [
        SprButton(l.copy, onPressed: () => Clipboard.setData(ClipboardData(text: error))),
        SprButton(l.close, kind: SprButtonKind.solid, onPressed: () => Navigator.pop(context)),
      ],
      child: SelectableText(error, style: context.t.mono.copyWith(color: context.c.ink)),
    );
  });

  Widget _metadataSwitcher({required Widget child}) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: Motion.medium,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: _fadeSlideTransition,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: AlignmentDirectional.centerStart,
            clipBehavior: Clip.none,
            children: [
              ...previousChildren,
              ?currentChild,
            ],
          );
        },
        child: child,
      ),
    );
  }

  Widget _fadeSlideTransition(Widget child, Animation<double> animation) {
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(animation);

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }

  Widget _hoverRow({
    required VoidCallback? onTap,
    Widget? child,
    Widget Function(bool hover)? childFor,
  }) {
    return SprPressable(
      onTap: onTap,
      builder: (context, hover, pressed, focused) => focusRing(
        context,
        focused,
        AnimatedContainer(
          duration: Motion.fast,
          color: pressed ? context.c.control : (hover ? context.c.hover : context.c.hover.clear),
          child: childFor?.call(hover) ?? child,
        ),
      ),
    );
  }
}
