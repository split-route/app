import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/diagnosis.dart';
import '../../state/service_install.dart';
import '../servers/sign_in.dart' show showSignIn;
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

/// "Why isn't it working?": every step between this device and a website, checked in order, and the first that fails explained.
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
      'no_server' || 'server_settings' || 'no_answer' || 'failed' || 'websites' => (l.whyOpenServers, () => go(Destination.servers)),
      'warp_setup' || 'warp_down' => (l.whyOpenWarp, () => openWarp(context, ref)),
      'websites_dns' => (l.whyOpenAdvanced, () => go(Destination.advanced)),
      'rules_block' || 'rules_direct' => (l.whyOpenRouting, () => go(Destination.routing)),
      _ => null,
    };
  }

  Future<void> _report(AppL10n l) async {
    final text = ref.read(diagnosisProvider.notifier).report();
    await showAppDialog<void>(
      context,
      (ctx) => SprDialog(
        title: l.whyReport,
        subtitle: l.whyReportDesc,
        width: 480,
        actions: [
          SprButton(l.cancel, onPressed: () => Navigator.pop(ctx)),
          SprButton(
            l.copy,
            kind: SprButtonKind.solid,
            icon: LucideIcons.copy,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) showToast(context, l.copied);
            },
          ),
        ],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SprPanel(padding: const EdgeInsets.all(12), child: SizedBox(width: double.infinity, child: SelectableText(text, style: AppText.mono(12).copyWith(color: ctx.c.ink)))),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final d = ref.watch(diagnosisProvider);
    final finding = d.done ? d.finding : null;
    final fix = finding == null ? null : _fix(l, finding);
    final below = context.isCompact && Navigator.canPop(context);
    final again = SprButton(
      l.whyAgain,
      kind: fix == null ? SprButtonKind.solid : SprButtonKind.outline,
      busy: d.running,
      height: below ? 48 : 38,
      onPressed: () => ref.read(diagnosisProvider.notifier).run(),
    );
    final mend = fix == null ? null : SprButton(fix.$1, kind: SprButtonKind.solid, height: below ? 48 : 38, onPressed: fix.$2);
    final (icon, tone, title) = switch (finding?.mark) {
      _ when !d.done => (LucideIcons.stethoscope, c.accent, l.whyChecking),
      CheckMark.fail => (LucideIcons.circleAlert, c.danger, l.whyFound),
      CheckMark.warn => (LucideIcons.triangleAlert, c.warning, l.whyMaybe),
      _ => (LucideIcons.circleCheck, c.success, l.whyFine),
    };
    final text = !d.done ? l.whyCheckingDesc : (finding == null ? l.whyFineDesc : findingText(l, finding));
    return SprPageScaffold(
      title: l.whyTitle,
      leading: const ToolBack(),
      actions: SprRoundButton(icon: LucideIcons.fileText, tooltip: l.whyReport, onPressed: d.done ? () => _report(l) : null),
      footer: below ? Row(children: [Expanded(child: again), if (mend != null) ...[const SizedBox(width: 10), Expanded(child: mend)]]) : null,
      children: [
        SprPanel(
          radius: Radii.card,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              AnimatedContainer(
                duration: kMed,
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: tone.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(icon, size: 22, color: tone),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SprFadeText(title, style: AppText.heading.copyWith(color: c.ink)),
                    const SizedBox(height: 4),
                    // Two lines at all times: the sentence changes, the card's height doesn't.
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(38),
                      child: SprFadeText(text, maxLines: 2, style: AppText.secondary.copyWith(color: c.inkSecondary, height: 1.45)),
                    ),
                  ],
                ),
              ),
              if (!below) ...[const SizedBox(width: 12), if (mend != null) ...[mend, const SizedBox(width: 8)], again],
            ],
          ),
        ),
        const SizedBox(height: 12),
        SprPanel(
          radius: Radii.card,
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: [
            for (final step in CheckStep.values) _Row(d.checks.where((c) => c.step == step).firstOrNull ?? Check(step, CheckMark.waiting)),
          ]),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.check);
  final Check check;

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
              duration: kMed,
              child: check.mark == CheckMark.running
                  ? CircularProgressIndicator(key: const ValueKey('running'), strokeWidth: 2, color: c.accent)
                  : Icon(icon, key: ValueKey(check.mark), size: 18, color: check.mark == CheckMark.waiting ? c.hairline : color),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(name, style: AppText.body.copyWith(color: c.ink))),
          SprFadeText(word, style: AppText.secondary.copyWith(color: color)),
        ],
      ),
    );
  }
}
