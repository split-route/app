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
import '../../state/prefs.dart';
import '../shared/actions.dart';
import '../../domain/smart_lists.dart';
import 'add_flow.dart' show showAddServers;
import 'server_dialogs.dart' show showSubscriptionDialog;
import 'server_editor.dart';
import 'smart_list_dialog.dart';
import 'sign_in.dart';

class ServersPage extends ConsumerWidget {
  const ServersPage({super.key});

  /// Servers of one group, filtered and, after a test, sorted by ping (failures last, untested after).
  List<Server> _visible(List<Server> all, ServersState st, bool sortByPing) {
    final q = st.query.trim().toLowerCase();
    var out = all.where((s) => q.isEmpty || s.name.toLowerCase().contains(q) || s.protocol.toLowerCase().contains(q)).toList();
    final f = st.pingFilter;
    if (f != null) {
      out = out.where((s) {
        if (!st.pings.containsKey(s.id)) return false;
        final ms = st.pings[s.id];
        return ms != null && (f == 0 || ms < f);
      }).toList();
    }
    if (sortByPing && out.any((s) => st.pings.containsKey(s.id))) {
      int rank(Server s) => !st.pings.containsKey(s.id) ? 2000000 : (st.pings[s.id] ?? 1000000);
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
    final sortByPing = ref.pref(K.sortByPing);
    final searching = st.query.trim().isNotEmpty || st.pingFilter != null;
    // The servers added by hand always come first, then each subscription.
    final groups = <({Subscription? sub, List<Server> servers})>[
      (sub: null, servers: _visible(st.servers.where((s) => s.groupId == null).toList(), st, sortByPing)),
      for (final sub in st.subscriptions) (sub: sub, servers: _visible(st.servers.where((s) => s.groupId == sub.id).toList(), st, sortByPing)),
    ].where((g) => g.servers.isNotEmpty || (!searching && (g.sub != null || st.servers.any((s) => s.groupId == null)))).toList();
    final empty = st.servers.isEmpty && st.subscriptions.isEmpty;
    final visibleCount = groups.fold<int>(0, (n, g) => n + g.servers.length);
    // A phone: the search is an input above the servers, with the filter beside it, not an icon in the top bar.
    final phone = context.isCompact;

    return PageScaffold(
      title: l.servers,
      // With nothing added the first-server card sits in the middle of the page.
      centerVertically: empty,
      // A phone's title is centered: the test button is on its left, Add on its right.
      leading: phone && !empty
          ? RoundButton(icon: LucideIcons.activity, tooltip: l.testServers, busy: st.testing.contains('*'), onPressed: () => ref.read(serversProvider.notifier).test(all: true))
          : null,
      actions: empty
          ? null
          : ToolbarGroup(
              children: [
                if (!phone) SearchToolbar(value: st.query, onChanged: ref.read(serversProvider.notifier).setQuery, hint: l.searchServers),
                if (!phone) RoundButton(icon: LucideIcons.activity, tooltip: l.testServers, busy: st.testing.contains('*'), onPressed: () => ref.read(serversProvider.notifier).test(all: true)),
                if (!phone) _LatencyFilter(value: st.pingFilter),
                RoundButton(icon: LucideIcons.plus, tooltip: l.addServers, solid: true, onPressed: () => showAddServers(context, ref)),
              ],
            ),
      children: [
        if (empty)
          Panel(
            child: EmptyState(icon: LucideIcons.shield, title: l.addFirstServer, message: l.addFirstServerMsg, action: l.addServers, onAction: () => showAddServers(context, ref)),
          )
        else ...[
          const _ConnectionCard(),
          const SizedBox(height: 16),
          if (phone) ...[
            Row(
              children: [
                Expanded(
                  child: SearchField(value: st.query, onChanged: ref.read(serversProvider.notifier).setQuery, hint: l.searchServers),
                ),
                const SizedBox(width: 8),
                _LatencyFilter(value: st.pingFilter),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (searching && visibleCount == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(l.noServersMatch, style: AppText.body.copyWith(color: c.inkSecondary)),
              ),
            ),
          for (final g in groups) ...[_GroupPanel(sub: g.sub, servers: g.servers, searching: searching), const SizedBox(height: 16)],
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
        onSelected: (v) => ref.read(serversProvider.notifier).setPingFilter(v < 0 ? null : v),
        entries: [
          for (final o in const [-1, 0, 100, 300, 500]) MenuOption<int>(o, o < 0 ? l.filterAll : (o == 0 ? l.filterAnswered : l.filterUnder(o)), selected: o < 0 ? value == null : value == o),
        ],
        builder: (context, open, hover) => IgnorePointer(
          child: RoundButton(icon: LucideIcons.listFilter, tooltip: l.filterAnswered, active: value != null || open || hover, onPressed: () {}),
        ),
      ),
    );
  }
}

/// Connection over Auto Select, one card.
class _ConnectionCard extends ConsumerWidget {
  const _ConnectionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final conn = ref.watch(connectionProvider);
    final st = ref.watch(serversProvider);
    final smart = ref.pref(K.smartSelect);
    final scope = ref.pref(K.smartScope);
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
                _SwitchIcon(on: wantsOn, on_: LucideIcons.shieldCheck, off: LucideIcons.shieldOff, size: 44, tone: c.accent),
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
                                decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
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
                                    motion: CurveMotion(time: const Duration(milliseconds: 300)),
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
                            layoutBuilder: (current, previous) => Stack(alignment: AlignmentDirectional.centerStart, children: [...previous, ?current]),
                            child: Text(
                              name ?? l.selectServerThenConnect,
                              key: ValueKey(name),
                              style: AppText.secondary.copyWith(color: c.inkSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        if (on) ...[
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.clock, size: 13, color: c.inkSecondary),
                              const SizedBox(width: 6),
                              DefaultTextStyle.merge(
                                style: AppText.secondary.copyWith(color: c.inkSecondary),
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
                _ConnectPill(on: wantsOn, onTap: () => toggleConnection(context, ref)),
              ],
            ),
          ),
          const Hairline(),
          if (context.isCompact)
            const _AutoSelectRow()
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  _SwitchIcon(on: smart && on, on_: LucideIcons.zap, off: LucideIcons.zapOff, size: 26, tone: c.accent),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.autoSelect, style: AppText.body.copyWith(color: c.ink)),
                        Text(l.autoSelectDesc, style: AppText.secondary.copyWith(color: c.inkSecondary)),
                      ],
                    ),
                  ),
                  ..._scopeControls(context, ref, l, scope, on: smart && on, enabled: st.servers.isNotEmpty),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Where Auto Select looks: every server, the active group, or one of the person's own lists (with edit and delete beside it).
/// With [on] false Auto Select is off, and Off is the chosen option: choosing any other option turns it on there.
List<Widget> _scopeControls(BuildContext context, WidgetRef ref, AppL10n l, String scope, {required bool on, required bool enabled}) {
  const newList = '\u0000new';
  const off = '\u0000off';
  final lists = decodeSmartLists(ref.watch(prefsProvider.select((p) => p.get(K.smartLists))));
  final shown = validScope(scope, lists);
  final id = listIdOf(shown);
  final active = id == null ? null : lists.where((x) => x.id == id).firstOrNull;
  final phone = context.isCompact;
  Future<void> deleteList(String id) async {
    final rest = [
      for (final x in lists)
        if (x.id != id) x,
    ];
    await ref.read(prefsProvider.notifier).set(K.smartLists, encodeSmartLists(rest));
    await ref.read(prefsProvider.notifier).set(K.smartScope, 'all');
  }

  return [
    SelectMenu<String>(
      compactIcon: LucideIcons.settings2,
      title: l.autoSelect,
      enabled: enabled,
      options: [off, 'all', 'group', for (final x in lists) scopeOfList(x.id), newList],
      selected: on ? shown : off,
      decorate: (v) => v == off ? (icon: LucideIcons.zapOff, tone: context.c.inkSecondary) : null,
      label: (v) {
        if (v == off) return l.off;
        if (v == 'group') return l.scopeGroup;
        if (v == newList) return l.scopeNewList;
        final lid = listIdOf(v);
        return lid == null ? l.scopeAll : (lists.where((x) => x.id == lid).firstOrNull?.name ?? l.scopeAll);
      },
      onChanged: (v) {
        if (v == off) {
          setAutoSelect(ref, false);
        } else if (v == newList) {
          showSmartList(context);
        } else {
          ref.setPref(K.smartScope, v);
          setAutoSelect(ref, true);
        }
      },
      // A phone has no room for the two buttons beside the control, so they are in its sheet.
      footer: phone && active != null
          ? [
              const MenuDivider<String>(),
              MenuOption<String>(
                null,
                l.smartListEditTip,
                icon: LucideIcons.pencil,
                onTap: () => showSmartList(context, editing: active.id),
              ),
              MenuOption<String>(null, l.smartListDeleteTip, icon: LucideIcons.trash2, tone: context.c.danger, tintLabel: true, onTap: () => deleteList(active.id)),
            ]
          : null,
    ),
    if (active != null && !phone && on) ...[
      const SizedBox(width: 6),
      RoundButton(
        icon: LucideIcons.pencil,
        size: 28,
        tooltip: l.smartListEditTip,
        onPressed: () => showSmartList(context, editing: active.id),
      ),
      const SizedBox(width: 4),
      RoundButton(icon: LucideIcons.trash2, size: 28, tooltip: l.smartListDeleteTip, onPressed: () => deleteList(active.id)),
    ],
  ];
}

/// The HH:MM:SS of the clock, in the surrounding text style.
class SessionClockPlain extends StatefulWidget {
  const SessionClockPlain({super.key, required this.since});
  final DateTime? since;
  @override
  State<SessionClockPlain> createState() => _SessionClockPlainState();
}

class _SessionClockPlainState extends State<SessionClockPlain> {
  late final Stream<int> _ticks = Stream.periodic(const Duration(seconds: 1), (i) => i);

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
    stream: _ticks,
    builder: (_, _) => Text(
      uptime(widget.since == null ? Duration.zero : DateTime.now().difference(widget.since!)),
      style: DefaultTextStyle.of(context).style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    ),
  );
}

