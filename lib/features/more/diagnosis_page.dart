import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/diagnosis.dart';
import '../../state/prefs.dart';
import '../../state/service_install.dart';
import '../servers/sign_in.dart' show showSignIn;
import 'text_report.dart';
import 'tool_page.dart';
import 'warp_page.dart' show openWarp;

void openDiagnosis(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.diagnosis, const DiagnosisPage());

/// What the check found, in one sentence.
String findingText(AppL10n l, Check c) => switch (c.why) {
  'service_down' => l.whyServiceDown,
  'service_old' => l.whyServiceOld,
  'service_error' => l.whyServiceError,
  'blocked' => l.whyBlocked,
  'no_network' => l.whyNoNetwork,
  'offline' => l.whyOffline,
  'filtered' => l.whyFiltered,
  'dns' => l.whyDns,
  'unknown' => l.whyUnknown,
  'no_server' => l.whyNoServer,
  'warp_setup' => l.whyWarpSetup,
  'server_settings' => l.whyServerSettings,
  'needs_auth' => l.whyNeedsAuth,
  'auth_refused' => l.whyAuthRefused,
  'no_answer' => l.whyNoAnswer,
  'unreachable' => l.whyUnreachable,
  'handshake' => l.whyHandshake,
  'sub_expired' => l.whySubExpired,
  'sub_data' => l.whySubData,
  'clock' => l.whyClock,
  'portal' => l.whyPortal,
  'failed' => l.whyFailed,
  'off' => l.whyOff,
  'warp_down' => l.homeWarpDown,
  'warp_waiting' => l.whyWarpWaiting,
  'websites' => l.whyWebsites,
  'websites_dns' => l.whyWebsitesDns,
  'proxy' => l.whyProxy,
  'rules_block' => l.whyRulesBlock,
  'rules_direct' => l.whyRulesDirect,
  _ => '',
};

/// "Why isn't it working?": every step between this device and a website, checked in order, the first that fails explained, and what gets
/// around it, each a button away.
class DiagnosisPage extends ConsumerStatefulWidget {
  const DiagnosisPage({super.key});

  @override
  ConsumerState<DiagnosisPage> createState() => _DiagnosisPageState();
}

