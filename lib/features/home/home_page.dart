
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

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
import '../../state/prefs.dart';
import '../../state/services.dart' show apiProvider, installerProvider;
import '../servers/add_flow.dart' show canScanQr, scanQrAndImport, showAddServers;
import '../servers/sign_in.dart';
import '../shared/actions.dart';
import 'home_widgets.dart';

const _metadataDuration = Duration(milliseconds: 280);
const _titleDuration = Duration(milliseconds: 300);
const _copyDuration = Duration(milliseconds: 1500);

/// The address the world sees through the selected server, with the country of that address (not of the server: the two can differ, for
/// example behind a CDN or a gateway that exits elsewhere).
///
/// Looked up when the connection comes up or the server changes.
/// Retries a few times, never on every connection poll.
/// Kept alive (not auto-disposed): leaving Home and coming back shows the address at once instead of looking it up again.
final exitIpProvider = FutureProvider<({String ip, String country})?>((ref) async {
  final phase = ref.watch(connectionProvider.select((c) => c.phase));
  ref.watch(prefsProvider.select((p) => p.get(D.selectedServer)));

  if (phase != Phase.on) return null;

  for (var i = 0; i < 4; i++) {
    try {
      final result = await ref.read(apiProvider).exitIp();
      if (result.ip.isNotEmpty) return (ip: result.ip, country: result.country);
    } catch (_) {
      // Retry transient service or network failures.
    }

    await Future<void>.delayed(Duration(seconds: i + 1));
  }

  return null;
});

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
      case 'service_down':
        ref.read(installerProvider).install();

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
    final server = servers.selected;
    final rules = ref.watch(rulesProvider);
    final smartWanted = ref.pref(K.smartSelect);

    final phase = conn.phase;
    final on = phase == Phase.on;
    final ip = ref.watch(exitIpProvider);

    final title = switch (phase) {
      Phase.on => l.homeConnected,
      Phase.connecting => l.homeConnecting,
      _ => l.homeNotConnected,
    };

    final needsAuth = conn.error == 'needs_auth';

    final pill = switch (phase) {
      Phase.on => (l.pillProtected, c.success),
      Phase.connecting => (l.pillEstablishing, c.accent),
      Phase.off => (l.pillUnprotected, c.warning),
      Phase.failed => (
      needsAuth ? l.pillNeedsSignIn : l.pillFailed,
      c.danger,
      ),
    };

    final subtitle = switch (phase) {
      Phase.on => server?.protocol ?? l.secured,
      Phase.off => null,
      Phase.failed => switch (conn.error) {
        'needs_auth' => l.pillNeedsSignIn,
        'service_down' => l.serviceStopped,
        'service_old' => l.serviceOld,
        'no_server' => null,
        // The badge above says it failed, and the engine's own message says nothing to a person: only Retry follows.
        _ => '',
      },
      Phase.connecting => null,
    };

    final defaultText = switch (rules.defaultAction) {
      RuleAction.direct => l.actionDirect,
      RuleAction.block => l.actionBlock,
      RuleAction.tunnel =>
      servers.servers
          .where((s) => s.id == rules.defaultServerId)
          .map((s) => s.name)
          .firstOrNull ??
          l.activeServer,
      RuleAction.none => l.activeServer,
    };

    final ipText = !on
        ? '—'
        : ip.when(
      // Null after the retries all failed: the lookup is not repeated on every visit, so say so instead of looking forever.
      data: (value) => value?.ip ?? '—',
      loading: () => l.lookingUp,
      error: (_, _) => '—',
    );

    final canCopy = on && ip.hasValue && ip.value != null;

    return HomeIdle(
      idle: !on,
      child: PageScaffold(
        centerVertically: true,
        header: context.isCompact ? _phoneHeader(context, l) : null,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 630;
              final stacked = box.maxWidth < 540;

              final hero = _hero(
                context,
                wide: wide,
                stacked: stacked,
                phase: phase,
                title: title,
                pill: pill,
                subtitle: subtitle,
                error: conn.error,
                since: conn.since,
                server: server,
                ipText: ipText,
                canCopy: canCopy,
                ip: ip.value?.ip,
                exitFlag: flagOf(ip.value?.country ?? ''),
                defaultText: defaultText,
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

              final switches = IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: ProfileTile(idle: !on)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatusTile(
                        title: l.autoSelect,
                        icon: LucideIcons.zap,
                        tone: c.accent,
                        value: smartWanted && on,
                        idle: !on,
                        enabled: servers.servers.isNotEmpty,
                        tooltip: l.autoSelectHint,
                        onChanged: () => setAutoSelect(
                          ref,
                          !(smartWanted && on),
                        ),
                      ),
                    ),
                  ],
                ),
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  hero,
                  const SizedBox(height: 14),
                  if (wide)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                speed,
                                const SizedBox(height: 12),
                                switches,
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 230,
                            child: LatencyCard(
                              connected: on,
                              fill: true,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    speed,
                    const SizedBox(height: 14),
                    switches,
                    const SizedBox(height: 14),
                    LatencyCard(
                      connected: on,
                      compact: true,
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

  /// A phone's title bar: Scan QR on the left (phones only), the app's icon and name in the middle, Add on the right (phones only; a window that is
  /// merely narrow keeps an empty slot so the title stays centered).
  Widget _phoneHeader(BuildContext context, AppL10n l) {
    final c = context.c;
    // Physical sides in every language: Scan on the left, Add on the right (a right-to-left layout would swap them).
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
      children: [
        canScanQr
            ? RoundButton(icon: LucideIcons.scanLine, tooltip: l.addScanQr, onPressed: () => scanQrAndImport(context, ref))
            : const SizedBox(width: 34),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(borderRadius: BorderRadius.circular(7), child: Image.asset('assets/app_icon.png', width: 26, height: 26)),
              const SizedBox(width: 8),
              Flexible(child: Text(l.appName, style: AppText.title.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
        RoundButton(icon: LucideIcons.plus, tooltip: l.addServers, onPressed: () => showAddServers(context, ref)),
      ],
    ));
  }

  Widget _hero(
      BuildContext context, {
        required bool wide,
        required bool stacked,
        required Phase phase,
        required String title,
        required (String, Color) pill,
        required String? subtitle,
        required String? error,
        required DateTime? since,
        required Server? server,
        required String ipText,
        required bool canCopy,
        required String? ip,
        required String exitFlag,
        required String defaultText,
      }) {
    final c = context.c;
    final l = AppL10n.of(context);
    final on = phase == Phase.on;

    final chevron = Icon(
      LucideIcons.chevronRight,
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
                padding: const EdgeInsets.only(top: 14),
                child: SizedBox(
                height: powerSize,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      StatusPill(
                        text: pill.$1,
                        tone: pill.$2,
                        blink: phase == Phase.connecting,
                      ),
                      const SizedBox(height: 6),
                      _buildTitle(title, wide, c),
                    ],
                  ),
                ),
              ),
              ),

              // Metadata stays below the centered header.
              const SizedBox(height: 4),

              SizedBox(
                height: 20,
                child: _metadataSwitcher(
                  child: on
                      ? Row(
                    key: const ValueKey('clock-visible'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.clock,
                        size: 14,
                        color: c.inkSecondary,
                      ),
                      const SizedBox(width: 8),
                      SessionClock(since: since),
                    ],
                  )
                      : const SizedBox.shrink(
                    key: ValueKey('clock-hidden'),
                  ),
                ),
              ),

              const SizedBox(height: 4),

              SizedBox(
                height: 20,
                child: _metadataSwitcher(
                  child: subtitle == null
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

    final details = AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: stacked ? null : 250,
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
              value: server?.name ?? l.noneSelected,
              badge: server?.flag,
              tone: c.success,
              trailing: chevron,
            ),
          ),
          const Hairline(),
          _hoverRow(
            onTap: canCopy ? () => _copy(ip!) : null,
            childFor: (hover) => DetailRow(
              label: _copied ? l.copied : (hover && canCopy ? l.clickToCopy : l.exitIp),
              value: ipText,
              mono: on && canCopy,
              badge: on && exitFlag.isNotEmpty ? exitFlag : null,
              tone: c.accent,
              skeleton: !on,
            ),
          ),
          // A phone shows the default route on the Routing page, one tap away in the bar; here it is only a row too many.
          if (!context.isCompact) ...[
            const Hairline(),
            _hoverRow(
              onTap: () {
                ref.read(navProvider.notifier).go(Destination.routing);
              },
              child: DetailRow(
                label: l.defaultRoute,
                value: defaultText,
                icon: LucideIcons.gitBranch,
                tone: c.violet,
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

  Widget _buildTitle(String title, bool wide, dynamic c) {
    return FittedBox(
      child: TextRoller(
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
    required dynamic c,
  }) {
    final failed = phase == Phase.failed;
    final retryLabel =
    error == 'service_down' ? l.serviceInstall : l.retry;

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
        if (failed) ...[
          if (subtitle.isNotEmpty) const SizedBox(width: 10),
          Pressable(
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
          if (error != null && !const {'needs_auth', 'service_down', 'service_old', 'no_server', 'failed'}.contains(error)) ...[
            const SizedBox(width: 14),
            Pressable(
              onTap: () => showAppDialog<void>(
                context,
                (_) => AppDialog(
                  title: l.pillFailed,
                  width: 480,
                  actions: [
                    AppButton(l.copy, onPressed: () => Clipboard.setData(ClipboardData(text: error))),
                    AppButton(l.close, kind: ButtonKind.solid, onPressed: () => Navigator.pop(context)),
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
              if (currentChild != null) currentChild,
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
    return Pressable(
      onTap: onTap,
      builder: (context, hover, _, _) => AnimatedContainer(
        duration: kMed,
        color: hover ? context.c.hover : Colors.transparent,
        child: childFor?.call(hover) ?? child,
      ),
    );
  }
}
