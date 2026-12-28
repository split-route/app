import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../link/service_installer.dart' show ServiceInstaller;
import '../../state/app_state.dart';
import '../../state/leak_test.dart';
import '../../state/security.dart';
import '../../state/service_install.dart' show serviceInstallProvider;
import '../../state/threats.dart' show threatRuleProvider;
import '../servers/unsafe_server.dart' show showUnsafeServers;
import '../shared/actions.dart' show setKillSwitch;
import 'history.dart';
import 'leak_widgets.dart';
import 'speed_widgets.dart' show TestedWith;
import 'tool_page.dart';

void openSecurity(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.security, const SecurityPage());

/// Whether anything leaks, what is not safe in how the app is set up, what could be safer, what the leak test saw, and what is in order.
class SecurityPage extends ConsumerStatefulWidget {
  const SecurityPage({super.key});

  @override
  ConsumerState<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends ConsumerState<SecurityPage> {
  /// The earlier test chosen from the history, until one starts or it is deleted.
  LeakState? _old;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final now = ref.watch(leakProvider);
    final history = ref.watch(leakHistoryProvider);
    final s = (!now.running && history.contains(_old) ? _old : null) ?? now;
    // A phone opens the page over the app: its button is at the bottom, by the thumb. Beside the navigation it is in the card.
    final below = context.isCompact && Navigator.canPop(context);
    final blocker = leakBlocker(l, ref);
    // Why it can't run now stands where the button would.
    final button = blocker != null && !s.running
        ? LeakBlocker(blocker, height: context.controls.large)
        : SprButton(
            history.isEmpty ? l.leakStart : l.leakAgain,
            kind: SprButtonKind.solid,
            busy: s.running,
            onPressed: blocker == null
                ? () {
                    setState(() => _old = null);
                    ref.read(leakProvider.notifier).start();
                  }
                : null,
          );
    final all = ref.watch(securityProvider);
    final inCard = leakFixes(s, all).values.toSet(); // the leak it stops has its button
    final open = [for (final r in all) if (r.isOpen && !inCard.contains(r.check)) r];
    final attention = [for (final r in open) if (!r.check.advice) r], tips = [for (final r in open) if (r.check.advice) r];
    final fine = [for (final r in all) if (r.count == 0) r, for (final r in all) if (r.count == null) r];
    return SprPageScaffold(
      title: l.secTitle,
      leading: const ToolBack(),
      footer: below ? button : null,
      actions: Row(mainAxisSize: MainAxisSize.min, children: [_about(l), _history(l, enabled: !s.running)]),
      children: [
        LeakCard(s, button: below ? null : button),
        const SizedBox(height: Space.xl),
        if (attention.isNotEmpty) SprSection(title: l.secAttention, children: [for (final r in attention) _Row(r)]),
        if (tips.isNotEmpty) SprSection(title: l.secTips, children: [for (final r in tips) _Row(r)]),
        TweenAnimationBuilder<double>(
          tween: Tween(end: s.running || s.done ? 1 : 0),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.slow,
          curve: Curves.easeInOutCubic,
          builder: (context, t, child) => t == 0 ? const SizedBox.shrink() : ClipRect(child: Align(alignment: Alignment.topCenter, heightFactor: t, child: Opacity(opacity: t, child: child))),
          child: Padding(padding: const EdgeInsets.only(bottom: Space.xl), child: LeakDetails(s)),
        ),
        if (fine.isNotEmpty) SprSection(title: l.secFine, children: [for (final r in fine) _Row(r)]),
      ],
    );
  }

  Widget _about(AppL10n l) => SprRoundButton(
    icon: LucideIcons.info,
    tooltip: l.leakAbout,
    onPressed: () => showAppDialog<void>(
      context,
      (ctx) => SprDialog(
        title: l.leakAbout,
        width: 420,
        actions: [SprButton(l.close, onPressed: () => Navigator.pop(ctx))],
        child: Text(l.leakNote, style: context.t.body.copyWith(color: ctx.c.inkSecondary, height: 1.45)),
      ),
    ),
  );

  Widget _history(AppL10n l, {required bool enabled}) => HistoryButton<LeakState>(
    history: leakHistoryProvider,
    enabled: enabled,
    onPick: (r) => setState(() => _old = r),
    row: (context, r) {
      final (icon, tone) = leakMark(context.c, r.verdict);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: tone),
              const SizedBox(width: 6),
              Expanded(child: Text(leakTitle(l, r.verdict), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodyStrong.copyWith(color: context.c.ink))),
            ],
          ),
          const SizedBox(height: 4),
          TestedWith(tunnel: r.tunnel, at: r.at),
        ],
      );
    },
  );
}

class _Row extends ConsumerWidget {
  const _Row(this.result);
  final SecurityResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final n = result.count ?? 0;
    final rules = ref.read(rulesProvider.notifier);
    void go(Destination d) {
      Navigator.of(context).popUntil((r) => r.isFirst); // a phone has this page over the app
      ref.read(navProvider.notifier).go(d);
    }

    final (title, bad, button, fix) = switch (result.check) {
      SecurityCheck.servers => (l.secServers, l.secServersBad(n), l.secShow, () => unawaited(showUnsafeServers(context))),
      SecurityCheck.subscriptions => (l.secSubs, l.secSubsBad(n), l.secShow, () => go(Destination.servers)),
      SecurityCheck.proxy => (l.secProxy, l.secProxyBad, l.secShow, () => go(Destination.advanced)),
      SecurityCheck.service => (l.secService, l.secServiceBad, l.secUpdate, () => unawaited(ref.read(serviceInstallProvider.notifier).run())),
      SecurityCheck.app => (l.secApp, l.secAppBad, l.secShow, () => go(Destination.about)),
      SecurityCheck.killSwitch => (l.killSwitch, l.secKillBad, l.secTurnOn, () => unawaited(setKillSwitch(context, ref, true))),
      SecurityCheck.systemBlock => (l.systemVpnTitle, l.systemVpnDescOff, l.openSettings, () => unawaited(ServiceInstaller.openSystemVpnSettings())),
      SecurityCheck.threats => (l.threatsTitle, l.secThreatsBad, l.secTurnOn, () {
        final id = ref.read(threatRuleProvider)?.id;
        if (id != null) unawaited(rules.setEnabled(id, true));
      }),
      SecurityCheck.ipv6 => (l.blockIpv6, l.secIpv6Bad, l.secTurnOn, () => turnOnCheck(ref, SecurityCheck.ipv6)),
      SecurityCheck.stun => (l.blockStun, l.secStunBad, l.secTurnOn, () => turnOnCheck(ref, SecurityCheck.stun)),
    };
    return SprFormRow(
      icon: !result.isOpen
          ? Icon(result.count == null ? LucideIcons.circleMinus : LucideIcons.circleCheck, size: 18, color: result.count == null ? c.inkSecondary : c.success)
          : Icon(result.check.advice ? LucideIcons.lightbulb : LucideIcons.triangleAlert, size: 18, color: result.check.advice ? c.inkSecondary : c.warning),
      title: title,
      subtitle: result.count == null ? (result.check == SecurityCheck.proxy ? l.secNotShared : l.secNoTunnel) : (n == 0 ? null : bad),
      beside: true,
      trailing: n == 0 ? null : SprButton(button, size: SprSize.small, onPressed: fix),
    );
  }
}
