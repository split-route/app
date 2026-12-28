import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart' show kDevelopBuild;
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/swipe_actions.dart';
import '../../core/widgets/toast.dart';
import '../../domain/warp.dart' show warpServer;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/server_risk.dart' show serverRisksProvider;
import '../../state/services.dart' show syncProvider;
import 'server_editor.dart';
import 'share_dialog.dart';
import 'unsafe_server.dart';

/// One server in a group: its state, latency and actions.
class ServerRow extends ConsumerWidget {
  const ServerRow({super.key, required this.server});
  final Server server;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    // Only this row's own part of the state: a test updates every row's ping, and each row rebuilds only when its own changes.
    final pooled = ref.watch(
      syncProvider.select(
        (s) => s.status?.hasAuto() == true && s.status!.auto.pooled,
      ),
    );
    final (
      selected,
      hasPing,
      ms,
      pingError,
      inAuto,
      testingThis,
      anyTesting,
    ) = ref.watch(
      serversProvider.select(
        (s) => (
          s.selectedId == server.id && s.autoGroup.isEmpty,
          s.pings.containsKey(server.id),
          s.pings[server.id],
          s.pingErrors[server.id],
          s.autoGroup.isNotEmpty && s.autoActive.contains(server.id)
              ? (s.selectedId == server.id ? 2 : 1)
              : 0,
          s.testing.contains(server.id),
          s.testing.isNotEmpty,
        ),
      ),
    );
    // In use: carrying connections now. A pooled set shares them all; otherwise only the route's current server does.
    final inUse = inAuto == 2 || (inAuto == 1 && pooled);
    final risks = ref.watch(serverRisksProvider.select((r) => r[server.id]));
    final n = ref.read(serversProvider.notifier);
    void test() => n.test(serverId: server.id);
    final share = shareMenuOf(l, server.kind);
    void shareIt() => showShareServer(context, ref, server);
    void edit() => showEditServer(context, server);
    Future<void> delete() async {
      final ok = await showConfirm(
        context,
        title: l.deleteServerTitle,
        message: l.removeServerMsg,
        confirmLabel: l.delete,
        destructive: true,
      );
      if (!ok.ok || !context.mounted) return;
      final why = await n.remove(server.id);
      if (why != null && context.mounted) showToast(context, why);
    }