/// A phone's Auto Select row: a badge says whether it is on, and the row opens a sheet of the choices, Off first (the others are where
/// it looks: every server, the group, one of the person's own lists).
class _AutoSelectRow extends ConsumerWidget {
  const _AutoSelectRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    const off = '\u0000off';
    const newList = '\u0000new';
    final st = ref.watch(serversProvider);
    final smart = ref.pref(K.smartSelect);
    final scope = ref.pref(K.smartScope);
    final lists = decodeSmartLists(ref.watch(prefsProvider.select((p) => p.get(K.smartLists))));
    final on = smart && ref.watch(connectionProvider.select((x) => x.phase == Phase.on));
    final shown = validScope(scope, lists);
    final id = listIdOf(shown);
    final active = id == null ? null : lists.where((x) => x.id == id).firstOrNull;
    String label(String v) {
      if (v == off) return l.off;
      if (v == 'group') return l.scopeGroup;
      if (v == newList) return l.scopeNewList;
      final lid = listIdOf(v);
      return lid == null ? l.scopeAll : (lists.where((x) => x.id == lid).firstOrNull?.name ?? l.scopeAll);
    }

    final choices = ['all', 'group', for (final x in lists) scopeOfList(x.id)];
    final current = on ? shown : off;
    return AppMenuButton<String>(
      title: l.autoSelect,
      enabled: st.servers.isNotEmpty,
      entries: [
        MenuOption<String>(off, l.off, icon: LucideIcons.zapOff, selected: current == off),
        const MenuDivider<String>(),
        for (final v in choices) MenuOption<String>(v, label(v), selected: current == v),
        MenuOption<String>(newList, label(newList), icon: LucideIcons.plus, tone: c.accent),
        if (active != null) ...[
          const MenuDivider<String>(),
          MenuOption<String>(
            null,
            l.smartListEditTip,
            icon: LucideIcons.pencil,
            onTap: () => showSmartList(context, editing: active.id),
          ),
          MenuOption<String>(
            null,
            l.smartListDeleteTip,
            icon: LucideIcons.trash2,
            tone: c.danger,
            tintLabel: true,
            onTap: () async {
              await ref
                  .read(prefsProvider.notifier)
                  .set(
                    K.smartLists,
                    encodeSmartLists([
                      for (final x in lists)
                        if (x.id != active.id) x,
                    ]),
                  );
              await ref.read(prefsProvider.notifier).set(K.smartScope, 'all');
            },
          ),
        ],
      ],
      onSelected: (v) {
        if (v == off) {
          setAutoSelect(ref, false);
        } else if (v == newList) {
          showSmartList(context);
        } else {
          ref.setPref(K.smartScope, v);
          setAutoSelect(ref, true);
        }
      },
      builder: (context, open, hover) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _SwitchIcon(on: on, on_: LucideIcons.zap, off: LucideIcons.zapOff, size: 26, tone: c.accent),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.autoSelect, style: AppText.body.copyWith(color: c.ink)),
                  Text(
                    on ? label(shown) : l.autoSelectDesc,
                    style: AppText.secondary.copyWith(color: c.inkSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Chip2(on ? l.on : l.off, tone: on ? c.success : c.inkSecondary),
            const SizedBox(width: 6),
            Icon(Directionality.of(context) == TextDirection.rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight, size: 14, color: c.inkSecondary),
          ],
        ),
      ),
    );
  }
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
                    decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(2.5)),
                  )
                : Icon(LucideIcons.power, size: 13, color: tone),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppText.secondary.copyWith(color: tone, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card's icon: lit with the accent while on, grey while off, the symbol turning into the other when the switch moves.
class _SwitchIcon extends StatelessWidget {
  const _SwitchIcon({required this.on, required this.on_, required this.off, required this.size, required this.tone});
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
        gradient: on ? LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(tone, Colors.white, 0.18)!, tone]) : null,
        color: on ? null : c.control,
        boxShadow: on ? [BoxShadow(color: tone.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))] : null,
      ),
      child: AnimatedSwitcher(
        duration: kMed,
        transitionBuilder: (child, a) => ScaleTransition(
          scale: a,
          child: FadeTransition(opacity: a, child: child),
        ),
        child: Icon(on ? on_ : off, key: ValueKey(on), size: size * 0.5, color: on ? Colors.white : c.inkSecondary),
      ),
    );
  }
}

