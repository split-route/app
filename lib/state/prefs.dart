import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sealed_countries/sealed_countries.dart' show NaturalLanguage;
import 'package:shared_preferences/shared_preferences.dart';

/// UI preferences, stored with shared_preferences. Like the macOS app's `Prefs`, none of them is engine state.
class PrefKey<T> {
  const PrefKey(this.name, this.def);
  final String name;
  final T def;
}

abstract final class K {
  static const theme = PrefKey<String>('theme', 'system'); // system | light | dark
  static const locale = PrefKey<String>('locale', 'system'); // en | fa; system: not chosen yet, the system's language
  static const onboarded = PrefKey<bool>('onboarded', false); // the first-run page was finished
  static const speedUnit = PrefKey<String>('speedUnit', 'bits'); // bits | bytes
  static const showDisconnectMessage = PrefKey<bool>('showDisconnectMessage', false);
  static const tlsFragment = PrefKey<bool>('tlsFragment', false);
  static const tlsRecordFragment = PrefKey<bool>('tlsRecordFragment', false);
  static const killSwitch = PrefKey<bool>('killSwitch', false);
  static const killSwitchLan = PrefKey<bool>('killSwitchLan', true);
  static const alwaysOn = PrefKey<bool>('alwaysOn', false);
  static const disconnectOnSleep = PrefKey<bool>('disconnectOnSleep', false);
  static const launchAtLogin = PrefKey<bool>('launchAtLogin', false);
  static const subAutoUpdate = PrefKey<bool>('subAutoUpdate', true);
  static const subInterval = PrefKey<int>('subInterval', 24);
  static const subOnOpen = PrefKey<bool>('subOnOpen', false);
  static const ruleAutoUpdate = PrefKey<bool>('ruleAutoUpdate', true);
  static const ruleInterval = PrefKey<int>('ruleInterval', 24);
  static const ruleOnOpen = PrefKey<bool>('ruleOnOpen', false);
  static const subLast = PrefKey<int>('subLast', 0); // when subscriptions were last tried (ms since 1970), success or not
  static const ruleLast = PrefKey<int>('ruleLast', 0);
  static const confirmDisconnect = PrefKey<bool>('confirmDisconnect', true);
  static const confirmKillSwitch = PrefKey<bool>('confirmKillSwitch', true);
  static const confirmProfile = PrefKey<bool>('confirmProfile', true);
  static const quitAction = PrefKey<String>('quitAction', 'ask'); // ask | keep | disconnect
  static const blockStun = PrefKey<bool>('blockStun', false);
  static const blockQuic = PrefKey<bool>('blockQuic', false);
  static const tlsFingerprint = PrefKey<String>('tlsFingerprint', '');
  static const dnsType = PrefKey<String>('dnsType', 'tcp');
  static const dnsServer = PrefKey<String>('dnsServer', '8.8.8.8');

  /// The resolvers the tunnels use, in the order they are asked, one `type|text` per line (see `DnsEntry`); empty is the single one of
  /// dnsType and dnsServer, which a list replaces once the person has chosen one.
  static const dnsList = PrefKey<String>('dnsList', '');

  /// The resolvers for direct names, in order, in the same form; empty is the system's own.
  static const dnsDirect = PrefKey<String>('dnsDirect', '');
  static const fakeIp = PrefKey<bool>('fakeIp', false); // answer names that go through a tunnel with fake addresses
  static const fakeIpRange = PrefKey<String>('fakeIpRange', ''); // '' is the default range
  static const preferServerDns = PrefKey<bool>('preferServerDns', true); // OpenVPN: ask the resolvers the server pushes
  static const tunStack = PrefKey<String>('tunStack', ''); // '' is the service's default, or 'gvisor'
  static const tunMtu = PrefKey<int>('tunMtu', 0);
  static const testUrl = PrefKey<String>('testUrl', 'http://captive.apple.com/hotspot-detect.html');
  static const testCustomUrl = PrefKey<String>('testCustomUrl', ''); // the address behind the "Custom" choice
  static const autoUpdateCheck = PrefKey<bool>('autoUpdateCheck', true);
  static const autoUpdateDownload = PrefKey<bool>('autoUpdateDownload', true);
  static const statsRange = PrefKey<String>('statsRange', 'today');
  static const collapsed = PrefKey<String>('collapsed', ''); // comma separated group ids
  static const hideDisabledRules = PrefKey<bool>('hideDisabledRules', false); // Routing leaves out rules that were off when it opened
}

final sharedPrefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('override in main'));

class Prefs {
  const Prefs(this._store);
  final SharedPreferences _store;

  T get<T>(PrefKey<T> k) {
    final v = _store.get(k.name);
    return v is T ? v : k.def;
  }
}

class PrefsNotifier extends Notifier<Prefs> {
  @override
  Prefs build() => Prefs(ref.watch(sharedPrefsProvider));