    final entries = [
      if (!anyTesting)
        SprMenuOption<void>(
          null,
          l.testThisServer,
          icon: LucideIcons.gauge,
          onTap: test,
        ),
      // Its account is this device's own.
      if (server.kind != warpServer) SprMenuOption<void>(
        null,
        share.label,
        icon: share.icon,
        onTap: shareIt,
      ),
      SprMenuOption<void>(
        null,
        l.editServer,
        icon: LucideIcons.pencil,
        onTap: edit,
      ),
      const SprMenuDivider<void>(),
      SprMenuOption<void>(
        null,
        l.delete,
        icon: LucideIcons.trash2,
        tone: c.danger,
        tintLabel: true,
        onTap: delete,
      ),
    ];
    // The "more" menu, also on a right click (a long press on a phone); a phone's swipe shows the same actions.
    return SprContextMenu<void>(
      entries: entries,
      title: server.name,
      child: SprSwipeActions(
      actions: [
        if (!anyTesting)
          SprSwipeAction(LucideIcons.gauge, l.testShort, c.accent, test),
        if (server.kind != warpServer) SprSwipeAction(share.icon, share.short, c.violet, shareIt),
        SprSwipeAction(LucideIcons.pencil, l.edit, c.inkSecondary, edit),
        SprSwipeAction(LucideIcons.trash2, l.delete, c.danger, delete),
      ],
      child: SprPressable(
        onTap: () => ref
            .read(serversProvider.notifier)
            .select(server.id), // a sign-in is asked for when it connects
        semanticLabel: server.name,
        builder: (context, hover, pressed, focused) => AnimatedContainer(
          duration: Motion.fast,
          // The selected row: a clear tint (a bar would mix with Auto's gold one), a little more under the pointer.
          color: selected
              ? c.accent.withValues(alpha: hover ? 0.16 : 0.12)
              : (hover ? c.hover : Colors.transparent),
          // A server in Auto's active set has a gold rounded bar on its leading edge; it is drawn over the row,
          // so nothing moves.
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                children: [
                  _ActiveMark(
                    active: selected,
                    label: l.activeServer,
                    onTap: () =>
                        ref.read(serversProvider.notifier).select(server.id),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 27,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SprFlagIcon(
                        server.flag,
                        size: 22,
                        cdn: server.cdn,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          server.name,
                          style: AppText.bodyStrong.copyWith(color: c.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text.rich(
                          TextSpan(
                            children: [
                              if (inUse)
                                TextSpan(
                                  text: '${l.serverInUse} · ',
                                  style: TextStyle(
                                    color: c.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              TextSpan(text: server.protocol),
                            ],
                          ),
                          style: AppText.secondary.copyWith(
                            color: c.inkSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (risks != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: RiskBadge(onTap: () => showServerRisks(context, server.name, risks)),
                    ),
                  if (hasPing)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 8,
                        end: 6,
                      ),
                      // A failed test says so in a word; the reason, which can be a long line, is in a dialog behind the badge.
                      child: ms == null && pingError != null && kDevelopBuild
                          ? MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () => showAppDialog<void>(
                                  context,
                                  (_) => _FailureDialog(
                                    name: server.name,
                                    reason: pingError,
                                  ),
                                ),
                                child: SprChip(l.testFailed, tone: c.danger),
                              ),
                            )
                          : PingChip(ms, failed: pingError != null),
                    ),
                  // The menu is a right click (a long press or swipe on a phone): the row shows only its test running.
                  // Centered where a result's badge sits ("192 ms" is about 54 wide), so it lines up with the rows around it.
                  if (testingThis)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 8,
                        end: 6,
                      ),
                      child: SizedBox(
                        width: 54,
                        child: Center(
                          child: SizedBox.square(
                            dimension: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.8,
                              color: c.accent,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (inAuto > 0)
                Positioned.directional(
                  textDirection: Directionality.of(context),
                  start: -12,
                  top: 0,
                  bottom: 0,
                  width: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _autoGold,
                      borderRadius: const BorderRadiusDirectional.horizontal(
                        end: Radius.circular(2),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

/// The dot at the left of a server row: a ring for the others, a filled blue dot inside it for the active server; pressing it makes
/// the server active.
class _ActiveMark extends StatelessWidget {
  const _ActiveMark({
    required this.active,
    required this.label,
    required this.onTap,
  });
  final bool active;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprPressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (_, hover, _, _) => AnimatedContainer(
        duration: Motion.fast,
        width: 16,
        height: 16,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: active
                ? c.accent
                : (hover
                      ? c.accent.withValues(alpha: 0.7)
                      : c.inkSecondary.withValues(alpha: 0.45)),
            width: 1.4,
          ),
        ),
        child: AnimatedContainer(
          duration: Motion.fast,
          width: active ? 10 : 0,
          height: active ? 10 : 0,
          decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// Why a server's test failed: the service's own words, selectable and copyable.
class _FailureDialog extends StatelessWidget {
  const _FailureDialog({required this.name, required this.reason});
  final String name;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    return SprDialog(
      title: l.testFailed,
      subtitle: name,
      width: 480,
      actions: [
        SprButton(
          l.copy,
          onPressed: () => Clipboard.setData(ClipboardData(text: reason)),
        ),
        SprButton(
          l.close,
          kind: SprButtonKind.solid,
          onPressed: () => Navigator.pop(context),
        ),
      ],
      child: SelectableText(
        reason,
        style: AppText.mono(12, 500).copyWith(color: c.ink),
      ),
    );
  }
}

/// The bar of a server inside Auto's set.
const _autoGold = Color(0xFFE0A526);

/// A server's last test: its time, or how it failed ([ms] is null).
class PingChip extends StatelessWidget {
  const PingChip(this.ms, {super.key, required this.failed});
  final int? ms;

  /// Whether the failure had a reason; without one it is a timeout.
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    return switch (ms) {
      null => SprChip(failed ? l.testFailed : l.timeout, tone: c.danger),
      final ms => SprChip('$ms ms', tone: ms < 300 ? c.success : (ms <= 1000 ? c.warning : c.danger)),
    };
  }
}
