import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/dialogs.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';

/// The connection switch, with the usual question before it goes off (Home, Servers).
Future<void> toggleConnection(BuildContext context, WidgetRef ref) async {
  final phase = ref.read(connectionProvider).phase;
  final l = AppL10n.of(context);
  if (phase == Phase.off && ref.read(serversProvider).selected == null) {
    final r = await showConfirm(context, title: l.noServerTitle, message: l.noServerMsg, confirmLabel: l.goToServers);
    if (r.ok) ref.read(navProvider.notifier).go(Destination.servers);
    return;
  }
  if ((phase == Phase.on || phase == Phase.connecting) && ref.read(prefsProvider).get(K.confirmDisconnect)) {
    final r = await showConfirm(context, title: l.confirmDisconnectTitle, message: l.confirmDisconnectMsg, confirmLabel: l.disconnect, offerDontAsk: true);
    if (!r.ok || !context.mounted) return;
    if (r.dontAskAgain) ref.read(prefsProvider.notifier).set(K.confirmDisconnect, false);
  }
  ref.read(connectionProvider.notifier).toggle();
}

/// Auto Select on or off. Turning it on with the connection off connects, like the macOS app.
void setAutoSelect(WidgetRef ref, bool on) {
  ref.read(prefsProvider.notifier).set(K.smartSelect, on);
  if (on && ref.read(connectionProvider).phase == Phase.off) ref.read(connectionProvider.notifier).toggle();
}