  Future<void> set<T>(PrefKey<T> k, T value) async {
    final s = ref.read(sharedPrefsProvider);
    switch (value) {
      case final bool v:
        await s.setBool(k.name, v);
      case final int v:
        await s.setInt(k.name, v);
      case final String v:
        await s.setString(k.name, v);
    }
    // A new object so watchers rebuild; the store itself is the same.
    state = Prefs(s);
  }
}

final prefsProvider = NotifierProvider<PrefsNotifier, Prefs>(PrefsNotifier.new);

extension PrefsRef on WidgetRef {
  /// Watches one preference only.
  T pref<T>(PrefKey<T> k) => watch(prefsProvider.select((p) => p.get(k)));
  void setPref<T>(PrefKey<T> k, T v) => read(prefsProvider.notifier).set(k, v);
}

/// How long each try of a server test waits for an answer. Fixed: a CDN-fronted server can take several seconds for a first handshake,
/// and a name with several addresses may spend sing-box's 5s connect timeout on one that is blocked before it dials the next.
const testTimeoutSec = 10;

/// Ready-made test addresses, the most used first (every one of them answers with an empty or tiny body; the first group are the
/// endpoints phones and browsers themselves ask). The names are unique: a site that answers both on http and https is listed twice.
/// Hiddify's list is covered, and Fedora and GNOME (a Linux desktop's own checks) kept.
const testUrlPresets = <(String, String)>[
  ('Apple', 'http://captive.apple.com/hotspot-detect.html'),
  ('Cloudflare', 'http://cp.cloudflare.com/generate_204'),
  ('Google', 'http://www.gstatic.com/generate_204'),
  ('Google (HTTPS)', 'https://www.gstatic.com/generate_204'),
  ('Google (Android)', 'http://connectivitycheck.gstatic.com/generate_204'),
  ('Cloudflare (HTTPS)', 'https://cp.cloudflare.com/generate_204'),
  ('Google (www)', 'http://www.google.com/generate_204'),
  ('Google (www, HTTPS)', 'https://www.google.com/generate_204'),
  ('Firefox', 'http://detectportal.firefox.com'),
  ('Cloudflare DNS', 'http://1.1.1.1'),
  ('Cloudflare DNS (HTTPS)', 'https://1.1.1.1'),
  ('YouTube', 'https://redirector.googlevideo.com/generate_204'),
  ('Kernel.org', 'http://kernel.org'),
  ('Ubuntu', 'http://connectivity-check.ubuntu.com/'),
  ('Fedora', 'http://fedoraproject.org/static/hotspot.txt'),
  ('GNOME', 'http://nmcheck.gnome.org/check_network_status.txt'),
];

/// What the user wants the service to run. These are the app's own state (not engine state): the snapshot is built from them.
abstract final class D {
  static const vpnOn = PrefKey<bool>('vpnOn', false);

  /// The speeds beside the menu bar icon while connected (macOS, like Shadowrocket's speed view).
  static const traySpeed = PrefKey<bool>('traySpeed', false);

  /// The time connected beside the menu bar icon while connected (macOS).
  static const trayTime = PrefKey<bool>('trayTime', false);
  static const selectedServer = PrefKey<String>('selectedServer', '');

  /// The group whose Auto row is selected: '' none, '-' the servers with no subscription, else the subscription id. Auto stays on until
  /// another server is chosen. The mode is the group's chosen one (`AutoModes.chosen`).
  static const autoGroup = PrefKey<String>('autoGroup', '');
  static const profile = PrefKey<String>('profile', 'p1');

  /// Proxy mode: a local SOCKS and HTTP proxy instead of the VPN. The password is a secret and is kept in `Secrets`.
  static const proxyMode = PrefKey<bool>('proxyMode', false);
  static const proxyPort = PrefKey<int>('proxyPort', 7890);
  static const proxyLan = PrefKey<bool>('proxyLan', false); // listen on every address (needs the login)
  static const proxyAuth = PrefKey<bool>('proxyAuth', true); // the login of a loopback proxy; always on when shared
  static const proxyUser = PrefKey<String>('proxyUser', 'splitroute');

  /// The Swift app's data was brought over, or the person said no: the app does not ask again.
  static const legacyHandled = PrefKey<bool>('legacyHandled', false);

  /// The first bucket Statistics may pull from the service: after a reset, the service's older log is not pulled back.
  static const statsFrom = PrefKey<int>('statsFrom', 0);
}

/// The app's language for the [K.locale] preference: before one is chosen, the system's when the app has it, else English.
String languageOf(String pref) => pref != 'system' ? pref : (PlatformDispatcher.instance.locale.languageCode == 'fa' ? 'fa' : 'en');

/// A language's name in that language (the app's two: en, fa).
String languageName(String code) => NaturalLanguage.fromCodeShort(code).namesNative.first;

/// The [K.locale] preference as a locale.
Locale localeOf(String pref) => Locale(languageOf(pref));
