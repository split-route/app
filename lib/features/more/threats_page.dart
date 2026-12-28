import 'dart:async';
import 'dart:io' show Process;
import 'dart:math' show max;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart' show failureText;
import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/rule_match.dart' show hostMatches;
import '../../domain/threats.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../native/installed_apps.dart';
import '../../state/app_state.dart';
import '../../state/connections.dart' show programName;
import '../../state/prefs.dart';
import '../../state/threats.dart';
import '../connections/connections_page.dart' show ProgramIcon;
import '../connections/connections_page.dart' show connectionKind;
import '../routing/add_to_rule.dart' show showAddToRule;
import 'tool_page.dart';

void openThreats(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.threats, const ThreatsPage());

String _appName(AppL10n l, InstalledApp? app, Threat t) => app?.name ?? (t.ping ? l.connPing : t.app.isEmpty ? l.threatUnknownApp : programName(t.app));

/// The threat protection rule's switch, the notifications', and what it blocked.
class ThreatsPage extends ConsumerStatefulWidget {
  const ThreatsPage({super.key});

  @override
  ConsumerState<ThreatsPage> createState() => _ThreatsPageState();
}

class _ThreatsPageState extends ConsumerState<ThreatsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _seen());
  }

  void _seen() {
    if (mounted) unawaited(ref.read(threatWatchProvider.notifier).seen());
  }

  Future<void> _clear() async {
    final l = AppL10n.of(context);
    final r = await showConfirm(context, title: l.testHistoryClear, message: l.threatsClearMsg, confirmLabel: l.delete, destructive: true);
    if (r.ok && mounted) await ref.read(threatWatchProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final rule = ref.watch(threatRuleProvider);
    final progress = rule == null || !rule.enabled ? null : ref.watch(rulesProvider.select((s) => s.rules.where((r) => r.id == rule.id).firstOrNull?.progress));
    final threats = ref.watch(threatsProvider).value ?? const <Threat>[];
    final apps = ref.watch(trafficAppsProvider).value ?? const <InstalledApp>[];
    return SprPageScaffold(
      title: l.threatsTitle,
      leading: const ToolBack(),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(l.threatsPageDesc, style: AppText.body.copyWith(color: c.inkSecondary, height: 1.45)),
        ),
        SprSection(
          children: [
            SprToggleRow(
              title: l.threatsBlock,
              subtitle: progress != null
                  ? l.threatsDownloading(NumberFormat.percentPattern(l.localeName).format(progress))
                  : rule != null && rule.enabled && rule.fetchedAt == null
                  ? l.threatsNoLists
                  : null,
              value: rule != null && rule.enabled && rule.action == 'block',
              enabled: rule != null,
              onChanged: (v) => unawaited(ref.read(rulesProvider.notifier).setEnabled(rule!.id, v)),
            ),
            if (progress != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(value: progress == 0 ? null : progress, minHeight: 4, color: c.accent, backgroundColor: c.control),
                ),
              )
            else if (rule != null && rule.enabled && rule.lastError.isNotEmpty)
              SprFormRow(
                icon: Icon(LucideIcons.triangleAlert, size: 18, color: c.warning),
                title: failureText(l.threatsRetrying, rule.lastError),
                beside: true,
                trailing: SprButton(l.retry, size: SprSize.small, onPressed: () => unawaited(ref.read(rulesProvider.notifier).retryDownload(rule.id))),
              ),
            if (isMacOS || isAndroid)
              SprToggleRow(
                title: l.threatsNotify,
                subtitle: l.threatsNotifyDesc,
                value: ref.pref(K.threatNotice),
                onChanged: (v) {
                  _seen(); // what came while it was off is on this page
                  unawaited(ref.read(prefsProvider.notifier).set(K.threatNotice, v));
                },
              ),
          ],
        ),
        SprSection(
          title: l.threatsBlocked,
          action: threats.isEmpty
              ? null
              : SprButton(l.testHistoryClear, icon: LucideIcons.trash2, kind: SprButtonKind.plain, tone: c.inkSecondary, size: SprSize.small, onPressed: _clear),
          children: [
            if (threats.isEmpty) SprFormRow(title: l.threatsNone),
            for (final t in threats.take(200))
              SprFormRow(
                icon: ProgramIcon(appOfProgram(apps, t.app), known: t.app.isNotEmpty),
                title: _appName(l, appOfProgram(apps, t.app), t),
                subtitle: '\u2068${t.site}\u2069 · ${l.threatAttempts(t.attempts)}',
                trailing: Text(_when(context, t.last), style: AppText.secondary.copyWith(color: c.inkSecondary)),
                beside: true,
                onTap: () => showAppDialog<void>(context, (_) => _ThreatDialog(t)),
              ),
          ],
        ),
      ],
    );
  }
}

