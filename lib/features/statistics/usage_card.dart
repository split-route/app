import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../../core/format.dart';
import '../../core/platform.dart' show isAndroid;
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/site_icon.dart';
import '../../core/widgets/toast.dart';
import '../../domain/rule_match.dart';
import '../../domain/usage.dart';
import '../../l10n/app_localizations.dart';
import '../../link/daemon_link.dart' show usageApiRev;
import '../../models/models.dart';
import '../../native/installed_apps.dart';
import '../../state/app_state.dart';
import '../../state/connections.dart' show appMatch, programName;
import '../../state/prefs.dart';
import '../../state/services.dart' show syncProvider;
import '../../state/site_icons.dart';
import '../connections/connections_page.dart' show ProgramIcon;
import '../more/tool_page.dart';
import '../routing/add_to_rule.dart';
import '../routing/routing_page.dart' show actionIcon, actionTone;
import 'statistics_page.dart' show chartMotion;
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
    final title = Text(l.usageCardTitle, style: AppText.heading.copyWith(color: c.ink));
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
            for (final r in rows.take(_few)) UsageTile(r, by: by, names: names, most: rows.first.total, onTap: () => showUsageDetails(context, by, r)),
            if (rows.length > _few) ...[
              const SizedBox(height: 8),
              SprButton(l.usageShowAll(rows.length < usageListMax ? '${rows.length}' : '$usageListMax+'), onPressed: () => openTool(context, ref, Destination.usage, const UsagePage())),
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
    UsageBy.app => switch (key) { '' => l.usageUnknownApp, usageSpeedTests => l.usageSpeedTests, _ => _app(key)?.name ?? programName(key) },
    UsageBy.site => switch (key) { '' => l.usageNoName, usageOtherSites => l.usageOtherSites, _ => key },
    UsageBy.server => switch (key) { usageDirect => l.actionDirect, usageAuto => l.autoSelect, _ => _servers[key]?.name ?? l.usageDeletedServer },
  };

  Widget icon(UsageBy by, String key, AppColors c) {
    Widget sign(IconData i) => Icon(i, size: 18, color: c.inkSecondary);
    final flag = _servers[key]?.flag ?? '';
    return switch (by) {
      UsageBy.app when key == usageSpeedTests => sign(LucideIcons.gauge),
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

/// A number that rolls to its next value.
Widget _amount(BuildContext context, String text, TextStyle style, Color color) =>
    // A roller doesn't follow the system's text size by itself.
    TextRoller(text, style: style.copyWith(color: color, fontSize: MediaQuery.textScalerOf(context).scale(style.fontSize!)));

class _DownUp extends StatelessWidget {
  const _DownUp(this.row);
  final UsageTotal row;

  @override
  Widget build(BuildContext context) {
    final color = context.c.inkSecondary;
    // Two of them, so that one growing longer doesn't roll the other's digits.
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: [
        _amount(context, '↓ ${bytesText(row.down)}', AppText.secondary, color),
        const SizedBox(width: 12),
        _amount(context, '↑ ${bytesText(row.up)}', AppText.secondary, color),
      ],
    );
  }
}

/// One app, site or server: its data, and a bar of its share of the [most] any of them used. Both move to new values, so it is known by
/// what it is of: when two change places, neither runs from the other's numbers.
class UsageTile extends StatelessWidget {
  UsageTile(this.row, {required this.by, required this.names, required this.most, this.onTap}) : super(key: keyOf(by, row));
  final UsageTotal row;
  final UsageBy by;
  final UsageNames names;
  final int most;
  final VoidCallback? onTap;

  static Key keyOf(UsageBy by, UsageTotal row) => ValueKey((by, row.key));

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final name = names.name(by, row.key);
    final address = by == UsageBy.site && isUsageAddress(row.key);
    final tile = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        SizedBox.square(dimension: 24, child: Center(child: names.icon(by, row.key, c))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  // An address keeps its order in Persian, on the side the names are on.
                  textDirection: address ? TextDirection.ltr : null,
                  textAlign: address && context.isRtl ? TextAlign.right : null,
                  style: AppText.body.copyWith(color: c.ink),
                ),
              ),
              const SizedBox(width: 12),
              _amount(context, bytesText(row.total), AppText.bodyStrong, c.ink),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: ColoredBox(
                color: c.hairline,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: (row.total / math.max(1, most)).clamp(0.01, 1)),
                  duration: chartMotion(context),
                  curve: Curves.easeOut,
                  builder: (_, share, bar) => FractionallySizedBox(alignment: AlignmentDirectional.centerStart, widthFactor: share, child: bar),
                  child: SizedBox(height: 4, child: ColoredBox(color: c.accent)),
                ),
              ),
            ),
            const SizedBox(height: 4),
            _DownUp(row),
          ]),
        ),
      ]),
    );
    if (onTap == null) return MergeSemantics(child: tile);
    return SprPressable(
      onTap: onTap,
      semanticLabel: '$name, ${bytesText(row.total)}',
      builder: (_, hover, _, focused) => SprRowHighlight(on: hover || focused, child: tile),
    );
  }
}