class _DiagnosisPageState extends ConsumerState<DiagnosisPage> {
  @override
  void initState() {
    super.initState();
    // Whoever opens it has the question already.
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? ref.read(diagnosisProvider.notifier).run() : null);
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

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final d = ref.watch(diagnosisProvider);
    final finding = d.done ? d.finding : null;
    final busy = d.applying != null;
    // Where there are fixes that were tried, those are what to press.
    final fix = finding == null || busy || d.fixes.isNotEmpty ? null : _fix(l, finding);
    final below = context.isCompact && Navigator.canPop(context);
    final again = SprButton(
      l.whyAgain,
      kind: fix == null && d.fixes.isEmpty ? SprButtonKind.solid : SprButtonKind.outline,
      busy: d.running || busy,
      height: below ? 48 : 38,
      onPressed: () => ref.read(diagnosisProvider.notifier).run(),
    );
    final mend = fix == null ? null : SprButton(fix.$1, kind: SprButtonKind.solid, height: below ? 48 : 38, onPressed: fix.$2);
    // While other ways are tried, what they are for is known.
    final known = d.done ? finding : (d.searching ? d.finding : null);
    final fixed = d.done && d.fixed && !busy;
    final (icon, tone, title) = switch (known?.mark) {
      _ when !d.done && known == null => (LucideIcons.stethoscope, c.accent, l.whyChecking),
      _ when fixed => (LucideIcons.circleCheck, c.success, l.whyFixedTitle),
      CheckMark.fail => (LucideIcons.circleAlert, c.danger, l.whyFound),
      CheckMark.warn => (LucideIcons.triangleAlert, c.warning, l.whyMaybe),
      _ => (LucideIcons.circleCheck, c.success, l.whyFine),
    };
    final text = !d.done && known == null ? l.whyCheckingDesc : (fixed ? l.whyFixedDesc : (known == null ? l.whyFineDesc : findingText(l, known)));
    return SprPageScaffold(
      title: l.whyTitle,
      leading: const ToolBack(),
      actions: SprRoundButton(icon: LucideIcons.fileText, tooltip: l.whyReport, onPressed: d.done ? () => showDiagnosticsReport(context, ref) : null),
      footer: below ? Row(children: [Expanded(child: again), if (mend != null) ...[const SizedBox(width: 10), Expanded(child: mend)]]) : null,
      children: [
        SprPanel(
          radius: Radii.card,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              AnimatedContainer(
                duration: Motion.medium,
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: tone.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(icon, size: 22, color: tone),
              ),
              const SizedBox(width: 16),
              Expanded(
                // Room for two lines under the title at all times, centered on the icon: the sentence changes, the card's height doesn't.
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: 4 + MediaQuery.textScalerOf(context).scale(62)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SprFadeText(title, style: AppText.heading.copyWith(color: c.ink)),
                      const SizedBox(height: 4),
                      SprFadeText(text, maxLines: 2, style: AppText.secondary.copyWith(color: c.inkSecondary, height: 1.45)),
                    ],
                  ),
                ),
              ),
              if (!below) ...[const SizedBox(width: 12), if (mend != null) ...[mend, const SizedBox(width: 8)], again],
            ],
          ),
        ),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium,
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: d.searching || d.fixes.isNotEmpty || d.done && d.total > 0 && finding != null ? Padding(padding: const EdgeInsets.only(top: 12), child: _Fixes(d)) : const SizedBox(width: double.infinity),
        ),
        const SizedBox(height: 12),
        SprPanel(
          radius: Radii.card,
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: [
            for (final step in CheckStep.values) _Row(d.checks.where((c) => c.step == step).firstOrNull ?? Check(step, CheckMark.waiting), told: known?.step == step),
          ]),
        ),
        if (isMacOS || isAndroid) ...[
          const SizedBox(height: 12),
          SprSection(children: [SprToggleRow(title: l.serverDownNotify, subtitle: l.serverDownNotifyDesc, value: ref.pref(K.serverDownNotice), onChanged: (v) => ref.setPref(K.serverDownNotice, v))]),
        ],
      ],
    );
  }
}

/// What gets around the finding: a row each with its button, the best first; while they are looked for, how far that is.
class _Fixes extends ConsumerWidget {
  const _Fixes(this.d);
  final Diagnosis d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final tried = d.fixes.any((f) => f.ms > 0 || f.kind == FixKind.auto);
    return SprPanel(
      radius: Radii.card,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            child: Row(
              children: [
                Expanded(child: SprFadeText(d.searching ? l.fixSearching : l.fixTitle, style: AppText.heading.copyWith(color: c.ink))),
                if (d.searching) Text(l.fixTried(d.tried, d.total), style: AppText.secondary.copyWith(color: c.inkSecondary)),
              ],
            ),
          ),
          if (d.searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(value: d.total == 0 ? null : d.tried / d.total, minHeight: 4, color: c.accent, backgroundColor: c.control),
              ),
            )
          else if (d.total > 0 && !tried)
            Padding(padding: const EdgeInsets.fromLTRB(20, 2, 20, 10), child: Text(l.fixNone, style: AppText.secondary.copyWith(color: c.inkSecondary, height: 1.45))),
          for (final (i, f) in d.fixes.indexed) _FixRow(f, best: i == 0, busy: identical(d.applying, f), enabled: d.done && d.applying == null),
        ],
      ),
    );
  }
}

class _FixRow extends ConsumerWidget {
  const _FixRow(this.fix, {required this.best, required this.busy, required this.enabled});
  final Fix fix;
  final bool best, busy, enabled;

