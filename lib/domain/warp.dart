import 'dart:convert';

import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'resolver_address.dart' show canonicalResolver;

/// Where Cloudflare WARP sits (`K.warp`): off, after the server (sites see Cloudflare) or before it (the network sees only WARP).
const warpPositions = ['', 'after', 'before'];

/// WARP as a server of its own: the ID and the protocol of its row, added with the account. The row holds no options: the account and
/// the WARP settings make the connection.
const warpServer = 'warp';

/// [name] as it is shown: without the mark Persian puts the plus of `WARP+` on the other side.
String shownWarp(String name) => name.endsWith('+') ? '$name\u200E' : name;

/// The connection's kind (`K.warpProtocol`): MASQUE over HTTP/2 or HTTP/3, or WireGuard. The first is the default: it runs over TCP, so it
/// works through every server.
const warpProtocols = ['h2', 'h3', 'wireguard'];

/// What the account needs keys for; one account has keys for one of the two at a time.
String warpTunnel(String protocol) => protocol == 'wireguard' ? 'wireguard' : 'masque';

/// The ports Cloudflare names for each.
List<int> warpPorts(String protocol) => protocol == 'wireguard' ? const [2408, 500, 1701, 4500] : const [443, 500, 1701, 4500, 4443, 8443, 8095];

final _license = RegExp(r'^[A-Za-z0-9]{8}-[A-Za-z0-9]{8}-[A-Za-z0-9]{8}$');
bool validWarpLicense(String s) => _license.hasMatch(s);

final _name = RegExp(r'^[a-z0-9]([a-z0-9.-]{0,251}[a-z0-9])?$');

/// The server name as the service takes it, or null when it would refuse it; empty is Cloudflare's own.
String? canonicalWarpName(String s) {
  final n = s.trim().toLowerCase();
  return n.isEmpty || _name.hasMatch(n) ? n : null;
}

/// The address as the service takes it, or null when it would refuse it; empty is Cloudflare's own.
String? canonicalWarpServer(String s) => s.trim().isEmpty ? '' : canonicalResolver(s);

/// The WARP account made on this device. All of it is secret: it is kept with the credentials and never exported.
class WarpAccount {
  const WarpAccount({required this.id, required this.token, required this.type, required this.tunnel, required this.keys, this.license = ''});
  final String id, token;

  /// free, limited or unlimited.
  final String type;
  final String tunnel;
  final List<int> keys;

  /// The key the person entered, if any.
  final String license;

  bool get paid => type.isNotEmpty && type != 'free';

  /// What the WARP server is called.
  String get title => license.isNotEmpty || paid ? 'WARP+' : 'WARP';

  String encode() => jsonEncode({'id': id, 'token': token, 'type': type, 'tunnel': tunnel, 'keys': base64Encode(keys), 'license': license});

  static WarpAccount? decode(String s) {
    try {
      final j = jsonDecode(s) as Map<String, dynamic>;
      return WarpAccount(
        id: j['id'] as String,
        token: j['token'] as String,
        type: j['type'] as String,
        tunnel: j['tunnel'] as String,
        keys: base64Decode(j['keys'] as String),
        license: j['license'] as String? ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}

/// What the service is sent; null while WARP is off. Without an account the keys are empty and the service refuses to connect: going on
/// without WARP would show what it is there to hide. The address, port and server name are for WARP before the server, or WARP as the
/// server ([position] is [warpServer]): after it, the
/// server reaches Cloudflare freely.
pb.WarpSpec? warpSpec({required String position, required String protocol, required WarpAccount? account, int mtu = 0, String server = '', int port = 0, String serverName = ''}) {
  if (position != 'after' && position != 'before' && position != warpServer) return null;
  // The keys decide between a new protocol being saved and its keys: both are never out of step for the service.
  final tunnel = account?.tunnel ?? warpTunnel(protocol);
  final kind = warpTunnel(protocol) == tunnel && warpProtocols.contains(protocol) ? protocol : (tunnel == 'wireguard' ? 'wireguard' : 'h2');
  final before = position != 'after';
  return pb.WarpSpec(
    after: !before,
    protocol: kind,
    keys: account?.keys ?? const [],
    mtu: mtu >= 1280 && mtu <= 1420 ? mtu : 0,
    server: before ? canonicalWarpServer(server) ?? '' : '',
    port: before && warpPorts(kind).contains(port) ? port : 0,
    serverName: before && kind != 'wireguard' ? canonicalWarpName(serverName) ?? '' : '',
  );
}
