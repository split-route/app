import 'dart:convert';

/// The network the device is on. [kind] is `wifi`, `ethernet`, `cellular` or '' (none, or one the app has no opinion on). [key] is the
/// hardware address it is recognized by: the router's (macOS), the access point's (Android); empty when the system doesn't say.
/// [name] is the Wi-Fi's (Android only). [id] tells one connection from another when there is no [key].
typedef NetworkNow = ({String kind, String key, String name, String id});

/// A network the person trusts. A place can have several [keys]: a home with more than one access point.
typedef TrustedNetwork = ({String name, List<String> keys});

List<TrustedNetwork> parseTrusted(String raw) {
  final Object? j;
  try {
    j = jsonDecode(raw.isEmpty ? '[]' : raw);
  } on FormatException {
    return const [];
  }
  return [
    if (j is List)
      for (final e in j)
        if (e case {'name': final String name, 'keys': final List<Object?> keys}) (name: name, keys: [...keys.whereType<String>()]),
  ];
}

String encodeTrusted(List<TrustedNetwork> all) => jsonEncode([
      for (final n in all) {'name': n.name, 'keys': n.keys},
    ]);

/// [all] with the network at [key] added; another access point of a network that is there ([name]) joins it.
List<TrustedNetwork> addTrusted(List<TrustedNetwork> all, String name, String key) {
  final k = key.toLowerCase();
  if (all.any((n) => n.keys.contains(k))) return all;
  final i = all.indexWhere((n) => n.name == name);
  if (i < 0) return [...all, (name: name, keys: [k])];
  return [...all]..[i] = (name: name, keys: [...all[i].keys, k]);
}

/// By the hardware address only: a Wi-Fi's name alone is anyone's to take.
bool isTrusted(List<TrustedNetwork> all, NetworkNow n) => n.key.isNotEmpty && all.any((t) => t.keys.contains(n.key.toLowerCase()));

/// What auto-connect wants on [n]: on, off, or null to leave the connection as it is. [holdOn]: the kill switch is on, and a
/// connection it guards is never ended without the person. A Wi-Fi that can't be recognized is not trusted.
bool? autoConnectWants(NetworkNow n, {required bool trusted, required bool mobile, required bool holdOn}) => switch (n.kind) {
      '' => null,
      _ when trusted => holdOn ? null : false,
      'wifi' => true,
      'cellular' when mobile => true,
      _ => null,
    };

/// One stay on a network: the person's own Connect or Disconnect holds until this changes. Moving between access points of the same
/// Wi-Fi is no change, unless one is trusted and the other is not; nor is mobile data that was lost and came back.
String networkStay(NetworkNow n, {required bool trusted}) => [n.kind, n.name.isNotEmpty ? n.name : (n.key.isNotEmpty ? n.key : (n.kind == 'wifi' ? n.id : '')), trusted].join('|');
