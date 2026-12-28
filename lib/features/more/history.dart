import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/test_history.dart';

/// Opens the list of the earlier tests; [onPick] gets the one chosen. Nothing is there before the first test.
class HistoryButton<T extends Object> extends ConsumerWidget {
  const HistoryButton({super.key, required this.history, required this.row, required this.onPick, this.enabled = true});
  final NotifierProvider<TestHistory<T>, List<T>> history;
  final Widget Function(BuildContext context, T run) row;
  final ValueChanged<T> onPick;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(history).isEmpty) return const SizedBox.shrink();
    return SprRoundButton(
      icon: LucideIcons.history,
      tooltip: AppL10n.of(context).testHistory,
      onPressed: enabled
          ? () async {
              final run = await showAppDialog<T>(context, (_) => _HistoryDialog(history: history, row: row));
              if (run != null && context.mounted) onPick(run);
            }
          : null,
    );
  }
}

class _HistoryDialog<T extends Object> extends ConsumerWidget {
  const _HistoryDialog({required this.history, required this.row});
  final NotifierProvider<TestHistory<T>, List<T>> history;
  final Widget Function(BuildContext context, T run) row;

  Future<void> _delete(BuildContext context, WidgetRef ref, T run) async {
    final l = AppL10n.of(context);
    final r = await showConfirm(context, title: l.testHistoryDelete, message: l.testHistoryDeleteMsg, confirmLabel: l.delete, destructive: true);
    if (!r.ok || !context.mounted) return;
    ref.read(history.notifier).remove(run);
    if (ref.read(history).isEmpty) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final runs = ref.watch(history);
    final side = context.isCompact ? 16.0 : 24.0;
    return SprDialog(
      title: l.testHistory,
      width: 460,
      scrollable: false,
      // What is in a row lines up with the title and with Clear.
      bodyPadding: EdgeInsets.fromLTRB(side - 12, 0, side - 12, 12),
      trailing: SprButton(
        l.testHistoryClear,
        icon: LucideIcons.trash2,
        kind: SprButtonKind.danger,
        onPressed: () async {
          final r = await showConfirm(context, title: l.testHistoryClear, message: l.testHistoryClearMsg, confirmLabel: l.delete, destructive: true);
          if (!r.ok || !context.mounted) return;
          ref.read(history.notifier).clear();
          Navigator.pop(context);
        },
      ),
      actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: runs.length,
        itemBuilder: (context, i) => SprPressable(
          key: ObjectKey(runs[i]),
          onTap: () => Navigator.pop(context, runs[i]),
          builder: (context, hover, pressed, focused) => focusRing(
            context,
            focused,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: pressed ? c.control : (hover ? c.hover : Colors.transparent), borderRadius: BorderRadius.circular(Radii.row)),
              child: Row(
                children: [
                  Expanded(child: row(context, runs[i])),
                  const SizedBox(width: 12),
                  SprRoundButton(icon: LucideIcons.trash2, tooltip: l.delete, onPressed: () => _delete(context, ref, runs[i])),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
