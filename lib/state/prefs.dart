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
  static const serverDownNotice = PrefKey<bool>('serverDownNotice', true); // the person is told when the chosen server stops answering
  static const leakWatch = PrefKey<bool>('leakWatch', true); // leak tests by themselves, and the person is told of a leak
  static const riskNotice = PrefKey<bool>('riskNotice', true); // the person is told when the server in use is not safe
  static const threatNotice = PrefKey<bool>('threatNotice', true); // a notification when a program tries to reach a known threat
  static const tlsFragment = PrefKey<bool>('tlsFragment', false);
  static const tlsRecordFragment = PrefKey<bool>('tlsRecordFragment', false);
  static const killSwitch = PrefKey<bool>('killSwitch', false);
  static const killSwitchAlways = PrefKey<bool>('killSwitchAlways', false); // block while the VPN is switched off too, not only when it drops
  static const killSwitchLan = PrefKey<bool>('killSwitchLan', true);
  static const alwaysOn = PrefKey<bool>('alwaysOn', false);
  static const autoConnect = PrefKey<bool>('autoConnect', false); // by the network the device is on (Android's WatchService reads it too)
  static const autoConnectMobile = PrefKey<bool>('autoConnectMobile', true); // on mobile data as well
  static const trustedNetworks = PrefKey<String>('trustedNetworks', ''); // see parseTrusted
  static const disconnectOnSleep = PrefKey<bool>('disconnectOnSleep', false);
  static const launchAtLogin = PrefKey<bool>('launchAtLogin', false);
  static const subAutoUpdate = PrefKey<bool>('subAutoUpdate', true);
  static const subInterval = PrefKey<int>('subInterval', 6);
  static const subOnOpen = PrefKey<bool>('subOnOpen', false);
  static const ruleAutoUpdate = PrefKey<bool>('ruleAutoUpdate', true);
  static const ruleInterval = PrefKey<int>('ruleInterval', 48);
  static const ruleOnOpen = PrefKey<bool>('ruleOnOpen', false);
  static const subLast = PrefKey<int>('subLast', 0); // when a subscription was last tried (ms since 1970), by itself or by hand, success or not
  static const blockStun = PrefKey<bool>('blockStun', false);
  static const blockDnsBypass = PrefKey<bool>('blockDnsBypass', false);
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
  static const tunExclude = PrefKey<String>('tunExclude', ''); // networks the tunnel leaves out, as typed (see parseTunExclude)
  static const otherVpn = PrefKey<String>('otherVpn', ''); // this Mac's addresses in other VPNs, as typed (see parseOtherVpn)
  static const dnsHosts = PrefKey<String>('dnsHosts', ''); // names with fixed addresses (see parseDnsHosts)
  static const mdns = PrefKey<bool>('mdns', true); // ask the local network for .local names: no other resolver knows them
  static const dnsCache = PrefKey<bool>('dnsCache', true);
  static const dnsCacheSize = PrefKey<int>('dnsCacheSize', 0); // 0 is the service's default
  static const dnsStale = PrefKey<bool>('dnsStale', false); // answer from an expired entry, and refresh it
  static const udpTimeout = PrefKey<int>('udpTimeout', 0); // seconds; 0 is the service's default
  static const udpMapping = PrefKey<String>('udpMapping', '');
  static const udpFiltering = PrefKey<String>('udpFiltering', '');
  static const udpNatMax = PrefKey<int>('udpNatMax', 0);
  static const warp = PrefKey<String>('warp', ''); // Cloudflare WARP: '' is off, 'after' or 'before' the server (see warpSpec)
  static const warpProtocol = PrefKey<String>('warpProtocol', 'h2');
  static const warpMtu = PrefKey<int>('warpMtu', 0); // 0 is the service's default
  static const warpServer = PrefKey<String>('warpServer', ''); // these three: before the server only; empty is Cloudflare's own
  static const warpPort = PrefKey<int>('warpPort', 0);
  static const warpName = PrefKey<String>('warpName', '');
  static const hotkeys = PrefKey<String>('hotkeys', ''); // the system-wide shortcuts (macOS; see Hotkey)
  static const testUrl = PrefKey<String>('testUrl', 'http://captive.apple.com/hotspot-detect.html');
  static const testCustomUrl = PrefKey<String>('testCustomUrl', ''); // the address behind the "Custom" choice
  static const autoUpdateCheck = PrefKey<bool>('autoUpdateCheck', true);
  static const autoUpdateDownload = PrefKey<bool>('autoUpdateDownload', true);
  static const statsRange = PrefKey<String>('statsRange', 'today');
  static const statistics = PrefKey<bool>('statistics', true); // keep how much went through
  static const usage = PrefKey<bool>('usage', true); // ... and which app, site and server it belonged to (only with statistics)
  static const collapsed = PrefKey<String>('collapsed', ''); // comma separated group ids
  static const control = PrefKey<bool>('control', false); // other programs may drive the app: the command line and MCP (see lib/control)
  static const controlPrivate = PrefKey<bool>('controlPrivate', false); // ... and read what was visited: connections, usage, logs
  static const hideDisabledRules = PrefKey<bool>('hideDisabledRules', false); // Routing leaves out rules that were off when it opened
}

final sharedPrefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('override in main'));

class Prefs {
  const Prefs(this._store);
  final SharedPreferences _store;

  T get<T>(PrefKey<T> k) {
    final v = _store.get(k.name);
    // Where a String? is wanted T is that, and an unset key would pass as one.
    return v is T && v != null ? v : k.def;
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

/// How long the first try of a server test waits for an answer (the service gives the second one less). Fixed: a server that needs
/// longer than this to answer is no use, and a lost first packet has been sent again by then.
const testTimeoutSec = 5;

/// The same for the service's own checks (Auto, the chosen server's latency), which decide to leave a server: a busy line gets longer.
const checkTimeoutSec = 10;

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

  /// The stay on a network auto-connect last acted on (see `networkStay`): it acts once on each.
  static const autoNetwork = PrefKey<String>('autoNetwork', '');

  /// The version whose changes the person has seen (whats_new.dart).
  static const seenVersion = PrefKey<String>('seenVersion', '');

  /// The speeds beside the menu bar icon while connected (macOS, like Shadowrocket's speed view).
  static const traySpeed = PrefKey<bool>('traySpeed', false);

  /// The time connected beside the menu bar icon while connected (macOS).
  static const trayTime = PrefKey<bool>('trayTime', false);
  static const selectedServer = PrefKey<String>('selectedServer', '');

  /// The servers chosen last, newest first, comma separated (the menu bar's Recent).
  static const recentServers = PrefKey<String>('recentServers', '');

  /// The group whose Auto row is selected: '' none, '-' the servers with no subscription, else the subscription id. Auto stays on until
  /// another server is chosen. The mode is the group's chosen one (`AutoModes.chosen`).
  static const autoGroup = PrefKey<String>('autoGroup', '');
  static const profile = PrefKey<String>('profile', 'p1');

  /// Proxy mode: a local SOCKS and HTTP proxy instead of the VPN. The password is a secret and is kept in `Secrets`.
  static const proxyMode = PrefKey<bool>('proxyMode', false);
  static const proxyPort = PrefKey<int>('proxyPort', 7890); // SOCKS (and HTTP, for who used it before HTTP had its own)
  static const proxyHttpPort = PrefKey<int>('proxyHttpPort', 7891); // read through httpPortBeside
  static const proxyLan = PrefKey<bool>('proxyLan', false); // listen on every address in proxy mode
  static const proxyShare = PrefKey<bool>('proxyShare', false); // the proxy beside the VPN, for other devices
  static const proxyAuth = PrefKey<bool>('proxyAuth', true); // the proxy asks for a login
  static const proxyUser = PrefKey<String>('proxyUser', 'splitroute');

  /// The Swift app's data was brought over, or the person said no: the app does not ask again.
  static const legacyHandled = PrefKey<bool>('legacyHandled', false);

  /// The stage of data and time each subscription's person was last told of (see `subscriptionAlerts`), as JSON.
  static const subAlerts = PrefKey<String>('subAlerts', '{}');

  /// Up to when (ms since 1970) the blocked threats were looked at, and up to when their history was cleared (the service still has it).
  static const threatsSeen = PrefKey<int>('threatsSeen', 0);
  static const threatsCleared = PrefKey<int>('threatsCleared', 0);

  /// The servers that are not safe and that the person agreed to use all the same, with the risks they had then, as JSON.
  static const risksAgreed = PrefKey<String>('risksAgreed', '{}');

  /// The servers in use that the person was told are not safe, with the risks they had then, as JSON (see `RiskWatchNotifier`).
  static const risksTold = PrefKey<String>('risksTold', '{}');

  /// The last speed and leak test, as JSON (`SpeedRun`, `LeakState`).
  static const lastSpeedTest = PrefKey<String>('lastSpeedTest', '');
  static const lastLeakTest = PrefKey<String>('lastLeakTest', '');

  /// When a paused connection comes back (ms since 1970); 0: no pause. Android's WatchService reads it too.
  static const pausedUntil = PrefKey<int>('pausedUntil', 0);

  /// What Cloudflare last said of the WARP account (its kind, age, devices and data, nothing secret), to show until it answers again.
  static const warpInfo = PrefKey<String>('warpInfo', '');

  /// When a subscription is next due (ms since 1970): what the system's hourly look reads before it starts the app for an update.
  static const subDue = PrefKey<int>('subDue', 0);

  /// The first bucket Statistics may pull from the service: after a reset, the service's older log is not pulled back.
  static const statsFrom = PrefKey<int>('statsFrom', 0);

  /// The first usage slot to ask the service for, while it has not been told yet that what is before it was deleted; 0: it has.
  static const usageFrom = PrefKey<int>('usageFrom', 0);
}

/// The app's language for the [K.locale] preference: before one is chosen, the system's when the app has it, else English.
String languageOf(String pref) => pref != 'system' ? pref : (PlatformDispatcher.instance.locale.languageCode == 'fa' ? 'fa' : 'en');

/// A language's name in that language (the app's two: en, fa).
String languageName(String code) => NaturalLanguage.fromCodeShort(code).namesNative.first;

/// The [K.locale] preference as a locale.
Locale localeOf(String pref) => Locale(languageOf(pref));
