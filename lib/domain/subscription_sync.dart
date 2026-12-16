import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../store/database.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'releases.dart' show sha256Hex;

/// What a subscription update changes. Computed from the stored servers and what the provider sent; applied in one transaction
/// by the caller.
class SubscriptionPlan {
  SubscriptionPlan({required this.add, required this.update, required this.remove, required this.kept, this.note});

  /// Nodes to add as new servers.
  final List<pb.Node> add;

  /// Stored server id → the provider's node, for a server whose options changed.
  final Map<String, pb.Node> update;

  /// Stored server ids the provider dropped.
  final List<String> remove;

  /// Servers the provider dropped but that stay, because something still needs them (the selected server, a rule or the default
  /// route, a server that goes through it).
  final List<String> kept;

  /// A reason to tell the person (a filter that would have kept nothing).
  final String? note;
}

String _key(String name) => name.trim().toLowerCase();

/// A filter is a case-insensitive regular expression on names; one that doesn't compile keeps everything, and says so.
RegExp? _re(String s) {
  if (s.trim().isEmpty) return null;
  try {
    return RegExp(s, caseSensitive: false);
  } catch (_) {
    return null;
  }
}

/// The plain hash the options were kept with before [keyedHash]: still matched, for a server the person edited since (its
/// provider's options, which it was made from, are not here to hash again).
String hashOptions(String options) => sha256Hex(utf8.encode(options));

/// The hash a server's options are kept with in the database (`sourceHash`): keyed, because the options hold credentials, and a
/// plain hash of them could be used to guess a weak password offline. The key is in the secure store (`Secrets.hashOptions`).
String keyedHash(List<int> key, String options) => Hmac(sha256, key).convert(utf8.encode(options)).toString();

SubscriptionPlan planSubscriptionSync({
  required List<Server> stored,
  required List<pb.Node> nodes,
  String include = '',
  String exclude = '',
  int max = 0,
  Set<String> needed = const {},
  String Function(String options) hash = hashOptions,
  bool Function(Server have, pb.Node node)? lacksCredentials,
}) {
  final inc = _re(include), exc = _re(exclude);
  var wanted = [
    for (final n in nodes)
      if ((inc == null || inc.hasMatch(n.name)) && (exc == null || !exc.hasMatch(n.name))) n
  ];
  String? note;
  if (nodes.isNotEmpty && wanted.isEmpty) {
    // A filter that would keep no server of a non-empty answer changes nothing, and says so.
    return SubscriptionPlan(add: const [], update: const {}, remove: const [], kept: const [], note: 'The filters would keep no server, so nothing changed.');
  }
  if (max > 0 && wanted.length > max) wanted = wanted.sublist(0, max);

  final byName = {for (final s in stored) _key(s.name): s};
  final seen = <String>{};
  final add = <pb.Node>[];
  final update = <String, pb.Node>{};
  for (final n in wanted) {
    if (!seen.add(_key(n.name))) continue; // a duplicate name in one answer: the first wins, the schema allows one
    final have = byName[_key(n.name)];
    if (have == null) {
      add.add(n);
    } else if (n.protocol == have.protocol &&
        (!{hash(utf8.decode(n.options)), hashOptions(utf8.decode(n.options))}.contains(have.sourceHash) || (lacksCredentials?.call(have, n) ?? false))) {
      // Changed, or unchanged but missing a credential the store should have for it: writing it again puts that back.
      update[have.id] = n;
    }
  }
  final dropped = [
    for (final s in stored)
      if (!seen.contains(_key(s.name))) s
  ];
  // A dropped server stays while something needs it; so does whatever it goes through.
  final keep = <String>{...dropped.where((s) => needed.contains(s.id)).map((s) => s.id)};
  for (var grew = true; grew;) {
    grew = false;
    for (final s in stored) {
      final through = stored.where((o) => keep.contains(o.id) && o.viaServerId == s.id).isNotEmpty;
      final dependsOn = keep.contains(s.id) && s.viaServerId != null && dropped.any((d) => d.id == s.viaServerId);
      if ((through || dependsOn) && dropped.any((d) => d.id == s.id) && keep.add(s.id)) grew = true;
      if (dependsOn && keep.add(s.viaServerId!)) grew = true;
    }
  }
  // Servers that stay because a dropped server still goes through them.
  for (final s in dropped.where((d) => keep.contains(d.id) && d.viaServerId != null)) {
    keep.add(s.viaServerId!);
  }
  final remove = [
    for (final s in dropped)
      if (!keep.contains(s.id)) s.id
  ];
  if (keep.isNotEmpty) note = 'Some servers the provider dropped were kept because they are in use.';
  return SubscriptionPlan(add: add, update: update, remove: remove, kept: keep.toList(), note: note);
}

/// The totals of a `Subscription-Userinfo` header (`upload=1; download=2; total=3; expire=4`).
({int? used, int? total, DateTime? expires}) parseUserinfo(String? header) {
  if (header == null) return (used: null, total: null, expires: null);
  final m = <String, int>{};
  for (final part in header.split(';')) {
    final kv = part.trim().split('=');
    if (kv.length == 2) {
      final v = int.tryParse(kv[1].trim());
      if (v != null) m[kv[0].trim().toLowerCase()] = v;
    }
  }
  final used = (m['upload'] ?? 0) + (m['download'] ?? 0);
  final exp = m['expire'];
  return (
    used: m.containsKey('upload') || m.containsKey('download') ? used : null,
    total: m['total'],
    expires: exp != null && exp > 0 ? DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true) : null,
  );
}

/// A link a provider put in a response header (`profile-web-page-url`, `support-url`): kept only when it is an http or https address,
/// since the app opens it in the browser. Empty when the header is missing or anything else. [headers] has lowercase keys.
String providerLink(Map<String, String> headers, String name) {
  final v = (headers[name] ?? '').trim();
  final u = Uri.tryParse(v);
  return u != null && const {'http', 'https'}.contains(u.scheme) && u.host.isNotEmpty && v.length <= 2048 ? v : '';
}

/// The name a provider gives its subscription in the response headers: `profile-title` (plain, percent-encoded, or `base64:` and the
/// name in base64), else the file name of `content-disposition`. Null when it says none. [headers] has lowercase keys.
String? subscriptionTitle(Map<String, String> headers) {
  String? clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  var title = clean(headers['profile-title']);
  if (title != null) {
    if (title.toLowerCase().startsWith('base64:')) {
      final b = title.substring(7).trim();
      try {
        return clean(utf8.decode(base64.decode(base64.normalize(b))));
      } catch (_) {
        return null; // a bad encoding is no name, not garbage
      }
    }
    try {
      title = Uri.decodeComponent(title);
    } catch (_) {}
    return clean(title);
  }

  String? name;
  for (final raw in (headers['content-disposition'] ?? '').split(';')) {
    final part = raw.trim();
    final lower = part.toLowerCase();
    final eq = part.indexOf('=');
    if (eq < 0) continue;
    final v = part.substring(eq + 1);
    if (lower.startsWith('filename*=')) {
      // RFC 5987: charset'language'percent-encoded
      final pieces = v.split("'");
      try {
        name = Uri.decodeComponent(pieces.length >= 3 ? pieces.sublist(2).join("'") : v);
      } catch (_) {
        name = null;
      }
      break;
    }
    if (lower.startsWith('filename=')) name = v.trim().replaceAll(RegExp('^["\' ]+|["\' ]+\$'), '');
  }
  final n = clean(name);
  if (n == null) return null;
  final dot = n.lastIndexOf('.');
  return clean(dot > 0 ? n.substring(0, dot) : n);
}
