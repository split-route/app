import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/site_icon.dart';
import '../../domain/usage.dart';
import '../../l10n/app_localizations.dart';
import '../../link/daemon_link.dart' show usageApiRev;
import '../../models/models.dart';
import '../../native/installed_apps.dart';
import '../../state/app_state.dart';
import '../../state/connections.dart' show programName;
import '../../state/prefs.dart';
import '../../state/services.dart' show syncProvider;
import '../../state/site_icons.dart';
import '../connections/connections_page.dart' show ProgramIcon;
import '../more/tool_page.dart';
import '../routing/routing_page.dart' show actionIcon, actionTone;
import 'usage_page.dart';

String statsRangeLabel(AppL10n l, StatsRange r) => switch (r) { StatsRange.today => l.rangeToday, StatsRange.week => l.rangeWeek, StatsRange.month => l.rangeMonth, StatsRange.threeMonths => l.range3Months };
String usageByLabel(AppL10n l, UsageBy by) => switch (by) { UsageBy.app => l.usageApps, UsageBy.site => l.usageSites, UsageBy.server => l.usageServers };

/// The apps, sites or servers that used the most in a range; the rest are on [UsagePage].
class UsageCard extends ConsumerStatefulWidget {
  const UsageCard({super.key, required this.range});
  final StatsRange range;

  @override
  ConsumerState<UsageCard> createState() => _UsageCardState();
}

class _UsageCardState extends ConsumerState<UsageCard> {
  static const _few = 5;

  /// What was shown before another tab or range has loaded: shown meanwhile, so the charts below don't jump up and back.
  (UsageBy, List<UsageTotal>)? _last;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final chosen = ref.watch(usageByProvider);
    final loaded = ref.watch(usageProvider((widget.range, chosen))).value;
    if (loaded != null) _last = (chosen, loaded);
    final by = _last?.$1 ?? chosen, rows = _last?.$2;
    // Not recorded (any more): what there is stays on show, an empty card doesn't.
    if (!(ref.pref(K.statistics) && ref.pref(K.usage)) && (rows?.isEmpty ?? true)) return const SizedBox.shrink();
    final names = UsageNames(l, ref);
    final title = Text(l.usageCardTitle, style: AppText.bodyStrong.copyWith(color: c.ink));
    final tabs = SprSegmentTabs<UsageBy>(
      options: UsageBy.values,
      selected: chosen,
      expand: context.isCompact,
      label: (b) => usageByLabel(l, b),
      onChanged: ref.read(usageByProvider.notifier).choose,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SprPanel(
        radius: Radii.card,
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (context.isCompact) ...[title, const SizedBox(height: 12), tabs] else Row(children: [Expanded(child: title), tabs]),
          const SizedBox(height: 8),
          if (rows == null)
            const SizedBox(height: 96)
          else if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              child: Text(l.usageEmpty, textAlign: TextAlign.center, style: AppText.body.copyWith(color: c.inkSecondary)),
            )
          else ...[
            for (final r in rows.take(_few)) UsageTile(r, by: by, names: names, most: rows.first.total),
            if (rows.length > _few) ...[
              const SizedBox(height: 8),
              SprButton(l.usageShowAll(rows.length), onPressed: () => openTool(context, ref, Destination.usage, const UsagePage())),
            ],
          ],
        ]),
      ),
    );
  }
}

/// What the stored keys are called, and their icons. For a build: it watches what the names come from.
class UsageNames {
  UsageNames(this.l, WidgetRef ref)
    : _apps = ref.watch(trafficAppsProvider).value ?? const [],
      _servers = {for (final s in ref.watch(serversProvider.select((s) => s.servers))) s.id: s};
  final AppL10n l;
  final List<InstalledApp> _apps;
  final Map<String, Server> _servers;
  final _found = <String, InstalledApp?>{};

  InstalledApp? _app(String key) => key.isEmpty ? null : _found.putIfAbsent(key, () => appOfProgram(_apps, key));

