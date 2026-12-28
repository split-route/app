import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/leak.dart';
import '../../l10n/app_localizations.dart';
import '../../link/service_installer.dart' show ServiceInstaller;
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/diagnosis.dart';
import '../../state/leak_test.dart';
import '../../state/leak_watch.dart' show leakFixName, leakReason;
import '../../state/prefs.dart';
import '../../state/security.dart';
import '../../state/service_install.dart' show serviceInstallProvider;
import '../../state/threats.dart' show threatRuleProvider;
import '../servers/sign_in.dart' show showSignIn;
import '../servers/unsafe_server.dart' show showUnsafeServers;
import '../shared/actions.dart' show setKillSwitch;
import 'diagnosis_widgets.dart';
import 'history.dart';
import 'leak_widgets.dart';
import 'speed_page.dart' show lineTestsProvider;
import 'speed_widgets.dart' show CardPair, TestedWith;
import 'text_report.dart';
import 'tool_page.dart';
import 'warp_page.dart' show openWarp;

void openCheck(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.check, const CheckPage());

/// Whether the connection works and is safe: every step between this device and a website, the leak test, and how the app is set up. What
/// is wrong comes first, each with the button that mends it, then what could be safer, what was seen, and what is in order.
class CheckPage extends ConsumerStatefulWidget {
  const CheckPage({super.key});

  @override
  ConsumerState<CheckPage> createState() => _CheckPageState();
}

typedef _Verdict = ({IconData icon, Color tone, String title, String text});

class _CheckPageState extends ConsumerState<CheckPage> {
  /// The earlier leak test chosen from the history, until one starts or it is deleted.
  LeakState? _old;

