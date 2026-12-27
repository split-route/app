import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../control/approvals.dart';
import '../../control/ask_text.dart';
import '../../control/server.dart' show cliClient;
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../domain/deep_link.dart' show cleanLinkName;
import '../../l10n/app_localizations.dart';

var _open = false;

/// Shows what other programs ask for, one question after another, until none waits.
Future<void> showApprovals(BuildContext context, WidgetRef ref) async {
  if (_open) return;
  _open = true;
  try {
    while (context.mounted) {
      final a = ref.read(approvalsProvider);
      if (a == null) return;
      await showAppDialog<void>(context, (_) => _ApprovalDialog(a));
      // Closed without an answer (Esc, a click beside it): a no.
      if (context.mounted) ref.read(approvalsProvider.notifier).answer(a, false);
    }
  } finally {
    _open = false;
  }
}

class _ApprovalDialog extends ConsumerWidget {
  const _ApprovalDialog(this.approval);
  final Approval approval;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    // Answered here, out of time, or its program left. This dialog's own route: another one may be over it.
    ref.listen(approvalsProvider, (_, now) {
      final route = ModalRoute.of(context);
      if (now != approval && route != null && route.isActive) Navigator.of(context).removeRoute(route);
    });
    void answer(bool yes) => ref.read(approvalsProvider.notifier).answer(approval, yes);
    final ask = approval.ask, name = cleanLinkName(approval.client);
    final danger = askForGood(ask);
    return SprDialog(
      title: askTitle(l, ask),
      width: 460,
      leading: SprIconTile(icon: approval.client == cliClient ? LucideIcons.terminal : LucideIcons.bot, tone: danger ? c.danger : c.accent),
      actions: [
        SprButton(l.askDeny, onPressed: () => answer(false)),
        SprButton(l.askAllow, kind: danger ? SprButtonKind.danger : SprButtonKind.solid, onPressed: () => answer(true)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            [approval.client == cliClient ? l.askFromCli : l.askFrom(name.isEmpty ? '?' : name), if (danger) l.askForGood].join(' '),
            style: AppText.body.copyWith(color: c.inkSecondary, height: 1.45),
          ),
          if (ask.details.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: c.inset, borderRadius: BorderRadius.circular(Radii.panel)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final d in ask.details) Text(d, textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: AppText.mono(12, 500).copyWith(color: c.ink, height: 1.6)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