/// What an app, a site or a server ([of], [row]) used, by the others it was with.
Future<void> showUsageDetails(BuildContext context, UsageBy of, UsageTotal row) => showAppDialog<void>(context, (_) => UsageDetails(of, row));

class UsageDetails extends ConsumerStatefulWidget {
  const UsageDetails(this.of, this.opened, {super.key});
  final UsageBy of;
  final UsageTotal opened;

  @override
  ConsumerState<UsageDetails> createState() => _UsageDetailsState();
}

/// One thing the details went to, as it was left.
class _Step {
  _Step(this.of, this.opened);
  final UsageBy of;
  final UsageTotal opened;

  /// What has no name is shown by its addresses first.
  late final nameless = of == UsageBy.site && opened.key.isEmpty;
  late final others = [if (nameless) UsageBy.site, for (final b in UsageBy.values) if (b != of) b];
  late var by = others.first;

  /// What was shown before another range has loaded: shown meanwhile, so the dialog doesn't change its size twice.
  late var now = opened;
  final rows = <UsageBy, List<UsageTotal>>{};
}

class _UsageDetailsState extends ConsumerState<UsageDetails> {
  /// From what was opened to what is on show: a row opens in the same dialog, with a way back.
  late final _path = [_Step(widget.of, widget.opened)];
  /// Its own: it starts with the page's, which stays as it is.
  late var _range = ref.read(statsRangeProvider);

  void _open(UsageBy of, UsageTotal row) => setState(() {
    // An app's site's app is the first one again: back to it, not ever deeper.
    final was = _path.indexWhere((s) => s.of == of && s.opened.key == row.key);
    was < 0 ? _path.add(_Step(of, row)) : _path.length = was + 1;
  });