  @override
  void initState() {
    super.initState();
    // Whoever opens it wants to know if it works. The leak test asks sites outside, so it waits for the button.
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? ref.read(diagnosisProvider.notifier).run() : null);
  }

  /// The steps, then the leak test: what leaks from a connection that doesn't work says nothing.
  Future<void> _check() async {
    setState(() => _old = null);
    await ref.read(diagnosisProvider.notifier).run();
    if (!mounted || ref.read(diagnosisProvider).finding?.mark == CheckMark.fail || !ref.read(lineTestsProvider)) return;
    if (ref.read(connectionProvider).phase != Phase.on || ref.read(prefsProvider).get(D.proxyMode)) return;
    await ref.read(leakProvider.notifier).start();
  }

  /// The button that mends [c]; null when only the person can (their network, another server's fault).
  (String, VoidCallback)? _fix(AppL10n l, Check c) {
    void go(Destination d) {
      if (Navigator.canPop(context)) Navigator.pop(context);
      ref.read(navProvider.notifier).go(d);
    }

    return switch (c.why) {
      'service_down' => (l.serviceInstall, () => ref.read(serviceInstallProvider.notifier).run()),
      'service_old' => (l.serviceUpdate, () => ref.read(serviceInstallProvider.notifier).run()),
      'blocked' || 'off' => (l.connect, () => ref.read(connectionProvider.notifier).toggle()),
      'needs_auth' || 'auth_refused' => (l.whySignIn, () => showSignIn(context, ref.read(effectiveServerIdProvider))),
      'no_server' || 'server_settings' || 'unreachable' || 'handshake' || 'no_answer' || 'failed' || 'websites' || 'sub_expired' || 'sub_data' => (l.whyOpenServers, () => go(Destination.servers)),
      'warp_setup' || 'warp_down' => (l.whyOpenWarp, () => openWarp(context, ref)),
      'websites_dns' => (l.whyOpenAdvanced, () => go(Destination.advanced)),
      'rules_block' || 'rules_direct' => (l.whyOpenRouting, () => go(Destination.routing)),
      _ => null,
    };
  }

  /// The worst of all that is known, in one sentence. [told] is the step it is about, if it is one.
  (_Verdict, {CheckStep? told}) _verdict(AppL10n l, AppColors c, Diagnosis d, LeakState s, List<SecurityResult> attention) {
    _Verdict v(IconData icon, Color tone, String title, String text) => (icon: icon, tone: tone, title: title, text: text);
    // While other ways are tried, what they are for is known.
    final known = d.done || d.searching ? d.finding : null;
    if (!d.done && known == null || d.done && s.running) {
      final now = d.checks.where((x) => x.mark == CheckMark.running).firstOrNull;
      return (v(LucideIcons.activity, c.accent, l.whyChecking, d.done ? l.leakTest : (now == null ? l.whyCheckingDesc : stepName(l, now.step))), told: null);
    }
    final leak = leakMark(c, s.verdict);
    if (_old != null && s == _old) return (v(leak.$1, leak.$2, leakTitle(l, s.verdict), l.checkOld), told: null);
    if (known?.mark == CheckMark.fail) return (v(LucideIcons.circleAlert, c.danger, l.whyFound, findingText(l, known!)), told: known.step);
    if (s.done && s.verdict == LeakVerdict.leak) {
      final k = LeakCheck.values.firstWhere((k) => s.answers[k]?.verdict == LeakVerdict.leak);
      return (v(leak.$1, leak.$2, l.leakFound, leakReason(l, k)), told: null);
    }
    if (known != null) return (v(LucideIcons.triangleAlert, c.warning, l.whyMaybe, findingText(l, known)), told: known.step);
    if (attention.isNotEmpty) return (v(LucideIcons.triangleAlert, c.warning, l.secCount(attention.length), l.checkBelow), told: null);
    if (d.fixed && d.applying == null) return (v(LucideIcons.circleCheck, c.success, l.whyFixedTitle, l.whyFixedDesc), told: null);
    if (s.done && s.verdict != LeakVerdict.safe) return (v(leak.$1, leak.$2, leakTitle(l, s.verdict), l.whyFixedDesc), told: null);
    return (v(LucideIcons.circleCheck, c.success, l.whyFine, l.whyFineDesc), told: null);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final d = ref.watch(diagnosisProvider);
    final now = ref.watch(leakProvider);
    final s = (!now.running && ref.watch(leakHistoryProvider).contains(_old) ? _old : null) ?? now;
    final all = ref.watch(securityProvider);
    final leakFix = leakFixes(s, all);
    final open = [for (final r in all) if (r.isOpen && !leakFix.containsValue(r.check)) r]; // the leak it stops has its button
    final attention = [for (final r in open) if (!r.check.advice) r], tips = [for (final r in open) if (r.check.advice) r];
    final fine = [for (final r in all) if (r.count == 0) r, for (final r in all) if (r.count == null) r];

    final (verdict, :told) = _verdict(l, c, d, s, attention);
    final busy = d.applying != null;
    // Where there are fixes that were tried, those are what to press.
    final fix = told == null || !d.done || busy || d.fixes.isNotEmpty ? null : _fix(l, d.finding!);
    // A phone opens the page over the app: its buttons are at the bottom, by the thumb.
    final below = context.isCompact && Navigator.canPop(context);
    final again = SprButton(
      l.whyAgain,
      kind: fix == null && d.fixes.isEmpty ? SprButtonKind.solid : SprButtonKind.outline,
      busy: d.running || busy || now.running,
      onPressed: _check,
    );
    final mend = fix == null ? null : SprButton(fix.$1, kind: SprButtonKind.solid, onPressed: fix.$2);
    final buttons = Row(children: [Expanded(child: again), if (mend != null) ...[const SizedBox(width: Space.m), Expanded(child: mend)]]);

    final problems = [
      if (d.done)
        for (final x in d.checks)
          if ((x.mark == CheckMark.fail || x.mark == CheckMark.warn) && x.step != told && findingText(l, x).isNotEmpty) _finding(l, c, x),
      for (final k in LeakCheck.values)
        if (s.answers[k] case final a? when a.verdict != LeakVerdict.safe) _leak(l, c, k, a, leakFix[k]),
      for (final r in attention) _Row(r),
    ];
    return SprPageScaffold(
      title: l.checkTitle,
      leading: const ToolBack(),
      actions: SprRoundButton(icon: LucideIcons.fileText, tooltip: l.whyReport, onPressed: d.done ? () => showDiagnosticsReport(context, ref) : null),
      footer: below ? buttons : null,
      children: [
        _top(l, c, verdict, below: below, buttons: buttons, beside: [if (mend != null) ...[mend, const SizedBox(width: Space.s)], again]),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium,
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: d.searching || d.fixes.isNotEmpty || d.done && d.total > 0 && d.finding != null
              ? Padding(padding: const EdgeInsets.only(top: Space.m), child: DiagnosisFixes(d))
              : const SizedBox(width: double.infinity),
        ),
        const SizedBox(height: Space.xl),
        if (problems.isNotEmpty) SprSection(title: l.secAttention, children: problems),
        if (tips.isNotEmpty) SprSection(title: l.secTips, children: [for (final r in tips) _Row(r)]),
        ..._leakTest(l, c, s),
        CardPair(
          _card(l.checkSteps, [for (final step in CheckStep.values) CheckRow.step(l, c, d.checks.where((x) => x.step == step).firstOrNull ?? Check(step, CheckMark.waiting))]),
          fine.isEmpty
              ? null
              : _card(l.checkSettings, [
                  for (final r in fine)
                    r.count == null
                        ? CheckRow(LucideIcons.circleMinus, c.inkSecondary, _name(l, r.check), why: r.check == SecurityCheck.proxy ? l.secNotShared : l.secNoTunnel)
                        : CheckRow(LucideIcons.circleCheck, c.success, _name(l, r.check), word: l.whyOk),
                ]),
        ),
        const SizedBox(height: Space.xl),
      ],
    );
  }

  /// The verdict with the way to ask for it, and what happens by itself.
  Widget _top(AppL10n l, AppColors c, _Verdict v, {required bool below, required Widget buttons, required List<Widget> beside}) => SprCard(
    footer: isMacOS || isAndroid
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.noticesTitle, style: context.t.body.copyWith(color: c.ink)),
                const SizedBox(height: Space.s),
                Wrap(
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [
                    for (final (key, name) in [(K.serverDownNotice, l.noticeServerDown), (K.leakWatch, l.noticeLeaks), (K.riskNotice, l.noticeUnsafe)])
                      SprChoiceChip(name, mark: true, on: ref.pref(key), onTap: () => ref.setPref(key, !ref.read(prefsProvider).get(key))),
                  ],
                ),
                const SizedBox(height: Space.s),
                Text(l.noticesDesc, style: context.t.label.copyWith(color: c.inkSecondary)),
              ],
            ),
          )
        : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SprIconTile(icon: v.icon, tone: v.tone, size: TileSize.card),
            const SizedBox(width: Space.m),
            Expanded(
              // Room for two lines under the title at all times, centered on the icon: the sentence changes, the card's height doesn't.
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: Space.xs + MediaQuery.textScalerOf(context).scale(62)),
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SprFadeText(v.title, style: context.t.heading.copyWith(color: c.ink)),
                      const SizedBox(height: Space.xs),
                      SprFadeText(v.text, style: context.t.label.copyWith(color: c.inkSecondary)),
                    ],
                  ),
                ),
              ),
            ),
            if (!context.isCompact) ...[const SizedBox(width: Space.m), ...beside],
          ],
        ),
        // Beside the text they leave it no room on a phone.
        if (context.isCompact && !below) ...[const SizedBox(height: Space.m), buttons],
      ],
    ),
  );

  Widget _finding(AppL10n l, AppColors c, Check x) {
    final fix = _fix(l, x);
    final (icon, tone, _) = stepMark(l, c, x);
    return SprFormRow(
      icon: Icon(icon, size: 18, color: tone),
      title: stepName(l, x.step),
      subtitle: findingText(l, x),
      beside: true,
      trailing: fix == null ? null : SprButton(fix.$1, size: SprSize.small, onPressed: fix.$2),
    );
  }

  Widget _leak(AppL10n l, AppColors c, LeakCheck k, LeakAnswer a, SecurityCheck? fix) {
    final (icon, tone) = leakMark(c, a.verdict);
    return SprFormRow(
      icon: Icon(icon, size: 18, color: tone),
      title: leakName(l, k),
      subtitle: leakWhy(l, ref, k, a),
      beside: true,
      trailing: fix == null ? null : SprButton(l.leakFix(leakFixName(l, fix)), size: SprSize.small, onPressed: () => turnOnCheck(ref, fix)),
    );
  }

  /// What the leak test saw, of which connection and when, or why there is nothing.
  List<Widget> _leakTest(AppL10n l, AppColors c, LeakState s) {
    final blocker = s.running ? null : leakBlocker(l, ref);
    final open = s.running || s.done;
    return [
      Row(
        children: [
          Text(l.leakTest, style: context.t.labelStrong.copyWith(color: c.inkSecondary)),
          const SizedBox(width: Space.m),
          Expanded(child: s.done ? TestedWith(tunnel: s.tunnel, at: s.at) : const SizedBox()),
          _about(l),
          _history(l, enabled: !s.running),
        ],
      ),
      const SizedBox(height: Space.xs),
      if (blocker != null || !open)
        Padding(
          padding: EdgeInsets.only(bottom: open ? Space.m : Space.xl),
          child: SprPanel(
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
            child: CheckRow(LucideIcons.circleMinus, c.inkSecondary, blocker ?? l.leakNever),
          ),
        ),
      if (open) Padding(padding: const EdgeInsets.only(bottom: Space.xl), child: LeakDetails(s)),
    ];
  }

  Widget _card(String title, List<Widget> rows) => SprPanel(
    radius: Radii.card,
    padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.s),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Text(title, style: context.t.heading.copyWith(color: context.c.ink)), const SizedBox(height: Space.tight), ...rows],
    ),
  );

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

