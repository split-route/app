import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/swipe_pager.dart';
import '../../domain/usage.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../more/tool_page.dart';
import 'usage_card.dart';

/// Every app, site and server of a range, the most used first. The range and the tab are Statistics' own: they are the same in both.
class UsagePage extends ConsumerStatefulWidget {
  const UsagePage({super.key});

  @override
  ConsumerState<UsagePage> createState() => _UsagePageState();
}

class _UsagePageState extends ConsumerState<UsagePage> {
  String _query = '';

  /// Where a swipe has the lists, for the tabs' pill (a phone's).
  final _progress = ValueNotifier<double?>(null);

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final compact = context.isCompact;
    final range = ref.watch(statsRangeProvider), by = ref.watch(usageByProvider);
    final go = ref.read(usageByProvider.notifier).choose;
    final names = UsageNames(l, ref);
    // All three, so that a swipe's neighbor is there.
    final rows = {for (final b in UsageBy.values) b: ref.watch(usageListProvider((range, b))).value};
    final gutter = compact ? 16.0 : 24.0;
    final q = _query.trim().toLowerCase();

    // A list that is not whole is searched where all of it is.
    final found = q.isEmpty || (rows[UsageBy.site]?.length ?? 0) < usageListMax ? null : ref.watch(usageFoundProvider((range, q))).value;

    Widget listOf(UsageBy b) {
      final all = rows[b];
      if (all == null) return const SizedBox.expand();
      final shown = q.isEmpty
          ? all
          : b == UsageBy.site && found != null
          ? found
          : [for (final r in all) if (names.name(b, r.key).toLowerCase().contains(q)) r];
      if (shown.isEmpty) {
        return Center(
          child: SingleChildScrollView(
            child: all.isEmpty
                ? SprEmptyState(icon: LucideIcons.chartNoAxesColumn, title: l.usageCardTitle, message: l.nothingRecorded)
                : SprEmptyState(icon: LucideIcons.search, title: l.connNoMatch, message: l.usageNoMatchMsg),
          ),
        );
      }
      return ListView.builder(
        key: ValueKey((b, range)),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 16 + MediaQuery.viewPaddingOf(context).bottom),
        itemCount: shown.length + (shown.length >= usageListMax ? 1 : 0),
        findChildIndexCallback: (key) => usageIndexOf(b, shown, key),
        itemBuilder: (_, i) => i == shown.length
            ? const UsageLimitNote()
            : UsageTile(shown[i], by: b, names: names, most: all.first.total, onTap: () => showUsageDetails(context, b, shown[i])),
      );
    }

    final tabs = ValueListenableBuilder(
      valueListenable: _progress,
      builder: (_, at, _) => SprSegmentTabs<UsageBy>(options: UsageBy.values, selected: by, position: at, expand: compact, label: (b) => usageByLabel(l, b), onChanged: go),
    );
    return SprPageScaffold(
      title: l.usageCardTitle,
      leading: const ToolBack(),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 12),
                child: Column(
                  children: [
                    Align(alignment: AlignmentDirectional.centerStart, child: tabs),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: SprSearchField(value: _query, hint: l.search, onChanged: (v) => setState(() => _query = v))),
                        const SizedBox(width: 8),
                        SprSelect<StatsRange>(
                          options: StatsRange.values,
                          selected: range,
                          title: l.usageRange,
                          width: compact ? 120 : 150,
                          size: SprSize.large,
                          label: (r) => statsRangeLabel(l, r),
                          onChanged: (r) => ref.setPref(K.statsRange, r.name),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: compact ? SprSwipePager<UsageBy>(pages: UsageBy.values, current: by, progress: _progress, onGo: go, pageOf: listOf, child: listOf(by)) : listOf(by),
              ),
            ],
          ),
        ),
      ),
      children: const [],
    );
  }
}
