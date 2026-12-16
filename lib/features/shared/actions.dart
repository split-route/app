import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/dialogs.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';

/// The question before a stop while the kill switch is on: stopping also lifts the kill switch's block until the next connection. It
/// is not a preference: unlike "Before disconnecting", no setting skips it, because it says something the person may not expect.
Future<bool> confirmKillSwitchStop(BuildContext context) async {
  final l = AppL10n.of(context);
  final r = await showConfirm(context, title: l.killSwitchStopTitle, message: l.killSwitchStopMsg, confirmLabel: l.disconnect, destructive: true);
  return r.ok;
}

/// The connection switch, with the usual question before it goes off (Home, Servers).
Future<void> toggleConnection(BuildContext context, WidgetRef ref) async {
  final phase = ref.read(connectionProvider).phase;
  final l = AppL10n.of(context);
  if (phase == Phase.off && ref.read(serversProvider).selected == null) {
    final r = await showConfirm(context, title: l.noServerTitle, message: l.noServerMsg, confirmLabel: l.goToServers);
    if (r.ok) ref.read(navProvider.notifier).go(Destination.servers);
    return;
  }
  final stopping = phase == Phase.on || phase == Phase.connecting;
  if (stopping && ref.read(prefsProvider).get(K.killSwitch) && !ref.read(prefsProvider).get(D.proxyMode)) {
    // This question says more than the usual one, so it replaces it: one question, never two.
    if (!await confirmKillSwitchStop(context)) return;
  } else if (stopping && ref.read(prefsProvider).get(K.confirmDisconnect)) {
    final r = await showConfirm(context, title: l.confirmDisconnectTitle, message: l.confirmDisconnectMsg, confirmLabel: l.disconnect, offerDontAsk: true);
    if (!r.ok || !context.mounted) return;
    if (r.dontAskAgain) await ref.read(prefsProvider.notifier).set(K.confirmDisconnect, false);
  }
  // The connection may have changed while the question was open: only a stop that is still one goes on (a toggle on an "off" one
  // would turn the connection back on).
  if (stopping) {
    final now = ref.read(connectionProvider).phase;
    if (now != Phase.on && now != Phase.connecting) return;
  }
  ref.read(connectionProvider.notifier).toggle();
}

/// Turns the kill switch on or off. Turning it off first asks (unless the person said not to), as the setting does.
Future<void> setKillSwitch(BuildContext context, WidgetRef ref, bool v) async {
  final p = ref.read(prefsProvider);
  final prefs = ref.read(prefsProvider.notifier);
  if (!v && p.get(K.confirmKillSwitch)) {
    final l = AppL10n.of(context);
    final r = await showConfirm(context, title: l.confirmKillSwitchTitle, message: l.confirmKillSwitchMsg, confirmLabel: l.turnOff, destructive: true, offerDontAsk: true);
    if (!r.ok) return;
    if (r.dontAskAgain) await prefs.set(K.confirmKillSwitch, false);
  }
  await prefs.set(K.killSwitch, v);
}
