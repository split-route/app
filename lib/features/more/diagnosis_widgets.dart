import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/diagnosis.dart';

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

/// What gets around the finding: a row each with its button, the best first; while they are looked for, how far that is.
class DiagnosisFixes extends ConsumerWidget {
  const DiagnosisFixes(this.d, {super.key});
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
                Expanded(child: SprFadeText(d.searching ? l.fixSearching : l.fixTitle, style: context.t.heading.copyWith(color: c.ink))),
                if (d.searching) Text(l.fixTried(d.tried, d.total), style: context.t.label.copyWith(color: c.inkSecondary)),
              ],
            ),
          ),
          if (d.searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
              child: SprProgressBar(d.total == 0 ? null : d.tried / d.total),
            )
          else if (d.total > 0 && !tried)
            Padding(padding: const EdgeInsets.fromLTRB(20, 2, 20, 10), child: Text(l.fixNone, style: context.t.label.copyWith(color: c.inkSecondary, height: 1.45))),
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
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodyStrong.copyWith(color: c.ink)),
                const SizedBox(height: 2),
                Text(works ? l.fixWorks(fix.ms) : text, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.t.label.copyWith(color: works ? c.success : c.inkSecondary)),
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

String stepName(AppL10n l, CheckStep s) => switch (s) {
  CheckStep.service => l.whyStepService,
  CheckStep.internet => l.whyStepInternet,
  CheckStep.server => l.whyStepServer,
  CheckStep.signIn => l.whyStepSignIn,
  CheckStep.connection => l.whyStepConnection,
  CheckStep.warp => 'WARP',
  CheckStep.websites => l.whyStepWebsites,
  CheckStep.rules => l.whyStepRules,
};

(IconData, Color, String) stepMark(AppL10n l, AppColors c, Check check) => switch (check.mark) {
  CheckMark.ok => (LucideIcons.circleCheck, c.success, check.why.startsWith('ms:') ? '${check.why.substring(3)} ms' : l.whyOk),
  CheckMark.warn => (LucideIcons.triangleAlert, c.warning, l.whyLook),
  CheckMark.fail => (LucideIcons.circleX, c.danger, l.whyProblem),
  CheckMark.skipped => (LucideIcons.circleMinus, c.inkSecondary, l.whySkipped),
  CheckMark.running || CheckMark.waiting => (LucideIcons.circle, c.inkSecondary, ''),
};

/// One thing that was checked: its mark, its name, and in a word how it is.
class CheckRow extends StatelessWidget {
  const CheckRow(this.icon, this.tone, this.name, {super.key, this.word = '', this.why, this.busy = false});
  CheckRow.step(AppL10n l, AppColors c, Check check, {Key? key})
    : this(stepMark(l, c, check).$1, check.mark == CheckMark.waiting ? c.hairline : stepMark(l, c, check).$2, stepName(l, check.step), key: key, word: stepMark(l, c, check).$3, busy: check.mark == CheckMark.running);

  final IconData icon;
  final Color tone;
  final String name, word;

  /// Under the name.
  final String? why;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 18,
            child: AnimatedSwitcher(
              duration: Motion.medium,
              child: busy ? CircularProgressIndicator(key: const ValueKey('running'), strokeWidth: 2, color: c.accent) : Icon(icon, key: ValueKey((icon, tone)), size: 18, color: tone),
            ),
          ),
          const SizedBox(width: Space.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.t.body.copyWith(color: c.ink)),
                if (why case final w?) Text(w, style: context.t.label.copyWith(color: c.inkSecondary)),
              ],
            ),
          ),
          if (word.isNotEmpty) ...[const SizedBox(width: Space.m), Text(word, style: context.t.label.copyWith(color: tone))],
        ],
      ),
    );
  }
}