  String name(UsageBy by, String key) => switch (by) {
    UsageBy.app => key.isEmpty ? l.usageUnknownApp : _app(key)?.name ?? programName(key),
    UsageBy.site => switch (key) { '' => l.usageNoName, usageOtherSites => l.usageOtherSites, _ => key },
    UsageBy.server => switch (key) { usageDirect => l.actionDirect, usageAuto => l.autoSelect, _ => _servers[key]?.name ?? l.usageDeletedServer },
  };

  Widget icon(UsageBy by, String key, AppColors c) {
    Widget sign(IconData i) => Icon(i, size: 18, color: c.inkSecondary);
    final flag = _servers[key]?.flag ?? '';
    return switch (by) {
      UsageBy.app => ProgramIcon(_app(key), known: key.isNotEmpty, size: 24),
      UsageBy.site => _SiteIcon(key),
      UsageBy.server => switch (key) {
        usageDirect => Icon(actionIcon(RuleAction.direct), size: 18, color: actionTone(c, RuleAction.direct)),
        usageAuto => sign(LucideIcons.shuffle),
        _ => flag.isEmpty ? sign(LucideIcons.server) : SprFlagIcon(flag, size: 20),
      },
    };
  }
}

class _SiteIcon extends ConsumerWidget {
  const _SiteIcon(this.site);
  final String site;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SprSiteIcon(site, picture: ref.watch(siteIconProvider(site)).value);
}

/// One app, site or server: its data, and a bar of its share of the [most] any of them used.
class UsageTile extends StatelessWidget {
  const UsageTile(this.row, {super.key, required this.by, required this.names, required this.most});
  final UsageTotal row;
  final UsageBy by;
  final UsageNames names;
  final int most;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final small = AppText.secondary.copyWith(color: c.inkSecondary);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          SizedBox.square(dimension: 24, child: Center(child: names.icon(by, row.key, c))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(names.name(by, row.key), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(color: c.ink))),
                const SizedBox(width: 12),
                Text(bytesText(row.total), textDirection: TextDirection.ltr, style: AppText.bodyStrong.copyWith(color: c.ink)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: ColoredBox(
                  color: c.hairline,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: (row.total / math.max(1, most)).clamp(0.01, 1),
                    child: SizedBox(height: 4, child: ColoredBox(color: c.accent)),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text('↓ ${bytesText(row.down)}   ↑ ${bytesText(row.up)}', textDirection: TextDirection.ltr, style: small),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// What Statistics records, and clearing it.
Future<void> showStatisticsOptions(BuildContext context, WidgetRef ref) async {
  final clear = await showAppDialog<bool>(context, (_) => const _StatisticsOptions());
  if (clear != true || !context.mounted) return;
  final l = AppL10n.of(context);
  final sure = await showConfirm(context, title: l.deleteStats, message: l.deleteStatsMsg, confirmLabel: l.delete, destructive: true);
  if (sure.ok) await ref.read(trafficLogProvider.notifier).reset();
}

class _StatisticsOptions extends ConsumerWidget {
  const _StatisticsOptions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final rev = ref.watch(syncProvider.select((s) => s.status?.apiRev));
    final old = rev != null && rev < usageApiRev;
    final on = ref.pref(K.statistics);
    void set(PrefKey<bool> key, bool v) => unawaited(ref.read(trafficLogProvider.notifier).setRecording(key, v));
    return SprDialog(
      title: l.statistics,
      width: 420,
      actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
      child: SprSection(gap: 0, boxed: false, children: [
        SprToggleRow(title: l.statsRecord, subtitle: l.statsRecordDesc, value: on, onChanged: (v) => set(K.statistics, v)),
        SprToggleRow(
          title: l.usageRecord,
          subtitle: old ? l.usageOldService : l.usageRecordDesc,
          value: on && !old && ref.pref(K.usage),
          enabled: on && !old,
          onChanged: (v) => set(K.usage, v),
        ),
        SprFormRow(icon: Icon(LucideIcons.trash2, size: 17, color: context.c.danger), title: l.deleteStats, onTap: () => Navigator.pop(context, true)),
      ]),
    );
  }
}
