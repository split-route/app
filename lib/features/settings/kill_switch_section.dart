import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/widgets/basics.dart' show SprButton, SprSize;
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/sync.dart' show SyncState;
import '../../l10n/app_localizations.dart';
import '../../link/service_installer.dart' show ServiceInstaller;
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../shared/actions.dart' show setKillSwitch;

/// The row's text: what it does while off, else what the service says of it (in force, or why it could not change): the one safety signal.
String _killSwitchLine(AppL10n l, bool wanted, SyncState sync) {
  final ks = sync.status?.killSwitch;
  if (ks != null && ks.error.isNotEmpty) return l.killSwitchError(ks.error);
  if (ks != null && wanted) return ks.armed ? l.killSwitchArmed : l.killSwitchNotArmed;
  return l.killSwitchRowDesc;
}

/// The kill switch: whether, when, and what stays reachable. In Settings, and in the dialog of Home's tile ([inDialog]).
class KillSwitchSection extends ConsumerWidget {
  const KillSwitchSection({super.key, this.inDialog = false});
  final bool inDialog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    final on = p.get(K.killSwitch);
    return SprSection(
      title: inDialog ? null : l.killSwitch,
      gap: inDialog ? 0 : 20,
      boxed: !inDialog,
      children: [
        SprToggleRow(
          title: l.killSwitchRowTitle,
          subtitle: p.get(D.proxyMode) ? l.killSwitchProxyNote : _killSwitchLine(l, on, ref.watch(syncProvider)),
          value: on,
          onChanged: (v) => setKillSwitch(context, ref, v),
        ),
        if (ref.watch(killAlwaysOfferedProvider))
          SprFormRow(
            title: l.killSwitchWhen,
            subtitle: p.get(K.killSwitchAlways) ? l.killSwitchAlwaysDesc : l.killSwitchDropsDesc,
            beside: true,
            trailing: SprSelect<bool>(
              options: const [false, true],
              selected: p.get(K.killSwitchAlways),
              label: (v) => v ? l.killSwitchAlways : l.killSwitchDrops,
              subtitleOf: (v) => v ? l.killSwitchAlwaysDesc : l.killSwitchDropsDesc,
              menuWidth: 300,
              enabled: on,
              onChanged: (v) => set(K.killSwitchAlways, v),
            ),
          ),
        SprToggleRow(title: l.killSwitchLan, subtitle: l.killSwitchLanDesc, value: p.get(K.killSwitchLan), enabled: on, onChanged: (v) => set(K.killSwitchLan, v)),
        if (isAndroid) const _SystemVpnRow(),
      ],
    );
  }
}

/// Home's tile opens the settings of the kill switch over the page.
void showKillSwitch(BuildContext context) => showAppDialog<void>(
      context,
      (ctx) => SprDialog(
        title: AppL10n.of(ctx).killSwitch,
        width: 480,
        actions: [SprButton(AppL10n.of(ctx).close, onPressed: () => Navigator.pop(ctx))],
        child: const KillSwitchSection(inDialog: true),
      ),
    );

/// Android: the system's own VPN switches. The app's kill switch holds a block while the app reconnects; only the system's "Block
/// connections without VPN" keeps blocking if Android ends the app, and only the person can turn it on, here. Read again when the
/// person comes back from the system's screen.
class _SystemVpnRow extends StatefulWidget {
  const _SystemVpnRow();

  @override
  State<_SystemVpnRow> createState() => _SystemVpnRowState();
}

class _SystemVpnRowState extends State<_SystemVpnRow> with WidgetsBindingObserver {
  ({bool alwaysOn, bool lockdown})? _state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _read();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _read();
  }

  Future<void> _read() async {
    final s = await ServiceInstaller.systemVpnState();
    if (mounted) setState(() => _state = s);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final s = _state;
    final desc = s == null || !s.alwaysOn ? l.systemVpnDescOff : (s.lockdown ? l.systemVpnDescOn : l.systemVpnDescAlwaysOnly);
    return SprFormRow(
      title: l.systemVpnTitle,
      subtitle: desc,
      beside: true,
      trailing: SprButton(l.openSettings, size: SprSize.small, onPressed: ServiceInstaller.openSystemVpnSettings),
    );
  }
}
