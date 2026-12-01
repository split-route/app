import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';

/// The servers by group, in the order of the Servers page: the hand-added ones first (when there are any), then each
/// subscription. Groups without a server are left out. Menus put the title over each group.
List<({String title, List<Server> servers})> serverGroups(ServersState st, AppL10n l) => [
      (title: l.addedServers, servers: st.servers.where((s) => s.groupId == null).toList()),
      for (final sub in st.subscriptions) (title: sub.name, servers: st.servers.where((s) => s.groupId == sub.id).toList()),
    ].where((g) => g.servers.isNotEmpty).toList();
