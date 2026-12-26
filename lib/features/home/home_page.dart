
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
import '../../core/widgets/page_scaffold.dart';
import '../../domain/describe.dart' show flagOf;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/pause.dart';
import '../../state/pool_exits.dart';
import '../../state/prefs.dart';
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

const _metadataDuration = Duration(milliseconds: 280);
const _titleDuration = Duration(milliseconds: 300);
const _copyDuration = Duration(milliseconds: 1500);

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

    final subtitle = switch (phase) {
      Phase.on => null,
      Phase.off => null,
      Phase.failed => switch (conn.error) {
        'needs_auth' => null,
        'auth_refused' => l.signInRejected,
        'service_down' => l.serviceStopped,
        'service_old' => l.serviceOld,
        'no_server' => null,
        // The badge above says it failed, and the engine's own message says nothing to a person: only Retry follows.
        _ => '',
      },
      Phase.connecting => conn.error == 'warp_down' ? l.homeWarpDown : null,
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

    return HomeIdle(
      idle: !on,
      child: SprPageScaffold(
        centerVertically: true,
        header: context.isCompact ? _phoneHeader(context, l) : null,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 630;
              final stacked = box.maxWidth < kCardRowMin;

              final hero = _hero(
                context,
                wide: wide,
                stacked: stacked,
                phase: phase,
                title: title,
                pill: pill,
                showLatency: on && !pooled,
                subtitle: subtitle,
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
              );

              final speed = Row(
                children: [
                  Expanded(
                    child: SpeedCard(download: true, live: on),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SpeedCard(download: false, live: on),
                  ),
                ],
              );

              // Beside the speed cards the mode and the kill switch sit one under the other, narrower in a smaller window; where the hero stacks too, they
              // share a row under them.
              final modeTile = NavTile(
                title: proxyMode ? l.modeProxy : l.modeTun,
                note: sharing ? l.modeShared : (proxyMode ? l.modeProxyNote : l.modeTunNote),
                icon: proxyMode ? LucideIcons.waypoints : (isAndroid ? LucideIcons.smartphone : LucideIcons.laptop), // all of this device
                tone: proxyMode ? c.violet : c.success,
                noteIcon: sharing ? LucideIcons.share2 : null,
                onTap: () => showConnectionMode(context),
              );
              final killTile = NavTile(
                title: l.killSwitch,
                note: !kill ? l.off : (proxyMode ? l.killSwitchProxyNote : (killAlways ? l.killSwitchTileAlways : l.killSwitchTileDrops)),
                icon: kill && !proxyMode ? LucideIcons.shieldCheck : LucideIcons.shieldOff,
                tone: kill && !proxyMode ? c.success : c.inkSecondary,
                onTap: () => showKillSwitch(context),
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const UpdateBanner(),
                  hero,
                  const SizedBox(height: 14),
                  if (!stacked)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: speed),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: (box.maxWidth * .3).clamp(164.0, 230.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: modeTile),
                                const SizedBox(height: 12),
                                Expanded(child: killTile),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    speed,
                    const SizedBox(height: 12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: modeTile),
                          const SizedBox(width: 12),
                          Expanded(child: killTile),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// A phone's title bar: the app's icon and name, centered. Adding servers is the Servers page's.
  Widget _phoneHeader(BuildContext context, AppL10n l) => SizedBox(
        height: 44,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset('assets/app_icon.png', width: 34, height: 34)),
            const SizedBox(width: 8),
            Flexible(child: Text(l.appName, style: fontStyle(22, 800, context.c.ink, -0.3), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
      );

  Widget _hero(
      BuildContext context, {
        required bool wide,
        required bool stacked,
        required Phase phase,
        required String title,
        required (String, Color) pill,
        required bool showLatency,
        required String? subtitle,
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

    final chevron = SprChevron(
      size: 14,
      color: c.inkSecondary.withValues(alpha: 0.6),
    );

    final powerSize = wide ? 88.0 : 84.0;

    final status = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PowerButton(
          phase: phase,
          size: powerSize,
          onPressed: () => toggleConnection(context, ref),
        ),
        SizedBox(width: wide ? 6 : 0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // As tall as the power button's circle, and level with it: the button's box has 14 px of room for its ring around the circle.
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: SizedBox(
                height: powerSize - 8, // 4 px less at the top and bottom than the button: the header stays level, the timer comes closer
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SprStatusPill(
                        text: pill.$1,
                        tone: pill.$2,
                        blink: phase == Phase.connecting,
                      ),
                      const SizedBox(height: 6),
                      // Shrinks when the pill leaves it less room: Persian text and larger system text are taller.
                      Flexible(child: _buildTitle(title, wide, c)),
                    ],
                  ),
                ),
              ),
              ),

              // Metadata stays below the centered header.
              const SizedBox(height: 0),

              SizedBox(
                height: 20,
                child: _metadataSwitcher(
                  child: on || paused != null
                      ? Row(
                    key: ValueKey(on ? 'clock-visible' : 'clock-paused'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        on ? LucideIcons.clock : LucideIcons.pause,
                        size: 14,
                        color: c.inkSecondary,
                      ),
                      const SizedBox(width: 8),
                      SessionClock(since: since, until: on ? null : paused),
                    ],
                  )
                      : const SizedBox.shrink(
                    key: ValueKey('clock-hidden'),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 20,
                child: _metadataSwitcher(
                  child: showLatency
                      ? const Align(alignment: AlignmentDirectional.centerStart, child: LatencyBadge(key: ValueKey('latency-badge')))
                      : paused != null
                      ? SprPressable(
                    key: const ValueKey('stay-off'),
                    onTap: () => ref.read(pauseProvider.notifier).end(),
                    semanticLabel: l.stayOff,
                    builder: (_, hover, _, _) => Text(l.stayOff, style: fontStyle(14, 600, c.accent).copyWith(decoration: hover ? TextDecoration.underline : null)),
                  )
                      : subtitle == null
                      ? const SizedBox.shrink(
                    key: ValueKey('subtitle-hidden'),
                  )
                      : _buildSubtitle(
                    subtitle: subtitle,
                    phase: phase,
                    error: error,
                    context: context,
                    l: l,
                    c: c,
                  ),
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
      duration: const Duration(milliseconds: 400),
      width: stacked ? null : (wide ? 250 : 220),
      decoration: BoxDecoration(
        // Over the green connected tint the translucent inset reads muddy gray-green: a clean surface reads better.
        color: on ? c.surface.withValues(alpha: 0.7) : c.inset,
        borderRadius: BorderRadius.circular(16),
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
              tone: noServers ? c.accent : c.success,
              trailing: chevron,
            ),
          ),
          const SprHairline(),
          _hoverRow(
            onTap: canCopy ? () => _copy(ip!) : exits.known.isNotEmpty ? () => showPoolExits(context, autoMode) : null,
            childFor: (hover) => DetailRow(
              label: _copied ? l.copied : (hover && canCopy ? l.clickToCopy : l.exitIp),
              value: countries.length > 1 ? l.exitIpCount(exits.known.length) : ipText,
              flags: countries.length > 1 ? [for (final x in countries.take(4)) flagOf(x)] : const [],
              icon: countries.length > 1 ? LucideIcons.globe : null,
              mono: on && (canCopy || exits.known.isNotEmpty),
              more: exits.known.length - 1,
              trailing: exits.known.isNotEmpty && !canCopy ? chevron : null,
              badge: on && exitFlag.isNotEmpty ? exitFlag : null,
              network: on ? exitNetwork : '',
              tone: c.accent,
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

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      padding: EdgeInsets.all(wide ? 20 : 16),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          c.success.withValues(alpha: on ? 0.07 : 0),
          c.surface,
        ),
        borderRadius: BorderRadius.circular(Radii.hero),
        border: Border.all(
          color: on ? c.success.withValues(alpha: 0.3) : c.hairline,
        ),
      ),
      child: stacked
          ? Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          status,
          const SizedBox(height: 16),
          details,
        ],
      )
          : Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: status),
          const SizedBox(width: 20),
          details,
        ],
      ),
    );
  }

  Widget _buildTitle(String title, bool wide, AppColors c) {
    return FittedBox(
      child: SprRollText(
        title,
        style: fontStyle(wide ? 30 : 28, 700, c.ink),
        options: TextRollerOptions(
          motion: CurveMotion(time: _titleDuration),
          stagger: const Duration(milliseconds: 40),
        ),
      ),
    );
  }

  Widget _buildSubtitle({
    required String subtitle,
    required Phase phase,
    required String? error,
    required BuildContext context,
    required AppL10n l,
    required AppColors c,
  }) {
    final failed = phase == Phase.failed;
    final retryLabel =
    error == 'service_down' ? l.serviceInstall : (error == 'service_old' ? l.serviceUpdate : l.retry);

    return Row(
      key: ValueKey((subtitle, failed, error)),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (subtitle.isNotEmpty)
          Flexible(
            child: Text(
              subtitle,
              style: fontStyle(14, 400, c.inkSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (error == 'warp_down') ...[
          const SizedBox(width: 10),
          SprPressable(
            onTap: () => openWarp(context, ref),
            semanticLabel: l.homeWarpSettings,
            builder: (_, hover, _, _) => Text(
              l.homeWarpSettings,
              style: fontStyle(14, 600, c.accent).copyWith(decoration: hover ? TextDecoration.underline : null),
            ),
          ),
        ],
        if (failed) ...[
          if (subtitle.isNotEmpty) const SizedBox(width: 10),
          SprPressable(
            onTap: () => _retry(context),
            semanticLabel: retryLabel,
            builder: (_, hover, _, _) => Text(
              retryLabel,
              style: fontStyle(14, 600, c.accent).copyWith(
                decoration: hover ? TextDecoration.underline : null,
              ),
            ),
          ),
          // The engine's own message, for whoever needs the reason: the codes the app words itself have none.
          if (error != null && !const {'needs_auth', 'auth_refused', 'service_down', 'service_old', 'no_server', 'failed'}.contains(error)) ...[
            const SizedBox(width: 14),
            SprPressable(
              onTap: () => showAppDialog<void>(
                context,
                (_) => SprDialog(
                  title: l.pillFailed,
                  width: 480,
                  actions: [
                    SprButton(l.copy, onPressed: () => Clipboard.setData(ClipboardData(text: error))),
                    SprButton(l.close, kind: SprButtonKind.solid, onPressed: () => Navigator.pop(context)),
                  ],
                  child: SelectableText(error, style: AppText.mono(12, 500).copyWith(color: c.ink)),
                ),
              ),
              semanticLabel: l.details,
              builder: (_, hover, _, _) => Text(
                l.details,
                style: fontStyle(14, 600, c.inkSecondary).copyWith(decoration: hover ? TextDecoration.underline : null),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _metadataSwitcher({required Widget child}) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: _metadataDuration,
        reverseDuration: const Duration(milliseconds: 220),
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
      builder: (context, hover, _, _) => AnimatedContainer(
        duration: kMed,
        color: hover ? context.c.hover : Colors.transparent,
        child: childFor?.call(hover) ?? child,
      ),
    );
  }
}
