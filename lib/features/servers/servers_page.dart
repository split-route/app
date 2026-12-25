import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'add_flow.dart' show canAddFromQr, showAddFromQr, showAddServers;
import 'connection_card.dart';
import 'server_group_panel.dart';

class ServersPage extends ConsumerWidget {
  const ServersPage({super.key});

  /// Servers of one group, filtered and, after a test, sorted by ping (failures last, untested after): by [ServersState.sortPings], so a
  /// test of one server does not move it.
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
    final sort = st.sortPings;
    if (out.any((s) => sort.containsKey(s.id))) {
      int rank(Server s) =>
          !sort.containsKey(s.id) ? 2000000 : (sort[s.id] ?? 1000000);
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
    // The search is an input above the servers on every layout, with the filter and the test beside it. A phone's top bar has QR and
    // Add; a computer's has Add only, whose dialog has the QR ways too.
    final phone = context.isCompact;
    // QR: the camera where the device has one, an image on a Mac, as on Home.
    final qr = canAddFromQr ? SprRoundButton(icon: LucideIcons.scanLine, tooltip: l.addScanQr, onPressed: () => showAddFromQr(context, ref)) : null;

    // The buttons beside the search are as tall as it.
    final testAll = SprRoundButton(
      icon: LucideIcons.gauge,
      size: 40,
      tooltip: l.testServers,
      busy: st.testing.contains('*'),
      onPressed: st.testing.isNotEmpty && !st.testing.contains('*') ? null : () => ref.read(serversProvider.notifier).test(all: true),
    );
    return SprPageScaffold(
      title: l.servers,
      // With nothing added the way to the first server sits in the middle of the page.
      centerVertically: empty,
      // A phone's title is centered: QR on its left, Add on its right. With nothing added both are in the middle of the page instead.
      leading: phone && !empty ? qr : null,
      actions: empty
          ? null
          : SprToolbarGroup(
              children: [
                if (!phone) ?qr,
                SprRoundButton(
                  icon: LucideIcons.plus,
                  tooltip: l.addServers,
                  solid: !phone, // a phone's header: plain, like the QR button across from it
                  onPressed: () => showAddServers(context, ref),
                ),
              ],
            ),
      children: [
        if (empty)
          SprEmptyState(
            icon: LucideIcons.shield,
            title: l.addFirstServer,
            message: l.addFirstServerMsg,
            actions: [
              SprButton(l.addServers, icon: LucideIcons.plus, kind: SprButtonKind.solid, height: 40, onPressed: () => showAddServers(context, ref)),
              if (canAddFromQr) SprButton(l.addScanQr, icon: LucideIcons.scanLine, height: 40, onPressed: () => showAddFromQr(context, ref)),
            ],
          )
        else ...[
          const ConnectionCard(),
          // More room above the search than below it: it belongs to the list it filters.
          SizedBox(height: phone ? 16 : 20),
          Row(
            children: [
              Expanded(
                child: SprSearchField(
                  value: st.query,
                  onChanged: ref.read(serversProvider.notifier).setQuery,
                  hint: l.searchServers,
                ),
              ),
              const SizedBox(width: 8),
              _LatencyFilter(value: st.pingFilter),
              const SizedBox(width: 8),
              testAll,
            ],
          ),
          const SizedBox(height: 12),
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
            ServerGroupPanel(sub: g.sub, servers: g.servers, searching: searching),
            const SizedBox(height: 12),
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
      builder: (context, ref, _) => SprMenuButton<int>(
        minWidth: 250, // "Answered the latency test" in full
        title: l.filterAnswered,
        onSelected: (v) =>
            ref.read(serversProvider.notifier).setPingFilter(v < 0 ? null : v),
        entries: [
          for (final o in const [-1, 0, 100, 300, 500])
            SprMenuOption<int>(
              o,
              o < 0
                  ? l.filterAll
                  : (o == 0 ? l.filterAnswered : l.filterUnder(o)),
              selected: o < 0 ? value == null : value == o,
            ),
        ],
        builder: (context, open, hover) => IgnorePointer(
          child: SprRoundButton(
            icon: LucideIcons.listFilter,
            size: 40,
            tooltip: l.filterAnswered,
            active: value != null || open || hover,
            onPressed: () {},
          ),
        ),
      ),
    );
  }
}
