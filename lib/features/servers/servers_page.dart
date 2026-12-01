import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../shared/actions.dart';
import '../../domain/smart_lists.dart';
import 'server_dialogs.dart' show showAddServers, showSubscriptionDialog;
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
    ].where((g) => g.sub != null || g.servers.isNotEmpty || (!searching && st.servers.any((s) => s.groupId == null))).toList();
    final empty = st.servers.isEmpty && st.subscriptions.isEmpty;
    final visibleCount = groups.fold<int>(0, (n, g) => n + g.servers.length);

    return PageScaffold(
      title: l.servers,
      actions: empty
          ? null
          : ToolbarGroup(children: [
              SearchToolbar(value: st.query, onChanged: ref.read(serversProvider.notifier).setQuery, hint: l.searchServers),
              RoundButton(icon: LucideIcons.activity, tooltip: l.testServers, busy: st.testing.contains('*'), onPressed: () => ref.read(serversProvider.notifier).test(all: true)),
              _LatencyFilter(value: st.pingFilter),
              RoundButton(icon: LucideIcons.plus, tooltip: l.addServers, solid: true, onPressed: () => showAddServers(context)),
            ]),
      children: [
        if (empty)
          Panel(child: EmptyState(icon: LucideIcons.shield, title: l.addFirstServer, message: l.addFirstServerMsg, action: l.addServers, onAction: () => showAddServers(context)))
        else ...[
          const _ConnectionCard(),
          const SizedBox(height: 16),
          if (searching && visibleCount == 0)
            Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text(l.noServersMatch, style: AppText.body.copyWith(color: c.inkSecondary)))),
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
        onSelected: (v) => ref.read(serversProvider.notifier).setPingFilter(v < 0 ? null : v),
        entries: [
          for (final o in const [-1, 0, 100, 300, 500])
            MenuOption<int>(o, o < 0 ? l.filterAll : (o == 0 ? l.filterAnswered : l.filterUnder(o)), selected: o < 0 ? value == null : value == o),
        ],
        builder: (context, open, hover) => IgnorePointer(child: RoundButton(icon: LucideIcons.listFilter, tooltip: l.filterAnswered, active: value != null || open || hover, onPressed: () {})),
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
      child: Column(children: [
        Pressable(
          onTap: st.servers.isEmpty ? null : () => toggleConnection(context, ref),
          builder: (_, _, _, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              _SwitchIcon(on: wantsOn, on_: LucideIcons.shieldCheck, off: LucideIcons.shieldOff, size: 40, tone: c.accent),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  AnimatedSwitcher(duration: kFast, child: Text(title, key: ValueKey(title), style: AppText.heading.copyWith(color: c.ink))),
                  const SizedBox(height: 2),
                  if (conn.phase != Phase.connecting)
                    on
                        ? Row(mainAxisSize: MainAxisSize.min, children: [
                            DefaultTextStyle.merge(style: AppText.secondary.copyWith(color: c.inkSecondary), child: SessionClockPlain(since: conn.since)),
                            Flexible(child: Text(' - ${name ?? ''}', style: AppText.secondary.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ])
                        : Text(name ?? l.selectServerThenConnect, style: AppText.secondary.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
              AppSwitch(value: wantsOn, label: l.connection, pending: conn.phase == Phase.connecting, onChanged: st.servers.isEmpty ? null : (_) => toggleConnection(context, ref)),
            ]),
          ),
        ),
        const Hairline(),
        Pressable(
          onTap: st.servers.isEmpty ? null : () => setAutoSelect(ref, !(smart && on)),
          builder: (_, _, _, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              _SwitchIcon(on: smart && on, on_: LucideIcons.zap, off: LucideIcons.zapOff, size: 26, tone: c.coral),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.autoSelect, style: AppText.body.copyWith(color: c.ink)),
                  Text(l.autoSelectDesc, style: AppText.secondary.copyWith(color: c.inkSecondary)),
                ]),
              ),
              ..._scopeControls(context, ref, l, scope),
              const SizedBox(width: 12),
              AppSwitch(value: smart && on, label: l.autoSelect, onChanged: st.servers.isEmpty ? null : (v) => setAutoSelect(ref, v)),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// Where Auto Select looks: every server, the active group, or one of the person's own lists (with edit and delete beside it).
List<Widget> _scopeControls(BuildContext context, WidgetRef ref, AppL10n l, String scope) {
  const newList = '\u0000new';
  final lists = decodeSmartLists(ref.watch(prefsProvider.select((p) => p.get(K.smartLists))));
  final shown = validScope(scope, lists);
  final id = listIdOf(shown);
  final active = id == null ? null : lists.where((x) => x.id == id).firstOrNull;
  return [
    SelectMenu<String>(
      options: ['all', 'group', for (final x in lists) scopeOfList(x.id), newList],
      selected: shown,
      label: (v) {
        if (v == 'group') return l.scopeGroup;
        if (v == newList) return l.scopeNewList;
        final lid = listIdOf(v);
        return lid == null ? l.scopeAll : (lists.where((x) => x.id == lid).firstOrNull?.name ?? l.scopeAll);
      },
      onChanged: (v) => v == newList ? showSmartList(context) : ref.setPref(K.smartScope, v),
    ),
    if (active != null) ...[
      const SizedBox(width: 6),
      RoundButton(icon: LucideIcons.pencil, size: 28, tooltip: l.smartListEditTip, onPressed: () => showSmartList(context, editing: active.id)),
      const SizedBox(width: 4),
      RoundButton(
        icon: LucideIcons.trash2,
        size: 28,
        tooltip: l.smartListDeleteTip,
        onPressed: () async {
          final rest = [for (final x in lists) if (x.id != active.id) x];
          await ref.read(prefsProvider.notifier).set(K.smartLists, encodeSmartLists(rest));
          await ref.read(prefsProvider.notifier).set(K.smartScope, 'all');
        },
      ),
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
        transitionBuilder: (child, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: child)),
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
    return Panel(
      child: Column(children: [
        Container(
          color: c.header,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Expanded(
              child: Pressable(
                onTap: () => ref.read(collapsedProvider.notifier).toggle(gid),
                semanticLabel: title,
                builder: (_, _, _, _) => Row(children: [
                  AnimatedRotation(turns: collapsed ? 0 : 0.25, duration: kFast, child: Icon(Directionality.of(context) == TextDirection.rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight, size: 14, color: c.inkSecondary)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: AppText.heading.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (sub != null) _Usage(sub: sub!),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              padding: const EdgeInsets.symmetric(horizontal: 9),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(15)),
              child: Text('${servers.length}', style: AppText.secondary.copyWith(color: c.inkSecondary, fontFeatures: const [FontFeature.tabularFigures()])),
            ),
            const SizedBox(width: 8),
            RoundButton(icon: LucideIcons.activity, size: 30, tooltip: l.testGroup, busy: testing, onPressed: servers.isEmpty ? null : () => ref.read(serversProvider.notifier).test(groupId: sub?.id)),
            if (sub != null) ...[
              const SizedBox(width: 8),
              RoundButton(icon: LucideIcons.refreshCw, size: 30, tooltip: l.updateSubscription, busy: updating, onPressed: () => ref.read(serversProvider.notifier).updateSubscription(sub!.id)),
              const SizedBox(width: 8),
              RoundButton(icon: LucideIcons.info, size: 30, tooltip: l.subscriptionInfo, onPressed: () => showSubscriptionDialog(context, sub!)),
            ],
          ]),
        ),
        AnimatedSize(
          duration: kMed,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: collapsed
              ? const SizedBox(width: double.infinity)
              : Column(children: [
                  if (servers.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Align(alignment: AlignmentDirectional.centerStart, child: Text(l.groupEmpty, style: AppText.body.copyWith(color: c.inkSecondary)))),
                  for (final s in servers) ...[const Hairline(), _ServerRow(server: s)],
                ]),
        ),
      ]),
    );
  }
}

class _Usage extends StatelessWidget {
  const _Usage({required this.sub});
  final Subscription sub;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final share = sub.leftShare;
    final (text, tone) = share == null
        ? ('', c.inkSecondary)
        : share <= 0
            ? (l.usedUp, c.danger)
            : (l.usageLeft(bytesText((sub.totalGb! - sub.usedGb!) * 1e9)), share < 0.05 ? c.danger : (share < 0.15 ? c.warning : c.inkSecondary));
    final expiry = sub.expiresInDays == null ? '' : l.expiresIn(sub.expiresInDays!);
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      // One line that gives way with an ellipsis on a narrow window (a Row of two texts overflowed).
      child: Text.rich(
        TextSpan(children: [
          if (text.isNotEmpty) TextSpan(text: text, style: AppText.secondary.copyWith(color: tone)),
          if (text.isNotEmpty && expiry.isNotEmpty) TextSpan(text: '  ·  ', style: AppText.secondary.copyWith(color: c.inkSecondary)),
          if (expiry.isNotEmpty) TextSpan(text: expiry, style: AppText.secondary.copyWith(color: c.inkSecondary)),
        ]),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          _ActiveMark(active: selected, label: l.activeServer, onTap: () {
            ref.read(serversProvider.notifier).select(server.id);
            if (server.needsAuth) showSignIn(context, server.id);
          }),
          const SizedBox(width: 10),
          SizedBox(width: 30, child: Text(server.flag, style: const TextStyle(fontSize: 19))),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(server.name, style: AppText.bodyStrong.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 1),
              Text(server.needsAuth ? l.needsSignInLabel : (server.cdn ? '${server.protocol} · ${l.behindCloudflare}' : server.protocol),
                  style: AppText.secondary.copyWith(color: server.needsAuth ? c.warning : c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          if (hasPing)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: Chip2(ms == null ? (pingError ?? l.timeout) : '$ms ms', mono: true, tone: ms == null ? c.danger : (ms < 300 ? c.success : (ms <= 1000 ? c.warning : c.danger))),
            ),
          AnimatedOpacity(
            duration: kFast,
            opacity: hover || focused ? 1 : 0.55,
            child: RoundButton(icon: LucideIcons.pencil, size: 28, tooltip: l.editServer, onPressed: () => showEditServer(context, server)),
          ),
        ]),
      ),
    );
  }
}

/// The dot at the left of a server row: filled for the active server, a ring for the others; pressing it makes the server active.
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
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? c.accent : Colors.transparent,
          border: Border.all(color: active ? c.accent : (hover ? c.accent.withValues(alpha: 0.7) : c.inkSecondary.withValues(alpha: 0.45)), width: 1.5),
        ),
        child: active ? const Icon(LucideIcons.check, size: 12, color: Colors.white) : null,
      ),
    );
  }
}
