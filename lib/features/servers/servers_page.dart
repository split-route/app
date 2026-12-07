import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/services.dart' show serverRowsProvider, syncProvider;
import '../shared/actions.dart';
import 'add_flow.dart' show canScanQr, scanQrAndImport, showAddServers;
import 'server_dialogs.dart' show showSubscriptionDialog;
import 'server_editor.dart';
import 'auto_select.dart';
import 'sign_in.dart';

class ServersPage extends ConsumerWidget {
  const ServersPage({super.key});

  /// Servers of one group, filtered and, after a test, sorted by ping (failures last, untested after).
  List<Server> _visible(List<Server> all, ServersState st) {
    final q = st.query.trim().toLowerCase();
    var out = all
        .where(
          (s) =>
              q.isEmpty ||
              s.name.toLowerCase().contains(q) ||
              s.protocol.toLowerCase().contains(q),
        )
        .toList();
    final f = st.pingFilter;
    if (f != null) {
      out = out.where((s) {
        if (!st.pings.containsKey(s.id)) return false;
        final ms = st.pings[s.id];
        return ms != null && (f == 0 || ms < f);
      }).toList();
    }
    if (out.any((s) => st.pings.containsKey(s.id))) {
      int rank(Server s) =>
          !st.pings.containsKey(s.id) ? 2000000 : (st.pings[s.id] ?? 1000000);
      final idx = {for (var i = 0; i < out.length; i++) out[i].id: i};
      out.sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : idx[a.id]!.compareTo(idx[b.id]!);
      });
    }
    return out;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final st = ref.watch(serversProvider);
    final searching = st.query.trim().isNotEmpty || st.pingFilter != null;
    // The servers added by hand always come first, then each subscription.
    final groups =
        <({Subscription? sub, List<Server> servers})>[
              (
                sub: null,
                servers: _visible(
                  st.servers.where((s) => s.groupId == null).toList(),
                  st,
                ),
              ),
              for (final sub in st.subscriptions)
                (
                  sub: sub,
                  servers: _visible(
                    st.servers.where((s) => s.groupId == sub.id).toList(),
                    st,
                  ),
                ),
            ]
            .where(
              (g) =>
                  g.servers.isNotEmpty ||
                  (!searching &&
                      (g.sub != null ||
                          st.servers.any((s) => s.groupId == null))),
            )
            .toList();
    final empty = st.servers.isEmpty && st.subscriptions.isEmpty;
    final visibleCount = groups.fold<int>(0, (n, g) => n + g.servers.length);
    // A phone: the search is an input above the servers, with the filter beside it, not an icon in the top bar.
    final phone = context.isCompact;

    return PageScaffold(
      title: l.servers,
      // With nothing added the first-server card sits in the middle of the page.
      centerVertically: empty,
      // A phone's title is centered: Scan QR is on its left where the phone can scan (as on Home), Add on its right. Test is beside
      // the search.
      leading: phone && !empty && canScanQr
          ? RoundButton(
              icon: LucideIcons.scanLine,
              tooltip: l.addScanQr,
              onPressed: () => scanQrAndImport(context, ref),
            )
          : null,
      actions: empty
          ? null
          : ToolbarGroup(
              children: [
                if (!phone)
                  SearchToolbar(
                    value: st.query,
                    onChanged: ref.read(serversProvider.notifier).setQuery,
                    hint: l.searchServers,
                  ),
                if (!phone)
                  RoundButton(
                    icon: LucideIcons.gauge,
                    tooltip: l.testServers,
                    busy: st.testing.contains('*'),
                    onPressed: () =>
                        ref.read(serversProvider.notifier).test(all: true),
                  ),
                if (!phone) _LatencyFilter(value: st.pingFilter),
                RoundButton(
                  icon: LucideIcons.plus,
                  tooltip: l.addServers,
                  solid: true,
                  onPressed: () => showAddServers(context, ref),
                ),
              ],
            ),
      children: [
        if (empty)
          Panel(
            child: EmptyState(
              icon: LucideIcons.shield,
              title: l.addFirstServer,
              message: l.addFirstServerMsg,
              action: l.addServers,
              onAction: () => showAddServers(context, ref),
            ),
          )
        else ...[
          const _ConnectionCard(),
          const SizedBox(height: 16),
          if (phone) ...[
            Row(
              children: [
                Expanded(
                  child: SearchField(
                    value: st.query,
                    onChanged: ref.read(serversProvider.notifier).setQuery,
                    hint: l.searchServers,
                  ),
                ),
                const SizedBox(width: 8),
                _LatencyFilter(value: st.pingFilter),
                const SizedBox(width: 8),
                RoundButton(
                  icon: LucideIcons.gauge,
                  tooltip: l.testServers,
                  busy: st.testing.contains('*'),
                  onPressed: () =>
                      ref.read(serversProvider.notifier).test(all: true),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (searching && visibleCount == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  l.noServersMatch,
                  style: AppText.body.copyWith(color: c.inkSecondary),
                ),
              ),
            ),
          for (final g in groups) ...[
            _GroupPanel(sub: g.sub, servers: g.servers, searching: searching),
            const SizedBox(height: 16),
          ],
        ],
      ],
    );
  }
}