/// The time of today, else the day.
String _when(BuildContext context, int ms) {
  final m = MaterialLocalizations.of(context), at = DateTime.fromMillisecondsSinceEpoch(ms);
  return DateUtils.isSameDay(at, DateTime.now()) ? m.formatTimeOfDay(TimeOfDay.fromDateTime(at), alwaysUse24HourFormat: true) : m.formatShortMonthDay(at);
}

class _ThreatDialog extends ConsumerWidget {
  const _ThreatDialog(this.threat);
  final Threat threat;

  Future<void> _allow(BuildContext context, WidgetRef ref) async {
    final rule = ref.read(rulesProvider).rules.where((r) => r.id == ref.read(threatRuleProvider)?.id).firstOrNull;
    await showAddToRule(context, hostMatches(threat.site), action: RuleAction.tunnel, decidedBy: rule);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final t = threat;
    final app = appOfProgram(ref.watch(trafficAppsProvider).value ?? const [], t.app);
    final file = isMacOS && t.app.startsWith('/');
    final signed = file ? ref.watch(signatureProvider(t.app)) : null;
    final signature = signed?.value;
    String at(int ms) => '${_when(context, ms)}${DateUtils.isSameDay(DateTime.fromMillisecondsSinceEpoch(ms), DateTime.now()) ? '' : ', ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(DateTime.fromMillisecondsSinceEpoch(ms)), alwaysUse24HourFormat: true)}'}';
    // The last says a value is written left to right in every language.
    final rows = <(String, String, bool, Color)>[
      (l.connApp, t.ping ? l.connPingApp : t.app.isEmpty ? l.threatUnknownApp : t.app, t.app.isNotEmpty, c.ink),
      if (signed != null && signed.isLoading)
        (l.threatSignedBy, l.threatChecking, false, c.inkSecondary)
      else if (signature != null)
        (l.threatSignedBy, signature.by ?? l.threatUnsigned, signature.by != null, signature.by == null ? c.danger : c.ink),
      if (t.addresses.isNotEmpty) (l.connAddress, t.addresses.join('\n'), true, c.ink),
      if (t.ports.isNotEmpty) (l.connPort, t.ports.join(', '), true, c.ink),
      if (t.kinds.isNotEmpty) (l.connKind, [for (final (network, protocol) in t.kinds) connectionKind(l, network, protocol)].join('\n'), true, c.ink),
      (l.connAttempts, '${t.attempts}', true, c.ink),
      (l.connFirstTry, at(t.first), false, c.ink),
      (l.connLastTry, at(t.last), false, c.ink),
    ];
    return SprDialog(
      title: _appName(l, app, t),
      subtitle: t.site,
      subtitleLtr: true,
      leading: ProgramIcon(app, known: t.app.isNotEmpty),
      width: 480,
      footer: Align(alignment: AlignmentDirectional.centerStart, child: SprButton(l.threatAllow, onPressed: () => unawaited(_allow(context, ref)))),
      actions: [
        if (file && signature != null) SprButton(l.threatShowFile, onPressed: () => unawaited(Process.run('/usr/bin/open', ['-R', t.app]))),
        SprButton(l.close, onPressed: () => Navigator.pop(context)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectionArea(
            child: Column(
              children: [
                for (final (name, value, ltr, tone) in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 110, child: Text(name, style: AppText.body.copyWith(color: c.inkSecondary))),
                        Expanded(child: Text(value, textDirection: ltr ? TextDirection.ltr : null, textAlign: TextAlign.start, style: AppText.body.copyWith(color: tone))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(t.byBrowser ? l.threatAdviceBrowser : l.threatAdviceProgram, style: AppText.secondary.copyWith(color: c.inkSecondary, height: 1.45)),
        ],
      ),
    );
  }
}

bool _asking = false;

/// Tells of the threats that programs reached for and the person has not seen, in one dialog; those that come meanwhile get the next one.
Future<void> showUnseenThreats(BuildContext context, WidgetRef ref) async {
  final threats = ref.read(unseenThreatsProvider);
  if (threats.isEmpty || _asking) return;
  _asking = true;
  try {
    final l = AppL10n.of(context), watch = ref.read(threatWatchProvider.notifier);
    final t = threats.first, programs = threats.map((t) => t.app).toSet().length;
    final what = programs > 1
        ? l.threatAlertMany(programs)
        : t.app.isEmpty
        ? l.threatAlertUnknown(t.site)
        : l.threatAlert(programName(t.app), t.site);
    final details = (await showConfirm(context, title: l.threatAlertTitle, message: '$what\n\n${l.threatAdviceProgram}', confirmLabel: l.details, cancelLabel: l.close)).ok;
    await watch.seen(threats.map((t) => t.told).reduce(max));
    if (details && context.mounted) openThreats(context, ref);
  } finally {
    _asking = false;
  }
  if (context.mounted) unawaited(showUnseenThreats(context, ref));
}