  void _back() => setState(_path.removeLast);

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final step = _path.last, of = step.of, key = step.opened.key, by = step.by, range = _range;
    final names = UsageNames(l, ref);
    final now = step.now = ref.watch(usageTotalProvider((range, of, key))).value ?? step.now;
    // Both, so that the other tab is there at once.
    for (final b in step.others) {
      if (ref.watch(usageWithinProvider((range, of, key, b))).value case final loaded?) step.rows[b] = loaded;
    }
    final rows = step.rows[by];
    final name = names.name(of, key);
    // An app's path (its package on Android) or a domain; a server's id says nothing to anyone.
    final copied = switch (of) { UsageBy.app => key == usageSpeedTests ? '' : key, UsageBy.site => key == usageOtherSites ? '' : key, UsageBy.server => '' };
    final rule = copied.isEmpty ? const <RuleMatch>[] : of == UsageBy.app ? [?appMatch(name, key)] : hostMatches(key);
    final side = context.isCompact ? 16.0 : 24.0;
    final dialog = SprDialog(
      title: name,
      subtitle: copied.isEmpty || copied == name ? null : copied,
      subtitleLtr: true,
      leading: _path.length == 1
          ? names.icon(of, key, c)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SprRoundButton(
                  icon: context.isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
                  size: SprSize.small,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: _back,
                ),
                const SizedBox(width: 12),
                names.icon(of, key, c),
              ],
            ),
      width: 460,
      scrollable: false,
      // The list goes to the edge, for its scrollbar to be beside the numbers and not on them, and has room for the rows' highlight.
      bodyPadding: EdgeInsetsDirectional.fromSTEB(side - SprRowHighlight.reach, 4, 0, 20),
      trailing: copied.isEmpty
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: [
              if (rule.isNotEmpty) ...[
                SprRoundButton(icon: LucideIcons.listPlus, size: SprSize.small, tooltip: l.ruleAddTo, onPressed: () => unawaited(showAddToRule(context, rule))),
                const SizedBox(width: 6),
              ],
              SprRoundButton(
                icon: LucideIcons.copy,
                size: SprSize.small,
                tooltip: l.copy,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: copied));
                  if (context.mounted) showToast(context, l.copied);
                },
              ),
            ]),
      actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsetsDirectional.only(start: SprRowHighlight.reach, end: side),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _amount(context, bytesText(now.total), AppText.heading, c.ink),
                    const SizedBox(height: 4),
                    // Large text on a phone: smaller rather than cut.
                    FittedBox(fit: BoxFit.scaleDown, child: _DownUp(now)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SprSelect<StatsRange>(
                options: StatsRange.values,
                selected: range,
                title: l.usageRange,
                width: 120,
                label: (r) => statsRangeLabel(l, r),
                onChanged: (r) => setState(() => _range = r),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: EdgeInsetsDirectional.only(start: SprRowHighlight.reach, end: side),
            child: SprSegmentTabs<UsageBy>(
              options: step.others,
              selected: by,
              expand: true,
              label: (b) => step.nameless && b == UsageBy.site ? l.usageAddresses : usageByLabel(l, b),
              onChanged: (b) => setState(() => step.by = b),
            ),
          ),
          const SizedBox(height: 8),
          if (rows == null)
            const SizedBox(height: 96)
          else if (rows.isEmpty)
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(SprRowHighlight.reach, 32, side, 32),
              child: Text(l.nothingRecorded, textAlign: TextAlign.center, style: AppText.body.copyWith(color: c.inkSecondary)),
            )
          else
            Flexible(
              child: ListView.builder(
                key: PageStorageKey((of, key, by)), // back is to where the list was
                shrinkWrap: true,
                padding: EdgeInsetsDirectional.only(start: SprRowHighlight.reach, end: side),
                itemCount: rows.length + (rows.length >= usageListMax ? 1 : 0),
                findChildIndexCallback: (key) => usageIndexOf(by, rows, key),
                itemBuilder: (_, i) => i == rows.length ? const UsageLimitNote() : UsageTile(
                  rows[i],
                  by: by,
                  names: names,
                  most: rows.first.total,
                  onTap: () => _open(by, rows[i]),
                ),
              ),
            ),
        ],
      ),
    );
    // Android's back goes one step back too.
    return PopScope(
      canPop: !isAndroid || _path.length == 1,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: dialog,
    );
  }
}

/// The end of a list that has only the most used.
class UsageLimitNote extends StatelessWidget {
  const UsageLimitNote({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Text(AppL10n.of(context).usageLimited(usageListMax), textAlign: TextAlign.center, style: AppText.secondary.copyWith(color: context.c.inkSecondary)),
  );
}

/// Where the tile with [key] is now, for a lazy list to move it with its state.
int? usageIndexOf(UsageBy by, List<UsageTotal> rows, Key key) {
  final i = rows.indexWhere((r) => UsageTile.keyOf(by, r) == key);
  return i < 0 ? null : i;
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
