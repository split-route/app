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
import 'add_flow.dart' show canReadQrImage, canScanQr, qrImageAndImport, scanQrAndImport, showAddServers;
import 'connection_card.dart';
import 'server_group_panel.dart';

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

    final testAll = SprRoundButton(
      icon: LucideIcons.gauge,
      tooltip: l.testServers,
      busy: st.testing.contains('*'),
      onPressed: st.testing.isNotEmpty && !st.testing.contains('*') ? null : () => ref.read(serversProvider.notifier).test(all: true),
    );
    return SprPageScaffold(
      title: l.servers,
      // With nothing added the first-server card sits in the middle of the page.
      centerVertically: empty,
      // A phone's title is centered: QR on its left (the camera where the device has one, an image on a Mac, as on Home), Add on its
      // right. Test is beside the search.
      leading: !phone || empty
          ? null
          : canScanQr
          ? SprRoundButton(icon: LucideIcons.scanLine, tooltip: l.addScanQr, onPressed: () => scanQrAndImport(context, ref))
          : canReadQrImage
          ? SprRoundButton(icon: LucideIcons.qrCode, tooltip: l.addQrImage, onPressed: () => qrImageAndImport(context, ref))
          : null,
      actions: empty
          ? null
          : SprToolbarGroup(
              children: [
                if (!phone)
                  SprSearchToolbar(
                    value: st.query,
                    onChanged: ref.read(serversProvider.notifier).setQuery,
                    hint: l.searchServers,
                  ),
                if (!phone) _LatencyFilter(value: st.pingFilter),
                if (!phone) testAll,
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
          SprPanel(
            child: SprEmptyState(
              icon: LucideIcons.shield,
              title: l.addFirstServer,
              message: l.addFirstServerMsg,
              action: l.addServers,
              onAction: () => showAddServers(context, ref),
            ),
          )
        else ...[
          const ConnectionCard(),
          // As much room above the search as below it.
          SizedBox(height: phone ? 12 : 16),
          if (phone) ...[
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
        minWidth: 190,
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
            tooltip: l.filterAnswered,
            active: value != null || open || hover,
            onPressed: () {},
          ),
        ),
      ),
    );
  }
}
