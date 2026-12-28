import 'dart:convert';
import 'dart:io' show InternetAddress;

import 'server_form.dart' show Options, boolean, listOf, string, tlsOn;

/// Why a server does not protect what goes through it.
enum ServerRisk {
  /// It is not checked that the server is the right one: anyone on the way can stand in for it.
  identity,

  /// What goes to it is not encrypted.
  plain,

  /// It is, with a cipher that is broken or lets the traffic be changed.
  weak,
}

/// Protocols with no encryption of their own, which TLS has to give them.
const _bare = {'vless', 'trojan', 'http', 'socks'};

/// Shadowsocks' ciphers from before AEAD: what they carry can be changed on the way, and RC4 also read.
bool _oldCipher(String method) => method.startsWith('rc4') || method.endsWith('-cfb') || method.endsWith('-ctr') || const {'chacha20', 'chacha20-ietf', 'salsa20', 'xchacha20', 'table'}.contains(method);

/// The risks of a server from its stored [options] (sing-box's JSON), in the order of [ServerRisk]. None for one on this device, which
/// nobody is between, and for what is not JSON (an OpenVPN profile, which the service checks itself).
List<ServerRisk> serverRisks(String protocol, String options) {
  final Options o;
  try {
    o = Map<String, dynamic>.from(jsonDecode(options) as Map);
  } catch (_) {
    return const [];
  }
  if (_onThisDevice(string(o, ['server']))) return const [];
  final tls = tlsOn(protocol, o);
  // Reality proves the server with its key, and a pinned key is checked whatever `insecure` says.
  final proven = boolean(o, ['tls', 'reality', 'enabled']) || listOf(o, ['tls', 'certificate_public_key_sha256']).isNotEmpty;
  final method = string(o, ['method']).toLowerCase();
  // Its plugin can wrap it in TLS.
  final wrapped = string(o, ['plugin']) == 'v2ray-plugin' && string(o, ['plugin_opts']).split(';').contains('tls');
  return [
    if (tls && !proven && boolean(o, ['tls', 'insecure']) || boolean(o, ['eap_tls', 'insecure']) || protocol == 'ssh' && listOf(o, ['host_key']).isEmpty) ServerRisk.identity,
    if (!tls && (_bare.contains(protocol) || protocol == 'vmess' && const {'none', 'zero'}.contains(string(o, ['security']))) || protocol == 'shadowsocks' && const {'none', 'plain'}.contains(method) && !wrapped)
      ServerRisk.plain,
    if (protocol == 'shadowsocks' && _oldCipher(method)) ServerRisk.weak,
  ];
}

/// Whether a subscription's address is sent, and its servers received, with no encryption.
bool plainAddress(String url) {
  final u = Uri.tryParse(url.trim());
  return u != null && u.scheme == 'http' && !_onThisDevice(u.host);
}

bool _onThisDevice(String host) => host == 'localhost' || (InternetAddress.tryParse(host)?.isLoopback ?? false);
