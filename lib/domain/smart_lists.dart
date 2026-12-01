import 'dart:convert';

/// A list of servers Auto Select may choose from (a custom scope): a name and the proxy servers in it.
class SmartList {
  const SmartList(this.id, this.name, this.servers);
  final String id, name;
  final Set<String> servers;

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'servers': servers.toList()};
  static SmartList fromJson(Map<String, dynamic> j) => SmartList(j['id'] as String, j['name'] as String, {for (final s in (j['servers'] as List? ?? const [])) '$s'});
}

List<SmartList> decodeSmartLists(String raw) {
  if (raw.isEmpty) return const [];
  try {
    return [for (final j in jsonDecode(raw) as List) SmartList.fromJson(j as Map<String, dynamic>)];
  } catch (_) {
    return const []; // an unreadable value is no lists, never a crash
  }
}

String encodeSmartLists(List<SmartList> lists) => jsonEncode([for (final l in lists) l.toJson()]);

const _listPrefix = 'list:';
String scopeOfList(String id) => '$_listPrefix$id';
String? listIdOf(String scope) => scope.startsWith(_listPrefix) ? scope.substring(_listPrefix.length) : null;

/// A server was removed: it leaves every list.
List<SmartList> withoutServers(List<SmartList> lists, Set<String> existing) => [for (final l in lists) SmartList(l.id, l.name, l.servers.intersection(existing))];

/// The scope to use after the lists changed: a list that is gone or empty is "every server" again.
String validScope(String scope, List<SmartList> lists) {
  final id = listIdOf(scope);
  if (id == null) return scope;
  final l = lists.where((x) => x.id == id).firstOrNull;
  return l == null || l.servers.isEmpty ? 'all' : scope;
}
