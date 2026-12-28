import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/toast.dart';
import '../../domain/describe.dart' show flagOf;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart' show Server;
import '../../state/pool_exits.dart';
import '../../store/database.dart' show AutoMode;
import '../servers/auto_select.dart' show autoModeIcon, autoModeLabel;

/// Every address the connections leave from while Auto spreads them, each with its servers, and how [mode] spreads them.
Future<void> showPoolExits(BuildContext context, AutoMode? mode) => showAppDialog<void>(context, (_) => _ExitsDialog(mode));

class _ExitsDialog extends ConsumerWidget {
  const _ExitsDialog(this.mode);
  final AutoMode? mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final exits = ref.watch(poolExitsProvider);
    return SprDialog(
      title: l.exitIps,
      width: 440,
      actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mode case final m?) ...[_ModeBox(m), const SizedBox(height: 8)],
          for (final x in exits.known) _ExitRow(servers: x.servers, exit: x),
          if (exits.unknown.isNotEmpty) _ExitRow(servers: exits.unknown),
        ],
      ),
    );
  }
}

/// Which of Auto's modes spreads the connections, and whether by site or one by one.
class _ModeBox extends StatelessWidget {
  const _ModeBox(this.mode);
  final AutoMode mode;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: c.hairline), borderRadius: BorderRadius.circular(Radii.row)),
      child: Row(
        children: [
          SprIconTile(icon: autoModeIcon(mode), tone: c.accent, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(autoModeLabel(l, mode), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(color: c.ink)),
                const SizedBox(height: 2),
                Text(mode.strategy == 'round_robin' ? l.exitIpsByConnection : l.exitIpsBySite, style: AppText.secondary.copyWith(color: c.inkSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExitRow extends StatelessWidget {
  const _ExitRow({required this.servers, this.exit});
  final List<Server> servers;

  /// Null for the servers whose address is not found out yet.
  final PoolExit? exit;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final x = exit;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Center(
              child: x == null ? Icon(LucideIcons.globe, size: 18, color: c.inkSecondary) : SprFlagIcon(flagOf(x.country), size: 24, network: x.provider),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (x == null)
                  Text(l.exitIpUnknown, style: AppText.body.copyWith(color: c.inkSecondary))
                else
                  FittedBox(fit: BoxFit.scaleDown, child: Text(x.ip, textDirection: TextDirection.ltr, style: AppText.mono(14, 600).copyWith(color: c.ink))),
                for (final s in servers) Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.secondary.copyWith(color: c.inkSecondary)),
              ],
            ),
          ),
          if (x != null) ...[
            const SizedBox(width: 8),
            SprRoundButton(
              icon: LucideIcons.copy,
              size: SprSize.small,
              tooltip: l.copy,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: x.ip));
                if (context.mounted) showToast(context, l.copied);
              },
            ),
          ],
        ],
      ),
    );
  }
}
