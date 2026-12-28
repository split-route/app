import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../link/service_installer.dart' show ServiceInstaller;
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../../state/security.dart';
import '../../state/service_install.dart' show serviceInstallProvider;
import '../../state/threats.dart' show threatRuleProvider;
import '../servers/unsafe_server.dart' show showUnsafeServers;
import '../shared/actions.dart' show setKillSwitch;
import 'tool_page.dart';

void openSecurity(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.security, const SecurityPage());

/// What is not safe in how the app is set up now, what could be safer, and what is in order, each with the button that puts it right.
class SecurityPage extends ConsumerWidget {
  const SecurityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final all = ref.watch(securityProvider);
    final open = [for (final r in all) if (r.count > 0) r];
    final attention = [for (final r in open) if (!r.check.advice) r], tips = [for (final r in open) if (r.check.advice) r];
    final fine = [for (final r in all) if (r.count == 0) r];
    final tone = attention.isEmpty ? c.success : c.warning;
    return SprPageScaffold(
      title: l.secTitle,
      leading: const ToolBack(),
      children: [
        SprPanel(
          radius: Radii.card,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(attention.isEmpty ? LucideIcons.shieldCheck : LucideIcons.shieldAlert, size: 26, color: tone),
              const SizedBox(width: 12),
              Expanded(child: SprFadeText(attention.isEmpty ? l.secNoProblems : l.secCount(attention.length), style: context.t.heading.copyWith(color: c.ink))),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (attention.isNotEmpty) SprSection(title: l.secAttention, children: [for (final r in attention) _Row(r)]),
        if (tips.isNotEmpty) SprSection(title: l.secTips, children: [for (final r in tips) _Row(r)]),
        if (fine.isNotEmpty) SprSection(title: l.secFine, children: [for (final r in fine) _Row(r)]),
      ],
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row(this.result);
  final SecurityResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final n = result.count;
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
      SecurityCheck.ipv6 => (l.blockIpv6, l.secIpv6Bad, l.secTurnOn, () {
        final id = ref.read(ipv6RuleProvider)?.id;
        if (id != null) unawaited(rules.setEnabled(id, true));
      }),
      SecurityCheck.stun => (l.blockStun, l.secStunBad, l.secTurnOn, () => ref.setPref(K.blockStun, true)),
    };
    return SprFormRow(
      icon: n == 0
          ? Icon(LucideIcons.circleCheck, size: 18, color: c.success)
          : Icon(result.check.advice ? LucideIcons.lightbulb : LucideIcons.triangleAlert, size: 18, color: result.check.advice ? c.inkSecondary : c.warning),
      title: title,
      subtitle: n == 0 ? null : bad,
      beside: true,
      trailing: n == 0 ? null : SprButton(button, size: SprSize.small, onPressed: fix),
    );
  }
}
