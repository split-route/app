import 'dart:convert';

import '../core/platform.dart';
import 'releases.dart' show defaultReleaseBase;

/// The rules every routing profile starts with. Each has a fixed match (an address list, or the release's sing-box rule-sets) that the
/// person can turn on and off, move, and point elsewhere, but not rename, change or remove. What they match lives here, not in the
/// database, so an update of the app updates them; only the country rule's sets are stored, since the person picks the country.
enum BuiltinRule {
  /// Not a list: IPv6 is refused as a whole (the service gives the tun an IPv6 address and answers IPv6 lookups empty), before any
  /// rule. Always first, never moved.
  ipv6(action: 'block', on: false, entries: 0),
  /// Known malware, phishing and crypto miner sites. Ahead of every other list, so none that goes direct lets one through; only the
  /// person's own rules above it do. What it refuses is told of (`threatsProvider`).
  threats(action: 'block', on: true, entries: 0),
  // The blocking comes before the direct lists, so an ad is refused even when a direct list has it or a picked app asks for it.
  ads(action: 'block', on: false, entries: 0),
  lan(action: 'direct', on: true, entries: 14),
  // Apps the person picks go direct (Android: they are left out of the VPN). Right after the LAN: a picked app is never proxied by a
  // list after it.
  apps(action: 'direct', on: false, entries: 0),
  apple(action: 'direct', on: false, entries: 0),
  country(action: 'direct', on: true, entries: 0);

  const BuiltinRule({required this.action, required this.on, required this.entries});

  /// What a new profile starts with.
  final String action;
  final bool on;

  /// For a rule whose match is here, not downloaded.
  final int entries;

  /// The stored name: unique within a profile like any rule's, and the list's name for the service. The screen shows a translated one.
  String get storedName => switch (this) {
    ipv6 => 'Block IPv6',
    lan => 'Bypass LAN',
    apps => 'Bypass apps',
    apple => 'Apple services',
    threats => 'Threat protection',
    ads => 'Block ads and trackers',
    country => 'Sites in a country',
  };

  /// The rule's id in a profile: one of each per profile, never reused (a profile id never comes back).
  String idIn(String profileId) => '$profileId-$name';

  /// The rule-sets it downloads (one OR of them all), or null for one whose match is [spec]. The country rule's are its stored ones.
  List<String>? get ruleSets => switch (this) {
    apple => const ['$ruleSetBase/domain/apple.srs'],
    ads => const ['$ruleSetBase/domain/category-ads-all.srs'],
    threats => const [
      '$ruleSetBase/domain/malware.srs',
      '$ruleSetBase/domain/phishing.srs',
      '$ruleSetBase/domain/cryptominers.srs',
      '$ruleSetBase/ip/malware.srs',
      '$ruleSetBase/ip/phishing.srs',
    ],
    country => countryRuleSets(defaultCountry),
    _ => null,
  };

  /// A setting of the app more than a rule: it has its switch elsewhere (Advanced, the threat protection page), one for every profile, only
  /// blocks, and is not among the rules on the Routing page.
  bool get isSetting => this == ipv6 || this == threats;

  /// Apple's services are a macOS rule; the apps one is where the installed apps can be listed (macOS, Android).
  bool get offered => switch (this) {
    apple => isMacOS,
    apps => isMacOS || isAndroid,
    _ => true,
  };

  /// The rule's fields as a custom rule's spec (sing-box's names), for one whose match is fixed here.
  Map<String, dynamic>? get spec => switch (this) {
    lan => const {'ip_cidr': lanCidrs},
    _ => null,
  };

  static BuiltinRule? of(String? name) => BuiltinRule.values.where((b) => b.name == name).firstOrNull;
}

/// The country of a new profile's country rule.
const defaultCountry = 'ir';

/// The release's sing-box rule-sets.
const ruleSetBase = '$defaultReleaseBase/sing-box';

/// A country's rule-sets: its address ranges (the release has them for every ISO 3166 country), and its sites by name, which only a
/// few countries have: the download skips that one when the release answers it has none ([isOptionalRuleSet]).
List<String> countryRuleSets(String code) => ['$ruleSetBase/ip/geoip-$code.srs', '$ruleSetBase/domain/geosite-$code.srs'];

/// A country's sites set, which the release may not have.
bool isOptionalRuleSet(String url) => url.startsWith('$ruleSetBase/domain/geosite-');

/// The country a country rule's sets are of.
String? countryOf(String urls) => RegExp(r'/geoip-([a-z]{2})\.srs').firstMatch(urls)?.group(1);

/// What never is the internet, IPv4 and IPv6: private, loopback, link-local, carrier-grade NAT, multicast, broadcast, "this network"
/// and the unspecified addresses, and unique-local IPv6.
const lanCidrs = [
  '0.0.0.0/8',
  '10.0.0.0/8',
  '100.64.0.0/10',
  '127.0.0.0/8',
  '169.254.0.0/16',
  '172.16.0.0/12',
  '192.168.0.0/16',
  '224.0.0.0/4',
  '255.255.255.255/32',
  '::/128',
  '::1/128',
  'fc00::/7',
  'fe80::/10',
  'ff00::/8',
];

/// The apps rule's apps, as its spec stores them (`applications`, sing-box's field): bundle paths on macOS, package names on Android.
List<String> appsOf(String? spec) {
  if (spec == null) return const [];
  final v = (jsonDecode(spec) as Map<String, dynamic>)['applications'];
  return v is List ? v.cast<String>() : const [];
}

/// The stored spec of the apps rule with [apps].
String appsSpec(List<String> apps) => jsonEncode({'applications': apps});

