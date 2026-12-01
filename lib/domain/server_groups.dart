import '../models/models.dart';

/// The servers by group, in the order of the Servers page: the hand-added ones first, then each subscription. Groups without a server
/// are left out. A group's [title] is null for the hand-added servers (the caller names them: it is a translated string).
List<({String? title, List<Server> servers})> groupServers(List<Server> servers, List<Subscription> subscriptions) => [
      (title: null, servers: servers.where((s) => s.groupId == null).toList()),
      for (final sub in subscriptions) (title: sub.name, servers: servers.where((s) => s.groupId == sub.id).toList()),
    ].where((g) => g.servers.isNotEmpty).toList();
