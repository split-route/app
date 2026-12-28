import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart' show SprFormRow;
import '../../domain/server_risk.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/server_risk.dart';

String riskText(AppL10n l, ServerRisk r) => switch (r) {
  ServerRisk.identity => l.riskIdentity,
  ServerRisk.plain => l.riskPlain,
  ServerRisk.weak => l.riskWeak,
};

/// Says that something is not safe; a click tells why. A phone has no room for the word.
class RiskBadge extends StatelessWidget {
  const RiskBadge({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final tone = context.c.warning;
    return SprPressable(
      onTap: onTap,
      semanticLabel: l.riskBadge,
      tooltip: l.riskBadge,
      builder: (context, _, _, focused) => focusRing(
        context,
        focused,
        context.isCompact ? Padding(padding: const EdgeInsets.all(6), child: Icon(LucideIcons.shieldAlert, size: 18, color: tone)) : SprPill(l.riskBadge, tone: tone),
        radius: 8,
      ),
    );
  }
}

/// Why a server is not safe, and what to do about it.
Future<void> showServerRisks(BuildContext context, String name, List<ServerRisk> risks) => showAppDialog<void>(context, (context) {
  final l = AppL10n.of(context);
  return SprDialog(
    title: l.riskTitle,
    subtitle: name,
    width: 440,
    actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
    child: _Reasons(risks),
  );
});

/// Why a subscription's address is not safe.
Future<void> showPlainSubscription(BuildContext context, String name) => showAppDialog<void>(context, (context) {
  final l = AppL10n.of(context);
  return SprDialog(
    title: l.subPlainTitle,
    subtitle: name,
    width: 440,
    actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
    child: Text(l.subPlainDesc, style: context.t.body.copyWith(color: context.c.inkSecondary, height: 1.45)),
  );
});

/// Every server that is not safe; a click on one tells why.
Future<void> showUnsafeServers(BuildContext context) => showAppDialog<void>(
  context,
  (_) => Consumer(
    builder: (context, ref, _) {
      final l = AppL10n.of(context);
      final risks = ref.watch(serverRisksProvider);
      return SprDialog(
        title: l.secServers,
        subtitle: l.secServersBad(risks.length),
        width: 440,
        actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in ref.watch(serversProvider).servers)
              if (risks[s.id] case final r?)
                SprFormRow(title: s.name, subtitle: s.protocol, beside: true, trailing: const SprChevron(), onTap: () => showServerRisks(context, s.name, r)),
          ],
        ),
      );
    },
  ),
);

/// Asks whether servers that are not safe may be used, the first time they would be.
Future<bool> showUnsafeQuestion(BuildContext context, WidgetRef ref, UnsafeQuestion q) async {
  final names = {for (final s in ref.read(serversProvider).servers) s.id: s.name};
  final ids = q.servers.keys.toList();
  final all = {for (final r in q.servers.values) ...r}.toList()..sort((a, b) => a.index - b.index);
  return await showAppDialog<bool>(context, (context) {
        final l = AppL10n.of(context);
        final c = context.c;
        return SprDialog(
          title: l.riskAskTitle,
          subtitle: ids.length == 1 ? names[ids.single] : null,
          width: 440,
          actions: [
            SprButton(l.cancel, onPressed: () => Navigator.pop(context, false)),
            SprButton(l.riskAskYes, kind: SprButtonKind.danger, onPressed: () => Navigator.pop(context, true)),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ids.length > 1) ...[
                Text(l.riskAskAuto(ids.length), style: context.t.body.copyWith(color: c.ink)),
                const SizedBox(height: 4),
                Text(
                  // The bidi marks keep a name in the other direction from moving the ones beside it.
                  [for (final id in ids.take(_named)) '\u2068${names[id] ?? id}\u2069', if (ids.length > _named) '…'].join('\n'),
                  style: context.t.label.copyWith(color: c.inkSecondary, height: 1.5),
                ),
                const SizedBox(height: 14),
              ],
              _Reasons(all),
            ],
          ),
        );
      }) ??
      false;
}

const _named = 5;

class _Reasons extends StatelessWidget {
  const _Reasons(this.risks);
  final List<ServerRisk> risks;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final r in risks)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.only(top: 2), child: Icon(LucideIcons.shieldAlert, size: 17, color: c.warning)),
                const SizedBox(width: 10),
                Expanded(child: Text(riskText(l, r), style: context.t.body.copyWith(color: c.ink, height: 1.45))),
              ],
            ),
          ),
        Text(l.riskAdvice, style: context.t.label.copyWith(color: c.inkSecondary, height: 1.45)),
      ],
    );
  }
}