class _GroupPanel extends ConsumerWidget {
  const _GroupPanel({required this.sub, required this.servers, required this.searching});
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
                    onTap: () => ref.read(collapsedProvider.notifier).toggle(gid),
                    semanticLabel: title,
                    builder: (_, _, _, _) => Row(
                      children: [
                        AnimatedRotation(
                          turns: collapsed ? 0 : 0.25,
                          duration: kFast,
                          child: Icon(Directionality.of(context) == TextDirection.rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight, size: 14, color: c.inkSecondary),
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
                              if (sub != null)
                                _Usage(sub: sub!, count: servers.length)
                              else
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(l.serverCount(servers.length), style: AppText.secondary.copyWith(color: c.inkSecondary)),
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
                    // Desktop has room: test, update and support are buttons. A phone keeps them in the menu (support stays a button).
                    if (!phone && servers.isNotEmpty) ...[
                      RoundButton(
                        icon: LucideIcons.activity,
                        size: 30,
                        busy: testing,
                        tooltip: l.testGroup,
                        onPressed: () => ref.read(serversProvider.notifier).test(groupId: sub?.id),
                      ),
                      const SizedBox(width: 4),
                    ],
                    if (sub != null && !phone) ...[
                      RoundButton(
                        icon: LucideIcons.refreshCw,
                        size: 30,
                        busy: updating,
                        tooltip: l.updateSubscription,
                        onPressed: () => ref.read(serversProvider.notifier).updateSubscription(sub!.id),
                      ),
                      const SizedBox(width: 4),
                    ],
                    if (sub != null && sub!.supportUrl.isNotEmpty) ...[
                      RoundButton(
                        icon: LucideIcons.headphones,
                        size: 30,
                        tooltip: l.supportLink,
                        onPressed: () => launchUrl(Uri.parse(sub!.supportUrl), mode: LaunchMode.externalApplication),
                      ),
                      SizedBox(width: phone ? 8 : 4),
                    ],
                    AppMenuButton<String>(
                      title: title,
                      entries: [
                        if (phone && servers.isNotEmpty)
                          MenuOption<String>(
                            null,
                            l.testGroup,
                            icon: LucideIcons.activity,
                            onTap: () => ref.read(serversProvider.notifier).test(groupId: sub?.id),
                          ),
                        if (sub == null && servers.isNotEmpty)
                          MenuOption<String>(
                            null,
                            l.deleteAll,
                            icon: LucideIcons.trash2,
                            tone: c.danger,
                            tintLabel: true,
                            onTap: () async {
                              final ok = await showConfirm(context, title: l.deleteAllTitle, message: l.deleteAllMsg, confirmLabel: l.deleteAll, destructive: true);
                              if (!ok.ok) return;
                              final why = await ref.read(serversProvider.notifier).removeAll([
                                for (final x in ref.read(serversProvider).servers)
                                  if (x.groupId == null) x.id,
                              ]);
                              if (why != null && context.mounted) await showConfirm(context, title: l.deleteAll, message: why, confirmLabel: l.close, hideCancel: true);
                            },
                          ),
                        if (sub != null) ...[
                          if (phone) MenuOption<String>(null, l.updateSubscription, icon: LucideIcons.refreshCw, onTap: () => ref.read(serversProvider.notifier).updateSubscription(sub!.id)),
                          if (sub!.webPageUrl.isNotEmpty)
                            MenuOption<String>(
                              null,
                              l.webPage,
                              icon: LucideIcons.globe,
                              onTap: () => launchUrl(Uri.parse(sub!.webPageUrl), mode: LaunchMode.externalApplication),
                            ),
                          MenuOption<String>(null, l.editSubscription, icon: LucideIcons.pencil, onTap: () => showSubscriptionDialog(context, sub!)),
                          MenuOption<String>(
                            null,
                            l.deleteSubscription,
                            icon: LucideIcons.trash2,
                            tone: c.danger,
                            tintLabel: true,
                            onTap: () async {
                              final ok = await showConfirm(context, title: l.deleteSubscriptionTitle, message: l.deleteSubscriptionMsg, confirmLabel: l.delete, destructive: true);
                              if (!ok.ok) return;
                              final why = await ref.read(serversProvider.notifier).removeSubscription(sub!.id);
                              if (why != null && context.mounted) await showConfirm(context, title: l.deleteSubscription, message: why, confirmLabel: l.close, hideCancel: true);
                            },
                          ),
                        ],
                      ],
                      onSelected: (_) {},
                      builder: (context, open, hover) => IgnorePointer(
                        child: RoundButton(icon: LucideIcons.ellipsis, size: 30, busy: phone && (testing || updating), active: open || hover, tooltip: l.more, onPressed: () {}),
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
                            child: Text(l.groupEmpty, style: AppText.body.copyWith(color: c.inkSecondary)),
                          ),
                        ),
                      for (final s in servers) ...[const Hairline(), _ServerRow(server: s)],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// What is left of a subscription, on one line: data, days and the server count, each with its icon. Data over 1000 GB and an expiry more
/// than a year away say nothing a person needs, so they are left out.
class _Usage extends StatelessWidget {
  const _Usage({required this.sub, required this.count});
  final Subscription sub;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final share = sub.leftShare;
    final leftGb = share == null ? null : sub.totalGb! - sub.usedGb!;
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
    final pieces = <(IconData, String, Color)>[
      if (share != null && leftGb! <= 1000) (LucideIcons.hardDrive, share <= 0 ? l.usedUp : bytesText(leftGb * 1e9), share < 0.05 ? c.danger : (share < 0.15 ? c.warning : c.inkSecondary)),
      if (expiry != null) (LucideIcons.calendarClock, expiry.$1, expiry.$2),
      (LucideIcons.server, l.serverCount(count), c.inkSecondary),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text.rich(
        TextSpan(
          children: [
            for (var i = 0; i < pieces.length; i++) ...[
              if (i > 0)
                TextSpan(
                  text: '  \u00B7  ',
                  style: AppText.secondary.copyWith(color: c.inkSecondary),
                ),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: Icon(pieces[i].$1, size: 13, color: pieces[i].$3),
                ),
              ),
              TextSpan(
                text: pieces[i].$2,
                style: AppText.secondary.copyWith(color: pieces[i].$3),
              ),
            ],
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _ServerRow extends ConsumerWidget {
  const _ServerRow({required this.server});
  final Server server;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    // Only this row's own part of the state: a test updates every row's ping, and each row rebuilds only when its own changes.
    final (selected, hasPing, ms, pingError) = ref.watch(serversProvider.select((s) => (s.selectedId == server.id, s.pings.containsKey(server.id), s.pings[server.id], s.pingErrors[server.id])));
    return Pressable(
      onTap: () {
        ref.read(serversProvider.notifier).select(server.id);
        if (server.needsAuth) showSignIn(context, server.id);
      },
      semanticLabel: server.name,
      builder: (context, hover, pressed, focused) => AnimatedContainer(
        duration: kFast,
        color: selected ? c.accent.withValues(alpha: 0.07) : (hover ? c.hover : Colors.transparent),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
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
            SizedBox(width: 26, child: Text(server.flag, style: const TextStyle(fontSize: 19))),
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
                  Text(
                    server.needsAuth ? l.needsSignInLabel : server.protocol,
                    style: AppText.secondary.copyWith(color: server.needsAuth ? c.warning : c.inkSecondary),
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
                          onTap: () => showAppDialog<void>(context, (_) => _FailureDialog(name: server.name, reason: pingError)),
                          child: Chip2(l.testFailed, tone: c.danger),
                        ),
                      )
                    : Chip2(ms == null ? l.timeout : '$ms ms', tone: ms == null ? c.danger : (ms < 300 ? c.success : (ms <= 1000 ? c.warning : c.danger))),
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
                    icon: LucideIcons.activity,
                    onTap: () => ref.read(serversProvider.notifier).test(serverId: server.id),
                  ),
                  MenuOption<void>(null, l.editServer, icon: LucideIcons.pencil, onTap: () => showEditServer(context, server)),
                  const MenuDivider<void>(),
                  MenuOption<void>(
                    null,
                    l.delete,
                    icon: LucideIcons.trash2,
                    tone: c.danger,
                    tintLabel: true,
                    onTap: () async {
                      final ok = await showConfirm(context, title: l.deleteServerTitle, message: l.removeServerMsg, confirmLabel: l.delete, destructive: true);
                      if (!ok.ok || !context.mounted) return;
                      final why = await ref.read(serversProvider.notifier).remove(server.id);
                      if (why != null && context.mounted) showToast(context, why);
                    },
                  ),
                ],
                builder: (context, open, hover) => IgnorePointer(
                  child: RoundButton(icon: LucideIcons.ellipsis, size: 28, tooltip: l.editServer, active: open, onPressed: () {}),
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
  const _ActiveMark({required this.active, required this.label, required this.onTap});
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
          border: Border.all(color: active ? c.accent : (hover ? c.accent.withValues(alpha: 0.7) : c.inkSecondary.withValues(alpha: 0.45)), width: 1.4),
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
        AppButton(l.copy, onPressed: () => Clipboard.setData(ClipboardData(text: reason))),
        AppButton(l.close, kind: ButtonKind.solid, onPressed: () => Navigator.pop(context)),
      ],
      child: SelectableText(reason, style: AppText.mono(12, 500).copyWith(color: c.ink)),
    );
  }
}
