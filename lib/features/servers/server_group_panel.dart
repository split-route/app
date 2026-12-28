import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/server_risk.dart' show plainSubscriptionsProvider;
import '../../state/services.dart' show serverRowsProvider;
import 'auto_select.dart';
import 'server_dialogs.dart' show showSubscriptionDialog;
import 'server_row.dart';
import 'share_dialog.dart' show showShareSubscription;
import 'unsafe_server.dart' show RiskBadge, showPlainSubscription;

/// One group of the servers page: a subscription with its header, usage and servers, or (null [sub]) the person's own servers.
class ServerGroupPanel extends ConsumerWidget {
  const ServerGroupPanel({super.key, required this.sub, required this.servers, required this.searching});

  /// The subscription; null for the servers that belong to none.
  final Subscription? sub;
  final List<Server> servers;
  final bool searching;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final st = ref.watch(serversProvider);
    final gid = sub?.id ?? '';
    final collapsed = ref.watch(collapsedProvider).contains(gid) && !searching;
    final title = sub?.name ?? l.addedServers;
    // This group's test, or every server's: a single server's test shows on its own row only.
    final testing = st.testing.contains(gid) || st.testing.contains('*');
    final updating = sub != null && st.updating.contains(sub!.id);
    void test() {
      // One test at a time: another group's (or every server's) is already running.
      if (st.testing.isNotEmpty && !testing) return;
      unawaited(ref.read(serversProvider.notifier).test(groupId: sub?.id));
    }