  Future<void> _apply(BuildContext context, WidgetRef ref) async {
    final why = await ref.read(diagnosisProvider.notifier).apply(fix);
    if (why != null && context.mounted) showErrorToast(context, AppL10n.of(context).subscriptionUpdateFailed, why);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final works = fix.ms > 0;
    final flag = fix.kind == FixKind.server ? ref.watch(serversProvider.select((s) => s.servers.where((x) => x.id == fix.id).firstOrNull?.flag)) ?? '' : '';
    final (icon, title, text, action) = switch (fix.kind) {
      FixKind.reconnect => (LucideIcons.refreshCw, l.fixReconnect, '', l.fixReconnect),
      FixKind.fragment => (LucideIcons.scissors, l.tlsFragment, '', l.fixApply),
      FixKind.record => (LucideIcons.scissors, l.tlsRecordFragment, '', l.fixApply),
      FixKind.whole => (LucideIcons.link, l.fixWhole, '', l.fixApply),
      FixKind.chrome => (LucideIcons.fingerprint, l.fixChrome, '', l.fixApply),
      FixKind.server => (LucideIcons.server, l.fixServer(fix.name), '', l.fixApply),
      FixKind.auto => (LucideIcons.sparkles, l.fixAuto, l.fixAutoDesc, l.fixApply),
      FixKind.provider => (LucideIcons.creditCard, l.fixProvider(fix.name), l.fixProviderDesc, l.fixOpen),
      FixKind.updateSubscription => (LucideIcons.refreshCw, l.fixUpdate(fix.name), l.fixUpdateDesc, l.serviceUpdate),
      FixKind.defaultDns => (LucideIcons.rotateCcw, l.fixDns, l.fixDnsDesc, l.fixApply),
      FixKind.portal => (LucideIcons.logIn, l.fixPortal, l.fixPortalDesc, l.fixOpen),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          SizedBox.square(dimension: 24, child: Center(child: flag.isEmpty ? Icon(icon, size: 18, color: works ? c.success : c.inkSecondary) : SprFlagIcon(flag, size: 22))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(color: c.ink)),
                const SizedBox(height: 2),
                Text(works ? l.fixWorks(fix.ms) : text, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.secondary.copyWith(color: works ? c.success : c.inkSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SprButton(action, kind: best ? SprButtonKind.solid : SprButtonKind.outline, busy: busy, onPressed: enabled ? () => _apply(context, ref) : null),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.check, {required this.told});
  final Check check;

  /// The card above says what was found here.
  final bool told;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final (icon, color, word) = switch (check.mark) {
      CheckMark.ok => (LucideIcons.circleCheck, c.success, check.why.startsWith('ms:') ? '${check.why.substring(3)} ms' : l.whyOk),
      CheckMark.warn => (LucideIcons.triangleAlert, c.warning, l.whyLook),
      CheckMark.fail => (LucideIcons.circleX, c.danger, l.whyProblem),
      CheckMark.skipped => (LucideIcons.circleMinus, c.inkSecondary, l.whySkipped),
      CheckMark.running || CheckMark.waiting => (LucideIcons.circle, c.inkSecondary, ''),
    };
    final name = switch (check.step) {
      CheckStep.service => l.whyStepService,
      CheckStep.internet => l.whyStepInternet,
      CheckStep.server => l.whyStepServer,
      CheckStep.signIn => l.whyStepSignIn,
      CheckStep.connection => l.whyStepConnection,
      CheckStep.warp => 'WARP',
      CheckStep.websites => l.whyStepWebsites,
      CheckStep.rules => l.whyStepRules,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 18,
            child: AnimatedSwitcher(
              duration: Motion.medium,
              child: check.mark == CheckMark.running
                  ? CircularProgressIndicator(key: const ValueKey('running'), strokeWidth: 2, color: c.accent)
                  : Icon(icon, key: ValueKey(check.mark), size: 18, color: check.mark == CheckMark.waiting ? c.hairline : color),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.body.copyWith(color: c.ink)),
                if (!told && (check.mark == CheckMark.fail || check.mark == CheckMark.warn) && findingText(l, check).isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 2),
                    child: Text(findingText(l, check), style: AppText.secondary.copyWith(color: c.inkSecondary, height: 1.45)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SprFadeText(word, style: AppText.secondary.copyWith(color: color)),
        ],
      ),
    );
  }
}
