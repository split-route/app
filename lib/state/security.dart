import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart' show isAndroid;
import '../domain/builtin_rules.dart' show BuiltinRule;
import '../link/daemon_link.dart' show LinkState;
import '../link/service_installer.dart' show ServiceInstaller;
import '../store/database.dart' show Rule;
import 'prefs.dart';
import 'server_risk.dart';
import 'service_install.dart' show serviceOutdatedProvider;
import 'services.dart';
import 'threats.dart' show threatRuleProvider, threatsBlockedProvider;
import 'updates.dart';

/// What the security check looks at, the most serious first. The last ones are advice: with them off nothing is wrong, but it could be safer.
enum SecurityCheck {
  servers,
  subscriptions,
  proxy,
  service,
  app,
  killSwitch(advice: true),
  systemBlock(advice: true),
  threats(advice: true),
  ipv6(advice: true),
  stun(advice: true);

  const SecurityCheck({this.advice = false});
  final bool advice;
}

/// [count] is how many are not in order: 0 is good, anything that is on or off counts one, and null is not needed as the app is set up now.
typedef SecurityResult = ({SecurityCheck check, int? count});

extension SecurityResultState on SecurityResult {
  bool get isOpen => (count ?? 0) > 0;
}

/// Android's own switches for this VPN, read again when the person comes back from the system's screen.
final systemVpnProvider = FutureProvider.autoDispose<({bool alwaysOn, bool lockdown})?>((ref) {
  if (!isAndroid) return null;
  final life = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(life.dispose);
  return ServiceInstaller.systemVpnState();
});

/// The rule that refuses IPv6, of the profile in use.
final ipv6RuleProvider = Provider<Rule?>((ref) => (ref.watch(ruleRowsProvider).value ?? const <Rule>[]).where((r) => r.builtin == BuiltinRule.ipv6.name).firstOrNull);

/// Everything that applies to this device and could be looked at (nothing is in order unseen), in the order of [SecurityCheck].
final securityProvider = Provider.autoDispose<List<SecurityResult>>((ref) {
  final p = ref.watch(prefsProvider.select((p) => (
    proxy: p.get(D.proxyMode),
    lan: p.get(p.get(D.proxyMode) ? D.proxyLan : D.proxyShare),
    login: p.get(D.proxyAuth),
    kill: p.get(K.killSwitch),
    stun: p.get(K.blockStun),
  )));
  final system = ref.watch(systemVpnProvider).value;
  final ipv6 = ref.watch(ipv6RuleProvider);
  final link = ref.watch(syncProvider.select((s) => s.link));
  final update = ref.watch(updateProvider);
  int off(bool on) => on ? 0 : 1;
  return [
    (check: SecurityCheck.servers, count: ref.watch(serverRisksProvider).length),
    (check: SecurityCheck.subscriptions, count: ref.watch(plainSubscriptionsProvider).length),
    (check: SecurityCheck.proxy, count: p.lan ? off(p.login) : null),
    if (!isAndroid && (link == LinkState.up || link == LinkState.tooOld)) (check: SecurityCheck.service, count: off(!ref.watch(serviceOutdatedProvider))),
    if (update.info != null || update.checked) (check: SecurityCheck.app, count: off(update.info == null)),
    // These guard the tunnel, which the local proxy has none of.
    (check: SecurityCheck.killSwitch, count: p.proxy ? null : off(p.kill)),
    if (system != null) (check: SecurityCheck.systemBlock, count: p.proxy ? null : off(system.lockdown)),
    if (ipv6 != null) (check: SecurityCheck.ipv6, count: p.proxy ? null : off(ipv6.enabled)),
    // On, but with no lists yet, it blocks nothing.
    if (ref.watch(threatRuleProvider) != null) (check: SecurityCheck.threats, count: off(ref.watch(threatsBlockedProvider))),
    (check: SecurityCheck.stun, count: off(p.stun)),
  ]..sort((a, b) => a.check.index - b.check.index);
});
