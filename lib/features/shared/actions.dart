import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart' show SprButton;
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart' show SprFormRow, SprSection;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/pause.dart';
import '../../state/prefs.dart';
import '../../state/services.dart' show killAlwaysProvider;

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
  var pause = Duration.zero;
  if (stopping) {
    final blocks = ref.read(killAlwaysProvider);
    if (phase == Phase.on) {
      final choice = await showAppDialog<Duration>(context, (_) => StopDialog(blocks: blocks));
      if (choice == null) return;
      pause = choice;
    } else if (!(await showConfirm(context, title: l.confirmDisconnectTitle, message: blocks ? l.stopBlockedMsg : l.confirmDisconnectMsg, confirmLabel: l.disconnect)).ok) {
      return;
    }
    if (!context.mounted) return;
  }
  // The connection may have changed while the question was open: only a stop that is still one goes on (a toggle on an "off" one
  // would turn the connection back on).
  if (stopping) {
    final now = ref.read(connectionProvider).phase;
    if (now != Phase.on && now != Phase.connecting) return;
  }
  if (pause > Duration.zero) return ref.read(pauseProvider.notifier).pause(pause);
  ref.read(connectionProvider.notifier).toggle();
}

/// What a stop is: a pause of some length, or, last, the end of the connection ([Duration.zero]).
class StopDialog extends StatelessWidget {
  const StopDialog({super.key, required this.blocks});

  /// The kill switch holds with the VPN off too: there is no internet meanwhile, which is said.
  final bool blocks;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    return SprDialog(
      title: l.stopTitle,
      width: 400,
      actions: [SprButton(l.cancel, onPressed: () => Navigator.pop(context))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(blocks ? l.stopBlockedMsg : l.stopMsg, style: AppText.secondary.copyWith(color: c.inkSecondary)),
          const SizedBox(height: 14),
          SprSection(gap: 0, boxed: false, children: [
            for (final m in pauseChoices)
              SprFormRow(
                // The clock's hand is where that many minutes end.
                icon: Icon(switch (m) { 5 => LucideIcons.clock1, 15 => LucideIcons.clock3, 30 => LucideIcons.clock6, _ => LucideIcons.clock12 }, size: 17, color: c.inkSecondary),
                title: l.pauseFor(m == 60 ? l.hour1 : l.minutesN(m)),
                onTap: () => Navigator.pop(context, Duration(minutes: m)),
              ),
            SprFormRow(icon: Icon(LucideIcons.power, size: 17, color: c.danger), title: l.disconnect, onTap: () => Navigator.pop(context, Duration.zero)),
          ]),
        ],
      ),
    );
  }
}

/// Turns the kill switch on or off. Turning it off always asks.
Future<void> setKillSwitch(BuildContext context, WidgetRef ref, bool v) async {
  if (!v) {
    final l = AppL10n.of(context);
    final r = await showConfirm(
      context,
      title: l.confirmKillSwitchTitle,
      message: ref.read(killAlwaysProvider) ? l.confirmKillSwitchAlwaysMsg : l.confirmKillSwitchMsg,
      confirmLabel: l.turnOff,
      destructive: true,
    );
    if (!r.ok) return;
  }
  await ref.read(prefsProvider.notifier).set(K.killSwitch, v);
}

/// Between the VPN (the tun) and the local proxy in its place. The kill switch guards only the first, so leaving it while it holds is asked.
Future<void> setProxyMode(BuildContext context, WidgetRef ref, bool proxy) async {
  final p = ref.read(prefsProvider);
  if (proxy == p.get(D.proxyMode)) return;
  if (proxy && p.get(K.killSwitch) && (p.get(D.vpnOn) || ref.read(killAlwaysProvider))) {
    final l = AppL10n.of(context);
    final r = await showConfirm(context, title: l.modeKillTitle, message: l.modeKillMsg, confirmLabel: l.modeKillConfirm, destructive: true);
    if (!r.ok) return;
  }
  await ref.read(prefsProvider.notifier).set(D.proxyMode, proxy);
}