class _LatencyFilter extends StatelessWidget {
  const _LatencyFilter({required this.value});
  final int? value;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return Consumer(
      builder: (context, ref, _) => AppMenuButton<int>(
        minWidth: 190,
        title: l.filterAnswered,
        onSelected: (v) =>
            ref.read(serversProvider.notifier).setPingFilter(v < 0 ? null : v),
        entries: [
          for (final o in const [-1, 0, 100, 300, 500])
            MenuOption<int>(
              o,
              o < 0
                  ? l.filterAll
                  : (o == 0 ? l.filterAnswered : l.filterUnder(o)),
              selected: o < 0 ? value == null : value == o,
            ),
        ],
        builder: (context, open, hover) => IgnorePointer(
          child: RoundButton(
            icon: LucideIcons.listFilter,
            tooltip: l.filterAnswered,
            active: value != null || open || hover,
            onPressed: () {},
          ),
        ),
      ),
    );
  }
}

/// The connection, one card.
class _ConnectionCard extends ConsumerWidget {
  const _ConnectionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final conn = ref.watch(connectionProvider);
    final st = ref.watch(serversProvider);
    final on = conn.phase == Phase.on;
    final wantsOn = conn.phase == Phase.on || conn.phase == Phase.connecting;
    final title = switch (conn.phase) {
      Phase.on => l.homeConnected,
      Phase.connecting => l.homeConnecting,
      Phase.failed => l.homeNotConnected,
      Phase.off => l.disconnected,
    };
    final name = st.selected?.name;
    return Panel(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _SwitchIcon(
                  on: wantsOn,
                  on_: LucideIcons.shieldCheck,
                  off: LucideIcons.shieldOff,
                  size: 44,
                  tone: c.accent,
                ),
                const SizedBox(width: 14),
                Expanded(
                  // The timer line comes and goes with the connection: the card grows and shrinks with it instead of jumping.
                  child: AnimatedSize(
                    duration: kMed,
                    curve: Curves.easeOutCubic,
                    alignment: AlignmentDirectional.topStart,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (on) ...[
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: c.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                            ],
                            Flexible(
                              // The same rolling letters as Home's status.
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: TextRoller(
                                  title,
                                  style: AppText.heading.copyWith(color: c.ink),
                                  options: TextRollerOptions(
                                    motion: CurveMotion(
                                      time: const Duration(milliseconds: 300),
                                    ),
                                    stagger: const Duration(milliseconds: 40),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        if (conn.phase != Phase.connecting)
                          // Another server fades in over the old name instead of replacing it at once.
                          AnimatedSwitcher(
                            duration: kMed,
                            layoutBuilder: (current, previous) => Stack(
                              alignment: AlignmentDirectional.centerStart,
                              children: [...previous, ?current],
                            ),
                            child: Text(
                              name ?? l.selectServerThenConnect,
                              key: ValueKey(name),
                              style: AppText.secondary.copyWith(
                                color: c.inkSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        if (on) ...[
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.clock,
                                size: 13,
                                color: c.inkSecondary,
                              ),
                              const SizedBox(width: 6),
                              DefaultTextStyle.merge(
                                style: AppText.secondary.copyWith(
                                  color: c.inkSecondary,
                                ),
                                child: SessionClockPlain(since: conn.since),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _ConnectPill(
                  on: wantsOn,
                  onTap: () => toggleConnection(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The HH:MM:SS of the clock, in the surrounding text style.
class SessionClockPlain extends StatefulWidget {
  const SessionClockPlain({super.key, required this.since});
  final DateTime? since;
  @override
  State<SessionClockPlain> createState() => _SessionClockPlainState();
}

class _SessionClockPlainState extends State<SessionClockPlain> {
  late final Stream<int> _ticks = Stream.periodic(
    const Duration(seconds: 1),
    (i) => i,
  );

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
    stream: _ticks,
    builder: (_, _) => Text(
      uptime(
        widget.since == null
            ? Duration.zero
            : DateTime.now().difference(widget.since!),
      ),
      style: DefaultTextStyle.of(context).style
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    ),
  );
}

/// Connect or Disconnect, a pill: red with a stop square while the VPN is on or coming up, the accent with a power icon otherwise.
class _ConnectPill extends StatelessWidget {
  const _ConnectPill({required this.on, required this.onTap});
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final tone = on ? c.danger : c.accent;
    final label = on ? l.disconnect : l.connect;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (_, hover, _, _) => AnimatedContainer(
        duration: kFast,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: hover ? 0.2 : 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            on
                ? Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: tone,
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  )
                : Icon(LucideIcons.power, size: 13, color: tone),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppText.secondary.copyWith(
                color: tone,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card's icon: lit with the accent while on, grey while off, the symbol turning into the other when the switch moves.
class _SwitchIcon extends StatelessWidget {
  const _SwitchIcon({
    required this.on,
    required this.on_,
    required this.off,
    required this.size,
    required this.tone,
  });
  final bool on;
  final IconData on_, off;
  final double size;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: kMed,
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: on
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color.lerp(tone, Colors.white, 0.18)!, tone],
              )
            : null,
        color: on ? null : c.control,
        boxShadow: on
            ? [
                BoxShadow(
                  color: tone.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: AnimatedSwitcher(
        duration: kMed,
        transitionBuilder: (child, a) => ScaleTransition(
          scale: a,
          child: FadeTransition(opacity: a, child: child),
        ),
        child: Icon(
          on ? on_ : off,
          key: ValueKey(on),
          size: size * 0.5,
          color: on ? Colors.white : c.inkSecondary,
        ),
      ),
    );
  }
}

class _GroupPanel extends ConsumerWidget {
  const _GroupPanel({
    required this.sub,
    required this.servers,
    required this.searching,
  });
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
    final testing = st.testing.contains(gid) || st.testing.contains('*');
    final updating = sub != null && st.updating.contains(sub!.id);
    final phone = context.isCompact;
    return Panel(
      child: Column(
        children: [
          Container(
            color: c.header,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Pressable(
                    onTap: () =>
                        ref.read(collapsedProvider.notifier).toggle(gid),
                    semanticLabel: title,
                    builder: (_, _, _, _) => Row(
                      children: [
                        AnimatedRotation(
                          turns: collapsed ? 0 : 0.25,
                          duration: kFast,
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
                                style: AppText.heading.copyWith(color: c.ink),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              // Collapsed, a subscription shows only its server count, like a group without one.
                              AnimatedSize(
                                duration: kFast,
                                alignment: Alignment.topLeft,
                                child: AnimatedSwitcher(
                                  duration: kFast,
                                  layoutBuilder: (current, previous) => Stack(
                                    alignment: Alignment.topLeft,
                                    children: [...previous, ?current],
                                  ),
                                  child: sub != null && !collapsed
                                      ? _Usage(
                                          key: const ValueKey('usage'),
                                          sub: sub!,
                                          count: servers.length,
                                        )
                                      : Padding(
                                          key: const ValueKey('count'),
                                          padding: const EdgeInsets.only(
                                            top: 3,
                                          ),
                                          child: Text(
                                            l.serverCount(servers.length),
                                            style: AppText.secondary.copyWith(
                                              color: c.inkSecondary,
                                            ),
                                          ),
                                        ),
                                ),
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
                  children: [
                    // Desktop has room: test, update and support are buttons. A phone keeps test and support in the menu (update stays a button).
                    if (!phone && servers.isNotEmpty) ...[
                      RoundButton(
                        icon: LucideIcons.gauge,
                        size: 30,
                        busy: testing,
                        tooltip: l.testGroup,
                        onPressed: () => ref
                            .read(serversProvider.notifier)
                            .test(groupId: sub?.id),
                      ),
                      const SizedBox(width: 4),
                    ],
                    if (sub != null) ...[
                      RoundButton(
                        icon: LucideIcons.refreshCw,
                        size: 30,
                        busy: updating,
                        tooltip: l.updateSubscription,
                        onPressed: () => ref
                            .read(serversProvider.notifier)
                            .updateSubscription(sub!.id),
                      ),
                      SizedBox(width: phone ? 8 : 4),
                    ],
                    if (sub != null && !phone && sub!.supportUrl.isNotEmpty) ...[
                      RoundButton(
                        icon: LucideIcons.headphones,
                        size: 30,
                        tooltip: l.supportLink,
                        onPressed: () => launchUrl(
                          Uri.parse(sub!.supportUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    AppMenuButton<String>(
                      title: title,
                      entries: [
                        if (phone && servers.isNotEmpty)
                          MenuOption<String>(
                            null,
                            l.testGroup,
                            icon: LucideIcons.gauge,
                            onTap: () => ref
                                .read(serversProvider.notifier)
                                .test(groupId: sub?.id),
                          ),
                        if (sub == null && servers.isNotEmpty)
                          MenuOption<String>(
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
                              if (why != null && context.mounted)
                                await showConfirm(
                                  context,
                                  title: l.deleteAll,
                                  message: why,
                                  confirmLabel: l.close,
                                  hideCancel: true,
                                );
                            },
                          ),
                        if (sub != null) ...[
                          if (sub!.webPageUrl.isNotEmpty)
                            MenuOption<String>(
                              null,
                              l.webPage,
                              icon: LucideIcons.globe,
                              onTap: () => launchUrl(
                                Uri.parse(sub!.webPageUrl),
                                mode: LaunchMode.externalApplication,
                              ),
                            ),
                          if (phone && sub!.supportUrl.isNotEmpty)
                            MenuOption<String>(
                              null,
                              l.supportLink,
                              icon: LucideIcons.headphones,
                              onTap: () => launchUrl(
                                Uri.parse(sub!.supportUrl),
                                mode: LaunchMode.externalApplication,
                              ),
                            ),
                          MenuOption<String>(
                            null,
                            l.editSubscription,
                            icon: LucideIcons.pencil,
                            onTap: () => showSubscriptionDialog(context, sub!),
                          ),
                          MenuOption<String>(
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
                              if (why != null && context.mounted)
                                await showConfirm(
                                  context,
                                  title: l.deleteSubscription,
                                  message: why,
                                  confirmLabel: l.close,
                                  hideCancel: true,
                                );
                            },
                          ),
                        ],
                      ],
                      onSelected: (_) {},
                      builder: (context, open, hover) => IgnorePointer(
                        child: RoundButton(
                          icon: LucideIcons.ellipsis,
                          size: 30,
                          busy: phone && (testing || updating),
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
          AnimatedSize(
            duration: kMed,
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
                              style: AppText.body.copyWith(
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
                        const Hairline(),
                        AutoRow(groupId: sub?.id),
                      ],
                      for (final s in servers) ...[
                        const Hairline(),
                        _ServerRow(server: s),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// A subscription in two lines: data used of the total with what is left under it (a ring with the percent used when there is a limit,
/// the drive icon and "∞" when there is none), and beside it the days left with the server count under. An expiry more than a year
/// away says nothing a person needs, so it is left out.
class _Usage extends StatelessWidget {
  const _Usage({super.key, required this.sub, required this.count});
  final Subscription sub;
  final int count;

  @override
  Widget build(BuildContext context) {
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
        ? (left.inDays <= 365
              ? (
                  l.daysLeft(left.inDays),
                  left.inDays < 7 ? c.warning : c.inkSecondary,
                )
              : null)
        : (
            left.inHours >= 1
                ? l.hoursLeft(left.inHours)
                : l.minutesLeft(left.inMinutes < 1 ? 1 : left.inMinutes),
            c.danger,
          );
    final used = sub.usedGb;
    final dataTone = share == null
        ? c.inkSecondary
        : (share < 0.05
              ? c.danger
              : (share < 0.15 ? c.warning : c.inkSecondary));
    final small = AppText.secondary.copyWith(color: c.inkSecondary);

    Widget line(IconData icon, String text, Color tone) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: tone),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.secondary.copyWith(color: tone),
          ),
        ),
      ],
    );

    // Nothing is claimed that was not read: no usage figure, no data block. A limit shows the ring (percent used inside) with what is
    // left on top and the used of the total under it; no limit shows a full ring with "∞", "Unlimited" and what was used.
    final Widget? data = used == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _UsageRing(
                left: share ?? 1,
                color: dataTone,
                unlimited: share == null,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      share == null
                          ? l.unlimited
                          : (share <= 0
                                ? l.usedUp
                                : l.dataLeft(
                                    bytesText((sub.totalGb! - used) * 1e9),
                                  )),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.secondary.copyWith(color: dataTone),
                    ),
                    Text(
                      share == null
                          ? l.dataUsed(bytesText(used * 1e9))
                          : usageText(used * 1e9, sub.totalGb! * 1e9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.secondary.copyWith(
                        color: c.inkSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
    // Only the server count: the same plain line a collapsed header has, with no icon.
    if (data == null && expiry == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Text(l.serverCount(count), style: small),
      );
    }
    final rest = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (expiry != null)
          line(LucideIcons.calendarClock, expiry.$1, expiry.$2),
        line(LucideIcons.server, l.serverCount(count), c.inkSecondary),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          if (data != null) ...[
            Flexible(child: data),
            const SizedBox(width: 28),
          ],
          Flexible(child: rest),
        ],
      ),
    );
  }
}

/// A small ring filled to what is [left] (0..1) with that percent inside.
class _UsageRing extends StatelessWidget {
  const _UsageRing({
    required this.left,
    required this.color,
    this.unlimited = false,
  });
  final double left;
  final Color color;

  /// No limit: the ring is full and holds the infinity sign, not a percent.
  final bool unlimited;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: CustomPaint(
        painter: _RingPainter(left, color, color.withValues(alpha: 0.2)),
        child: Center(
          child: unlimited
              ? Icon(LucideIcons.infinity, size: 14, color: color)
              : Text(
                  '${(left * 100).round()}',
                  style: TextStyle(
                    fontSize: 9,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
        ),
      ),
    );
  }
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
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 6.2832, false, paint..color = track);
    if (value > 0)
      canvas.drawArc(
        rect,
        -1.5708,
        6.2832 * value,
        false,
        paint..color = color,
      );
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.value != value || o.color != color;
}

class _ServerRow extends ConsumerWidget {
  const _ServerRow({required this.server});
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
    final (selected, hasPing, ms, pingError, inAuto) = ref.watch(
      serversProvider.select(
        (s) => (
          s.selectedId == server.id && s.autoGroup.isEmpty,
          s.pings.containsKey(server.id),
          s.pings[server.id],
          s.pingErrors[server.id],
          s.autoGroup.isNotEmpty && s.autoActive.contains(server.id)
              ? (s.selectedId == server.id ? 2 : 1)
              : 0,
        ),
      ),
    );
    // In use: carrying connections now. A pooled set shares them all; otherwise only the route's current server does.
    final inUse = inAuto == 2 || (inAuto == 1 && pooled);
    return Pressable(
      onTap: () {
        ref.read(serversProvider.notifier).select(server.id);
        if (server.needsAuth) showSignIn(context, server.id);
      },
      semanticLabel: server.name,
      builder: (context, hover, pressed, focused) => AnimatedContainer(
        duration: kFast,
        color: selected
            ? c.accent.withValues(alpha: 0.07)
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
                  onTap: () {
                    ref.read(serversProvider.notifier).select(server.id);
                    if (server.needsAuth) showSignIn(context, server.id);
                  },
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 27,
                  child: Text(
                    server.flag,
                    style: const TextStyle(fontSize: 19),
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
                            if (!server.needsAuth && inUse)
                              TextSpan(
                                text: '${l.serverInUse} · ',
                                style: TextStyle(
                                  color: c.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            TextSpan(
                              text: server.needsAuth
                                  ? l.needsSignInLabel
                                  : server.protocol,
                            ),
                          ],
                        ),
                        style: AppText.secondary.copyWith(
                          color: server.needsAuth ? c.warning : c.inkSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (hasPing)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8, end: 6),
                    // A failed test says so in a word; the reason, which can be a long line, is in a dialog behind the badge.
                    child: ms == null && pingError != null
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
                              child: Chip2(l.testFailed, tone: c.danger),
                            ),
                          )
                        : Chip2(
                            ms == null ? l.timeout : '$ms ms',
                            tone: ms == null
                                ? c.danger
                                : (ms < 300
                                      ? c.success
                                      : (ms <= 1000 ? c.warning : c.danger)),
                          ),
                  ),
                AnimatedOpacity(
                  duration: kFast,
                  opacity: hover || focused ? 1 : 0.55,
                  child: AppMenuButton<void>(
                    minWidth: 170,
                    title: server.name,
                    onSelected: (_) {},
                    entries: [
                      MenuOption<void>(
                        null,
                        l.testThisServer,
                        icon: LucideIcons.gauge,
                        onTap: () => ref
                            .read(serversProvider.notifier)
                            .test(serverId: server.id),
                      ),
                      MenuOption<void>(
                        null,
                        l.editServer,
                        icon: LucideIcons.pencil,
                        onTap: () => showEditServer(context, server),
                      ),
                      const MenuDivider<void>(),
                      MenuOption<void>(
                        null,
                        l.delete,
                        icon: LucideIcons.trash2,
                        tone: c.danger,
                        tintLabel: true,
                        onTap: () async {
                          final ok = await showConfirm(
                            context,
                            title: l.deleteServerTitle,
                            message: l.removeServerMsg,
                            confirmLabel: l.delete,
                            destructive: true,
                          );
                          if (!ok.ok || !context.mounted) return;
                          final why = await ref
                              .read(serversProvider.notifier)
                              .remove(server.id);
                          if (why != null && context.mounted)
                            showToast(context, why);
                        },
                      ),
                    ],
                    builder: (context, open, hover) => IgnorePointer(
                      child: RoundButton(
                        icon: LucideIcons.ellipsis,
                        size: 28,
                        tooltip: l.editServer,
                        active: open,
                        onPressed: () {},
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
                    borderRadius: const BorderRadiusDirectional.horizontal(end: Radius.circular(2)),
                  ),
                ),
              ),
          ],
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
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (_, hover, _, _) => AnimatedContainer(
        duration: kFast,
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
          duration: kFast,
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
    return AppDialog(
      title: l.testFailed,
      subtitle: name,
      width: 480,
      actions: [
        AppButton(
          l.copy,
          onPressed: () => Clipboard.setData(ClipboardData(text: reason)),
        ),
        AppButton(
          l.close,
          kind: ButtonKind.solid,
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
