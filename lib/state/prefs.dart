import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// UI preferences, stored with shared_preferences. Like the macOS app's `Prefs`, none of them is engine state.
class PrefKey<T> {
  const PrefKey(this.name, this.def);
  final String name;
  final T def;
}

abstract final class K {
  static const theme = PrefKey<String>('theme', 'system'); // system | light | dark
  static const locale = PrefKey<String>('locale', 'system'); // system | en | fa
  static const speedUnit = PrefKey<String>('speedUnit', 'bits'); // bits | bytes
  static const smartSelect = PrefKey<bool>('smartSelect', false);
  static const smartScope = PrefKey<String>('smartScope', 'all'); // all | group | list:<id>
  static const smartLists = PrefKey<String>('smartLists', ''); // the custom lists (domain/smart_lists.dart), JSON
  static const smartTolerance = PrefKey<int>('smartTolerance', 100);
  static const smartInterval = PrefKey<int>('smartInterval', 30); // minutes between full checks; 0 never
  static const smartHealth = PrefKey<int>('smartHealth', 30); // seconds between requests through the active server; 0 never
  static const smartAfterTest = PrefKey<bool>('smartAfterTest', true);
  static const smartOnNetwork = PrefKey<bool>('smartOnNetwork', true);
  static const showDisconnectMessage = PrefKey<bool>('showDisconnectMessage', false);
  static const tlsFragment = PrefKey<bool>('tlsFragment', false);
  static const tlsRecordFragment = PrefKey<bool>('tlsRecordFragment', false);
  static const killSwitch = PrefKey<bool>('killSwitch', false);
  static const killSwitchLan = PrefKey<bool>('killSwitchLan', true);
  static const alwaysOn = PrefKey<bool>('alwaysOn', false);
  static const disconnectOnSleep = PrefKey<bool>('disconnectOnSleep', false);
  static const launchAtLogin = PrefKey<bool>('launchAtLogin', false);
  static const sortByPing = PrefKey<bool>('sortByPing', true);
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
  static const blockIpv6 = PrefKey<bool>('blockIpv6', true);
  static const blockStun = PrefKey<bool>('blockStun', false);
  static const blockQuic = PrefKey<bool>('blockQuic', false);
  static const bootstrap = PrefKey<String>('bootstrap', 'auto');
  static const tlsFingerprint = PrefKey<String>('tlsFingerprint', '');
  static const dnsType = PrefKey<String>('dnsType', 'udp');
  static const dnsServer = PrefKey<String>('dnsServer', '');
  static const fakeIp = PrefKey<bool>('fakeIp', false); // answer names that go through a tunnel with fake addresses
  static const fakeIpRange = PrefKey<String>('fakeIpRange', ''); // '' is the default range
  static const preferServerDns = PrefKey<bool>('preferServerDns', true); // OpenVPN: ask the resolvers the server pushes
  static const tunMtu = PrefKey<int>('tunMtu', 0);
  static const testMethod = PrefKey<String>('testMethod', 'connect'); // connect | tcp | icmp
  static const testTimeout = PrefKey<int>('testTimeout', 5);
  static const testUrl = PrefKey<String>('testUrl', 'https://www.gstatic.com/generate_204');
  static const testCustomUrl = PrefKey<String>('testCustomUrl', ''); // the address behind the "Custom" choice
  static const autoUpdateCheck = PrefKey<bool>('autoUpdateCheck', true);
  static const autoUpdateDownload = PrefKey<bool>('autoUpdateDownload', true);
  static const statsRange = PrefKey<String>('statsRange', 'today');
  static const collapsed = PrefKey<String>('collapsed', ''); // comma separated group ids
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

/// What the user wants the service to run. These are the app's own state (not engine state): the snapshot is built from them.
/// Ready-made test addresses; the field stays editable (the same list as the macOS app).
const testUrlPresets = <(String, String)>[
  ('Google', 'https://www.gstatic.com/generate_204'),
  ('Cloudflare', 'https://cp.cloudflare.com/generate_204'),
  ('Apple', 'https://captive.apple.com/hotspot-detect.html'),
  ('Google (www)', 'https://www.google.com/generate_204'),
  ('Ubuntu', 'https://connectivity-check.ubuntu.com/'),
  ('Fedora', 'https://fedoraproject.org/static/hotspot.txt'),
  ('GNOME', 'https://nmcheck.gnome.org/check_network_status.txt'),
];

abstract final class D {
  static const vpnOn = PrefKey<bool>('vpnOn', false);
  static const selectedServer = PrefKey<String>('selectedServer', '');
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
