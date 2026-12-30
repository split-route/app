import 'dart:io' show InternetAddress, InternetAddressType, NetworkInterface;

import 'tun_exclude.dart';

/// This Mac's own addresses in other VPNs, such as NetBird, as typed: one per line or separated by commas or spaces. The kill switch lets
/// what leaves from them pass. [addresses] are the ones the service accepts (core: `config.ValidOtherVPN`; the same vectors test both),
/// without repeats; [bad] is the first entry it would refuse, and why. [network] are this Mac's addresses on its networks, which would let
/// everything out (see [networkAddresses]).
enum OtherVpnProblem { invalid, own, network, tooMany }

const maxOtherVpn = 4;

({List<String> addresses, (String, OtherVpnProblem)? bad}) parseOtherVpn(String text, {String fakeIpRange = '', Set<String> network = const {}}) {
  final out = <String>{};
  (String, OtherVpnProblem)? bad;
  for (final entry in text.split(RegExp(r'[\s,]+')).where((e) => e.isNotEmpty)) {
    final a = InternetAddress.tryParse(entry);
    final OtherVpnProblem? why = a == null || a.type != InternetAddressType.IPv4 || a.address != entry || !_unicast(a)
        ? OtherVpnProblem.invalid
        : parseTunExclude(entry, fakeIpRange: fakeIpRange).bad != null
            ? OtherVpnProblem.own
            : network.contains(entry)
                ? OtherVpnProblem.network
                : out.length >= maxOtherVpn && !out.contains(entry)
                    ? OtherVpnProblem.tooMany
                    : null;
    if (why == null) {
      out.add(entry);
    } else {
      bad ??= (entry, why);
    }
  }
  return (addresses: [...out], bad: bad);
}

bool _unicast(InternetAddress a) => !a.isLoopback && !a.isLinkLocal && !a.isMulticast && a.address != '0.0.0.0' && a.address != '255.255.255.255';

/// This Mac's addresses on its networks: every interface but the VPNs' own. The service checks it again each time it loads the rules.
Future<Set<String>> networkAddresses() async => {
      for (final i in await NetworkInterface.list(type: InternetAddressType.IPv4))
        if (!RegExp(r'^(utun|ppp|ipsec|tun|tap)\d').hasMatch(i.name))
          for (final a in i.addresses) a.address,
    };
