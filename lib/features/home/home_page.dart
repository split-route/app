import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../../state/services.dart' show apiProvider, installerProvider;
import '../servers/sign_in.dart';
import '../shared/actions.dart';
import 'home_widgets.dart';

/// The address the world sees through the selected server, asked of the service (which asks a fixed address through the
/// tunnel and returns only an address and a country). Looked up when the connection comes up or the server changes, with a few
/// tries, never on every poll.
final exitIpProvider = FutureProvider.autoDispose<String?>((ref) async {
  final phase = ref.watch(connectionProvider.select((c) => c.phase));
  ref.watch(prefsProvider.select((p) => p.get(D.selectedServer)));
  if (phase != Phase.on) return null;
  for (var i = 0; i < 4; i++) {
    try {
      final r = await ref.read(apiProvider).exitIp();
      if (r.ip.isNotEmpty) return r.ip;
    } catch (_) {}
    await Future<void>.delayed(Duration(seconds: 1 + i));
  }
  return null;
});

/// The first page: the connection, the speed now, the Routing and Auto Select switches and a latency test.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _copied = false;

  /// What the failed state's link does: install the service when it is missing, ask for the sign-in when that is what is wanted,
  /// try again otherwise.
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
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _copied = false);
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

    final title = switch (phase) { Phase.on => l.homeConnected, Phase.connecting => l.homeConnecting, _ => l.homeNotConnected };
    final needsAuth = conn.error == 'needs_auth';
    final pill = switch (phase) {
      Phase.on => (l.pillProtected, c.success),
      Phase.connecting => (l.pillEstablishing, c.accent),
      Phase.off => (l.pillUnprotected, c.warning),
      Phase.failed => (needsAuth ? l.pillNeedsSignIn : l.pillFailed, c.danger),
    };
    final subtitle = switch (phase) {
      Phase.on => server?.protocol ?? l.secured,
      Phase.off => servers.servers.isEmpty ? l.addServerFirst : null,
      Phase.failed => switch (conn.error) { 'needs_auth' => l.pillNeedsSignIn, 'service_down' => l.serviceStopped, 'service_old' => l.serviceOld, 'no_server' => l.addServerFirst, final String other => other, _ => l.pillFailed },
      Phase.connecting => null,
    };
    final defaultText = switch (rules.defaultAction) {
      RuleAction.direct => l.actionDirect,
      RuleAction.block => l.actionBlock,
      RuleAction.tunnel => servers.servers.where((s) => s.id == rules.defaultServerId).map((s) => s.name).firstOrNull ?? l.activeServer,
      RuleAction.none => l.activeServer, // the default route has no "no action": it goes through the active server
    };
    final ipText = !on ? '—' : ip.when(data: (v) => v ?? l.lookingUp, loading: () => l.lookingUp, error: (_, _) => '—');
    final canCopy = on && ip.hasValue && ip.value != null;

    return HomeIdle(
      idle: !on,
      child: PageScaffold(
        centerVertically: true,
        children: [
          LayoutBuilder(builder: (context, box) {
            final wide = box.maxWidth >= 630;
            // A phone: the server box goes under the connection instead of beside it.
            final stacked = box.maxWidth < 540;
            final hero = _hero(context, wide: wide, stacked: stacked, phase: phase, title: title, pill: pill, subtitle: subtitle, since: conn.since, server: server, ipText: ipText, canCopy: canCopy, ip: ip.value, defaultText: defaultText);
            final speed = Row(children: [
              Expanded(child: SpeedCard(download: true, live: on)),
              const SizedBox(width: 12),
              Expanded(child: SpeedCard(download: false, live: on)),
            ]);
            final switches = IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                  child: StatusTile(title: l.routing, icon: LucideIcons.gitBranch, tone: c.violet, value: rules.routingOn, idle: !on, onChanged: () => setRoutingConfirmed(context, ref, !rules.routingOn)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatusTile(
                    title: l.autoSelect,
                    icon: LucideIcons.zap,
                    tone: c.coral,
                    value: smartWanted && on,
                    idle: !on,
                    enabled: servers.servers.isNotEmpty,
                    tooltip: l.autoSelectHint,
                    onChanged: () => setAutoSelect(ref, !(smartWanted && on)),
                  ),
                ),
              ]),
            );
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              hero,
              const SizedBox(height: 14),
              if (wide)
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: Column(children: [speed, const SizedBox(height: 12), switches])),
                    const SizedBox(width: 12),
                    SizedBox(width: 230, child: LatencyCard(connected: on, fill: true)),
                  ]),
                )
              else ...[
                speed,
                const SizedBox(height: 14),
                switches,
                const SizedBox(height: 14),
                LatencyCard(connected: on, compact: true),
              ],
            ]);
          }),
        ],
      ),
    );
  }

  Widget _hero(
    BuildContext context, {
    required bool wide,
    required bool stacked,
    required Phase phase,
    required String title,
    required (String, Color) pill,
    required String? subtitle,
    required DateTime? since,
    required Server? server,
    required String ipText,
    required bool canCopy,
    required String? ip,
    required String defaultText,
  }) {
    final c = context.c;
    final l = AppL10n.of(context);
    final on = phase == Phase.on;
    final chevron = Icon(LucideIcons.chevronRight, size: 14, color: c.inkSecondary.withValues(alpha: 0.6));

    final status = Row(children: [
      PowerButton(
        phase: phase,
        size: wide ? 88 : 84,
        onPressed: ref.read(serversProvider).servers.isEmpty ? null : () => toggleConnection(context, ref),
      ),
      SizedBox(width: wide ? 6 : 0),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          StatusPill(text: pill.$1, tone: pill.$2, blink: phase == Phase.connecting),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: FittedBox(
              key: ValueKey(title),
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(title, maxLines: 1, style: fontStyle(wide ? 30 : 28, 700, c.ink, -1)),
            ),
          ),
          const SizedBox(height: 10),
          // Off or connecting: nothing here. Connected: the clock and the protocol slide in; failed: the reason and Retry.
          SizedBox(
            height: 22,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(-0.1, 0), end: Offset.zero).animate(a), child: child)),
              child: Align(
                key: ValueKey('$phase$subtitle'),
                alignment: AlignmentDirectional.centerStart,
                child: on
                    ? Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(LucideIcons.clock, size: 14, color: c.inkSecondary),
                        const SizedBox(width: 8),
                        SessionClock(since: since),
                        if (subtitle != null) ...[
                          const SizedBox(width: 8),
                          Text('·', style: AppText.body.copyWith(color: c.inkSecondary)),
                          const SizedBox(width: 8),
                          Flexible(child: Text(subtitle, style: fontStyle(14, 400, c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ],
                      ])
                    : subtitle == null
                        ? const SizedBox.shrink()
                        : Row(mainAxisSize: MainAxisSize.min, children: [
                            Flexible(child: Text(subtitle, style: fontStyle(14, 400, c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                            if (phase == Phase.failed) ...[
                              const SizedBox(width: 10),
                              Pressable(
                                onTap: () => _retry(context),
                                semanticLabel: ref.read(connectionProvider).error == 'service_down' ? l.serviceInstall : l.retry,
                                builder: (_, hover, _, _) => Text(ref.read(connectionProvider).error == 'service_down' ? l.serviceInstall : l.retry, style: fontStyle(14, 600, c.accent).copyWith(decoration: hover ? TextDecoration.underline : null)),
                              ),
                            ],
                          ]),
              ),
            ),
          ),
        ]),
      ),
    ]);

    final details = Container(
      width: stacked ? null : 250,
      decoration: BoxDecoration(color: c.inset, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.hairline)),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        _hoverRow(
          onTap: () => ref.read(navProvider.notifier).go(Destination.servers),
          child: DetailRow(label: l.homeServer, value: server?.name ?? l.noneSelected, badge: server?.flag, tone: c.success, trailing: chevron),
        ),
        const Hairline(),
        _hoverRow(
          onTap: canCopy ? () => _copy(ip!) : null,
          child: DetailRow(
            label: _copied ? l.copied : l.exitIp,
            value: ipText,
            mono: on && canCopy,
            badge: on ? server?.flag : null,
            tone: c.accent,
            skeleton: !on,
          ),
        ),
        const Hairline(),
        _hoverRow(
          onTap: () => ref.read(navProvider.notifier).go(Destination.routing),
          child: DetailRow(label: l.defaultRoute, value: defaultText, icon: LucideIcons.gitBranch, tone: c.violet, trailing: chevron),
        ),
      ]),
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      padding: EdgeInsets.all(wide ? 20 : 16),
      decoration: BoxDecoration(
        color: Color.alphaBlend(c.success.withValues(alpha: on ? 0.07 : 0), c.surface),
        borderRadius: BorderRadius.circular(Radii.hero),
        border: Border.all(color: on ? c.success.withValues(alpha: 0.3) : c.hairline),
      ),
      child: stacked
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [status, const SizedBox(height: 16), details])
          : Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(child: status),
              SizedBox(width: wide ? 22 : 12),
              details,
            ]),
    );
  }

  Widget _hoverRow({required VoidCallback? onTap, required Widget child}) => Pressable(
        onTap: onTap,
        builder: (context, hover, _, focused) => AnimatedContainer(duration: kMed, color: hover ? context.c.hover : Colors.transparent, child: child),
      );
}