String _name(AppL10n l, SecurityCheck k) => switch (k) {
  SecurityCheck.servers => l.secServers,
  SecurityCheck.subscriptions => l.secSubs,
  SecurityCheck.proxy => l.secProxy,
  SecurityCheck.service => l.secService,
  SecurityCheck.app => l.secApp,
  SecurityCheck.killSwitch => l.killSwitch,
  SecurityCheck.systemBlock => l.systemVpnTitle,
  SecurityCheck.threats => l.threatsTitle,
  SecurityCheck.ipv6 => l.blockIpv6,
  SecurityCheck.stun => l.blockStun,
};

/// A setting that is not in order, with the button that puts it right.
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

    final (bad, button, fix) = switch (result.check) {
      SecurityCheck.servers => (l.secServersBad(n), l.secShow, () => unawaited(showUnsafeServers(context))),
      SecurityCheck.subscriptions => (l.secSubsBad(n), l.secShow, () => go(Destination.servers)),
      SecurityCheck.proxy => (l.secProxyBad, l.secShow, () => go(Destination.advanced)),
      SecurityCheck.service => (l.secServiceBad, l.secUpdate, () => unawaited(ref.read(serviceInstallProvider.notifier).run())),
      SecurityCheck.app => (l.secAppBad, l.secShow, () => go(Destination.about)),
      SecurityCheck.killSwitch => (l.secKillBad, l.secTurnOn, () => unawaited(setKillSwitch(context, ref, true))),
      SecurityCheck.systemBlock => (l.systemVpnDescOff, l.openSettings, () => unawaited(ServiceInstaller.openSystemVpnSettings())),
      SecurityCheck.threats => (l.secThreatsBad, l.secTurnOn, () {
        final id = ref.read(threatRuleProvider)?.id;
        if (id != null) unawaited(rules.setEnabled(id, true));
      }),
      SecurityCheck.ipv6 => (l.secIpv6Bad, l.secTurnOn, () => turnOnCheck(ref, SecurityCheck.ipv6)),
      SecurityCheck.stun => (l.secStunBad, l.secTurnOn, () => turnOnCheck(ref, SecurityCheck.stun)),
    };
    return SprFormRow(
      icon: Icon(result.check.advice ? LucideIcons.lightbulb : LucideIcons.triangleAlert, size: 18, color: result.check.advice ? c.inkSecondary : c.warning),
      title: _name(l, result.check),
      subtitle: bad,
      beside: true,
      trailing: SprButton(button, size: SprSize.small, onPressed: fix),
    );
  }
}