    final phone = context.isCompact;
    final menu = <SprMenuEntry<String>>[
      if (servers.isNotEmpty && phone) SprMenuOption<String>(null, l.testGroup, icon: LucideIcons.gauge, onTap: test),
      if (sub == null && servers.isNotEmpty)
        SprMenuOption<String>(
          null,
          l.deleteAll,
          icon: LucideIcons.trash2,
          tone: c.danger,
          tintLabel: true,
          onTap: () async {
            final ok = await showConfirm(
              context,
              title: l.deleteAllTitle,
              message: l.deleteAllMsg,
              confirmLabel: l.deleteAll,
              destructive: true,
            );
            if (!ok.ok) return;
            final why = await ref
                .read(serversProvider.notifier)
                .removeAll([
                  for (final x
                      in ref.read(serversProvider).servers)
                    if (x.groupId == null) x.id,
                ]);
            if (why != null && context.mounted) {
              await showConfirm(
                context,
                title: l.deleteAll,
                message: why,
                confirmLabel: l.close,
                hideCancel: true,
              );
            }
          },
        ),
      if (sub != null) ...[
        // Right after the latency test, before the rest (as in a server's menu).
        SprMenuOption<String>(
          null,
          l.share,
          icon: LucideIcons.share2,
          onTap: () => showShareSubscription(context, ref, sub!),
        ),
        if (sub!.webPageUrl.isNotEmpty)
          SprMenuOption<String>(
            null,
            l.webPage,
            icon: LucideIcons.globe,
            onTap: () => launchUrl(
              Uri.parse(sub!.webPageUrl),
              mode: LaunchMode.externalApplication,
            ),
          ),
        if (sub!.supportUrl.isNotEmpty && context.isCompact)
          SprMenuOption<String>(
            null,
            l.supportLink,
            icon: LucideIcons.headphones,
            onTap: () => launchUrl(
              Uri.parse(sub!.supportUrl),
              mode: LaunchMode.externalApplication,
            ),
          ),
        SprMenuOption<String>(
          null,
          l.editSubscription,
          icon: LucideIcons.pencil,
          onTap: () => showSubscriptionDialog(context, sub!),
        ),
        SprMenuOption<String>(
          null,
          l.deleteSubscription,
          icon: LucideIcons.trash2,
          tone: c.danger,
          tintLabel: true,
          onTap: () async {
            final ok = await showConfirm(
              context,
              title: l.deleteSubscriptionTitle,
              message: l.deleteSubscriptionMsg,
              confirmLabel: l.delete,
              destructive: true,
            );
            if (!ok.ok) return;
            final why = await ref
                .read(serversProvider.notifier)
                .removeSubscription(sub!.id);
            if (why != null && context.mounted) {
              await showConfirm(
                context,
                title: l.deleteSubscription,
                message: why,
                confirmLabel: l.close,
                hideCancel: true,
              );
            }
          },
        ),
      ],
    ];
    return SprPanel(
      child: Column(
        children: [
          // The "more" menu, also on a right click on the header (a long press on a phone).
          SprContextMenu<String>(
            entries: menu,
            title: title,
            child: Container(
              color: c.header,
              // The rows' column: the chevron centered over their selection marks (16 wide, 12 in), both centered 20 from the edge.
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: SprPressable(
                      onTap: () =>
                          ref.read(collapsedProvider.notifier).toggle(gid),
                      semanticLabel: title,
                      ring: Radii.row, builder: (_, _, _, _) => Row(
                        children: [
                          AnimatedRotation(
                            turns: collapsed ? 0 : 0.25,
                            duration: Motion.fast,
                            child: Icon(
                              Directionality.of(context) == TextDirection.rtl
                                  ? LucideIcons.chevronLeft
                                  : LucideIcons.chevronRight,
                              size: 14,
                              color: c.inkSecondary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: context.t.heading.copyWith(color: c.ink),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                // A subscription's data, time and server count, open or closed; elsewhere (or without data) the count.
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: (sub == null ? null : _usageLine(context, sub!, servers.length)) ??
                                      Text(l.serverCount(servers.length), style: context.t.label.copyWith(color: c.inkSecondary)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    // A finger's buttons have their room around them already.
                    spacing: context.isTouch ? 0 : Space.xs,
                    children: [
                      if (sub != null && ref.watch(plainSubscriptionsProvider).contains(sub!.id)) ...[
                        RiskBadge(onTap: () => showPlainSubscription(context, sub!.name)),
                      ],
                      // Update is a button on every layout; support and test are too, except on compact (they are in the menu there).
                      if (sub != null) ...[
                        _UpdateButton(key: ValueKey(sub!.id), id: sub!.id, busy: updating),
                      ],
                      if (sub != null && sub!.supportUrl.isNotEmpty && !context.isCompact) ...[
                        SprRoundButton(
                          icon: LucideIcons.headphones,
                          size: SprSize.small,
                          tooltip: l.supportLink,
                          onPressed: () => launchUrl(
                            Uri.parse(sub!.supportUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                      ],
                      if (!phone && servers.isNotEmpty) ...[
                        SprRoundButton(icon: LucideIcons.gauge, size: SprSize.small, busy: testing, tooltip: l.testGroup, onPressed: test),
                      ],
                      // Unlike the rows, a group keeps its "more" button too; on a phone it shows the group's test running.
                      SprMenuButton<String>(
                        title: title,
                        entries: menu,
                        onSelected: (_) {},
                        builder: (context, open, hover) => IgnorePointer(
                          child: SprRoundButton(
                            icon: LucideIcons.ellipsis,
                            size: SprSize.small,
                            busy: phone && testing,
                            active: open || hover,
                            tooltip: l.more,
                            onPressed: () {},
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: Motion.medium,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: collapsed
                ? const SizedBox(width: double.infinity)
                : Column(
                    children: [
                      if (servers.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              l.groupEmpty,
                              style: context.t.body.copyWith(
                                color: c.inkSecondary,
                              ),
                            ),
                          ),
                        ),
                      // The Auto row sits above the servers, apart from the search, the filter and the sort.
                      if (!searching &&
                          autoEligible(
                            ref.watch(serverRowsProvider).value ?? const [],
                            sub?.id,
                          )) ...[
                        const SprHairline(),
                        AutoRow(groupId: sub?.id),
                      ],
                      for (final s in servers) ...[
                        const SprHairline(),
                        ServerRow(server: s),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// A subscription's data and time, for its header's second line: a small ring with what is left, "used / total" and the days left (no
/// limit: "∞" and what was used), then the [count] of servers, each after its icon; one line, cut with "…". An expiry more than a year away says nothing a
/// person needs, so it is left out; with neither, null (the count shows alone).
Widget? _usageLine(BuildContext context, Subscription sub, int count) {
  final c = context.c;
  final l = AppL10n.of(context);
  final share = sub.leftShare;
  // The last day is counted in hours and the last hour in minutes (a day count would say "0 days" for it, and for what ended hours ago).
  // Under a week is amber; under a day, or ended, is red.
  final left = sub.expiresAt?.difference(DateTime.now());
  final expiry = left == null
      ? null
      : left.isNegative
      ? (l.expiredLabel, c.danger)
      : left.inHours >= 24
      ? (left.inDays <= 365 ? (l.daysLeft(left.inDays), left.inDays < 7 ? c.warning : c.inkSecondary) : null)
      : (left.inHours >= 1 ? l.hoursLeft(left.inHours) : l.minutesLeft(left.inMinutes < 1 ? 1 : left.inMinutes), c.danger);
  final used = sub.usedGb;
  if (used == null && expiry == null) return null;
  final dataTone = share == null ? c.inkSecondary : (share < 0.05 ? c.danger : (share < 0.15 ? c.warning : c.inkSecondary));
  final style = context.t.label;
  // One part: its icon and its text, centered on each other. Only the last gives way ("…") when the line is too short: shared out,
  // every part was cut.
  Widget part(Widget lead, String text, Color color, {bool last = false}) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        lead,
        const SizedBox(width: 4),
        Flexible(
          child: Text(text, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: style.copyWith(color: color)),
        ),
      ],
    );
    return last ? Flexible(child: row) : row;
  }
  const gap = 12.0;
  final data = used == null ? null : (share == null ? l.dataUsed(bytesText(used * 1e9)) : usageText(used * 1e9, sub.totalGb! * 1e9));
  final countText = l.serverCount(count);
  // A part's width: its 13 icon (the ring) or 12 icon, 5 apart, and its text as it is drawn here.
  final scaler = MediaQuery.textScalerOf(context);
  double width(String text, double lead) {
    final p = TextPainter(text: TextSpan(text: text, style: style), textDirection: Directionality.of(context), textScaler: scaler, maxLines: 1)
      ..layout();
    final w = p.width;
    p.dispose();
    return lead + 5 + w;
  }
  return LayoutBuilder(
    builder: (context, box) {
      final before = (data == null ? 0 : width(data, 13) + gap) + (expiry == null ? 0 : width(expiry.$1, 12) + gap);
      // The count shows whole or not at all: cut, it was an icon with nothing after it.
      final showCount = before + width(countText, 12) <= box.maxWidth;
      // Even the data alone may be too long, in large text.
      final tight = data != null && width(data, 13) + (expiry == null ? 0 : gap + IconSize.l) > box.maxWidth;
      return Row(
        children: [
          if (data != null) ...[
            part(_UsageRing(used: share == null ? 1 : 1 - share, color: dataTone, unlimited: share == null), data, dataTone, last: tight),
            const SizedBox(width: gap),
          ],
          if (expiry != null) ...[
            part(Icon(LucideIcons.hourglass, size: 12, color: expiry.$2), expiry.$1, expiry.$2, last: !showCount),
            if (showCount) const SizedBox(width: gap),
          ],
          if (showCount) part(Icon(LucideIcons.server, size: 12, color: c.inkSecondary), countText, c.inkSecondary, last: true),
        ],
      );
    },
  );
}

/// A small ring filled to what is [used] (0..1); full and faint with no limit. The text beside it gives the numbers.
class _UsageRing extends StatelessWidget {
  const _UsageRing({required this.used, required this.color, this.unlimited = false});
  final double used;
  final Color color;

  /// No limit: the ring is full.
  final bool unlimited;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 13,
    height: 13,
    child: CustomPaint(painter: _RingPainter(unlimited ? 1 : used, unlimited ? color.outlineTone : color, color.tintStrong)),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track);
  final double value;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 6.2832, false, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -1.5708,
        6.2832 * value,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.value != value || o.color != color;
}

/// Updates a subscription; a check stands in its icon's place for a moment when that went through.
class _UpdateButton extends ConsumerStatefulWidget {
  const _UpdateButton({super.key, required this.id, required this.busy});
  final String id;
  final bool busy;

  @override
  ConsumerState<_UpdateButton> createState() => _UpdateButtonState();
}

class _UpdateButtonState extends ConsumerState<_UpdateButton> {
  /// How long the check stands there.
  static const _doneFor = Duration(milliseconds: 1500);
  Timer? _done;

  @override
  void dispose() {
    _done?.cancel();
    super.dispose();
  }

  Future<void> _update() async {
    final l = AppL10n.of(context);
    _done?.cancel();
    _done = null;
    final why = await ref.read(serversProvider.notifier).updateSubscription(widget.id);
    if (!mounted) return;
    if (why != null) return showErrorToast(context, l.subscriptionUpdateFailed, why);
    setState(() => _done = Timer(_doneFor, () => setState(() => _done = null)));
  }

  @override
  Widget build(BuildContext context) => SprRoundButton(
    icon: _done == null ? LucideIcons.refreshCw : LucideIcons.check,
    color: _done == null ? null : context.c.success,
    size: SprSize.small,
    busy: widget.busy,
    tooltip: AppL10n.of(context).updateSubscription,
    onPressed: _update,
  );
}
