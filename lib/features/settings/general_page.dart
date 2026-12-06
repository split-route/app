import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../link/daemon_link.dart' show LinkState;
import '../../state/native_events.dart' show launchAtLoginProvider;
import '../../domain/sync.dart' show SyncState;
import '../../state/services.dart';

import '../../core/widgets/basics.dart' show AppButton;
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../state/prefs.dart';
import '../../link/service_installer.dart' show ServiceInstaller;

/// The row's text: what it does, and what the service says about it (armed, or why it could not change): the one safety signal.
String _killSwitchLine(AppL10n l, bool wanted, SyncState sync) {
  final ks = sync.status?.killSwitch;
  if (ks != null && ks.error.isNotEmpty) return l.killSwitchError(ks.error);
  if (ks != null && wanted) return '${l.killSwitchRowDesc} ${ks.armed ? l.killSwitchArmed : l.killSwitchNotArmed}';
  return l.killSwitchRowDesc;
}

class GeneralPage extends ConsumerWidget {
  const GeneralPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;

    String hours(int h) => h == 1 ? l.hour1 : (h < 48 ? l.hoursChoice(h) : l.daysChoice(h ~/ 24));
    String every(int minutes) => minutes == 0 ? l.never : (minutes < 60 ? l.minutesN(minutes) : l.hoursN(minutes ~/ 60));
    String health(int s) => s == 0 ? l.off : (s < 60 ? l.secondsN(s) : l.minutesN(s ~/ 60));
    String when(int ms) => ms <= 0 ? l.never : DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_Hm().format(DateTime.fromMillisecondsSinceEpoch(ms));
    // The last attempt plus the interval, or "Soon" when there was none or that time has passed.
    String next(int lastMs, int hrs) {
      final t = lastMs + hrs * 3600 * 1000;
      return lastMs > 0 && t > DateTime.now().millisecondsSinceEpoch ? when(t) : l.soon;
    }

    final sync = ref.watch(syncProvider);
    final warnings = sync.status?.warnings ?? const <String>[];
    final up = sync.link == LinkState.up;
    final c = context.c;
    return settingsPage(
      context,
      title: l.general,
      children: [
        if (!up) SettingsSection(children: [FormRow(title: l.serviceUnavailableNote, icon: Icon(LucideIcons.triangleAlert, size: 18, color: c.warning))]),
        if (isAndroid) const _BatteryWarning(),
        if (warnings.isNotEmpty)
          SettingsSection(title: l.warnings, children: [for (final w in warnings) FormRow(title: w, icon: Icon(LucideIcons.triangleAlert, size: 18, color: c.warning))]),
        SettingsSection(title: l.appearance, children: [
          FormRow(
            title: l.theme,
            trailing: SelectMenu<String>(
              options: const ['system', 'light', 'dark'],
              selected: p.get(K.theme),
              label: (v) => switch (v) { 'light' => l.themeLight, 'dark' => l.themeDark, _ => l.themeSystem },
              decorate: (v) => (icon: switch (v) { 'light' => LucideIcons.sun, 'dark' => LucideIcons.moon, _ => LucideIcons.monitor }, tone: c.inkSecondary),
              onChanged: (v) => set(K.theme, v),
            ),
          ),
          FormRow(
            title: l.speedUnit,
            trailing: SelectMenu<String>(
              options: const ['bits', 'bytes'],
              selected: p.get(K.speedUnit),
              label: (v) => v == 'bytes' ? l.unitBytes : l.unitBits,
              onChanged: (v) => set(K.speedUnit, v),
            ),
          ),
          FormRow(
            title: l.language,
            trailing: SelectMenu<String>(
              options: const ['system', 'en', 'fa'],
              selected: p.get(K.locale),
              label: (v) => switch (v) { 'en' => 'English', 'fa' => 'فارسی', _ => l.langSystem },
              onChanged: (v) => set(K.locale, v),
            ),
          ),
        ]),
        if (up) ...[
          SettingsSection(title: l.killSwitch, footer: isAndroid ? l.killSwitchNoteAndroid : l.killSwitchNote, children: [
            ToggleRow(
              title: l.killSwitchRowTitle,
              subtitle: _killSwitchLine(l, p.get(K.killSwitch), sync),
              value: p.get(K.killSwitch),
              onChanged: (v) async {
                if (!v && p.get(K.confirmKillSwitch)) {
                  final r = await showConfirm(context, title: l.confirmKillSwitchTitle, message: l.confirmKillSwitchMsg, confirmLabel: l.turnOff, destructive: true, offerDontAsk: true);
                  if (!r.ok) return;
                  if (r.dontAskAgain) set(K.confirmKillSwitch, false);
                }
                set(K.killSwitch, v);
              },
            ),
            ToggleRow(title: l.killSwitchLan, subtitle: l.killSwitchLanDesc, value: p.get(K.killSwitchLan), enabled: p.get(K.killSwitch), onChanged: (v) => set(K.killSwitchLan, v)),
            if (isAndroid) const _SystemVpnRow(),
          ]),
          // Waking, sleeping and "always on" are the desktop's: Android has its own Always-on VPN (the row above).
          if (!isAndroid)
          SettingsSection(title: l.connection, children: [
            ToggleRow(title: l.alwaysOn, subtitle: l.alwaysOnDesc, value: p.get(K.alwaysOn), onChanged: (v) => set(K.alwaysOn, v)),
            ToggleRow(
              title: l.disconnectOnSleep,
              subtitle: p.get(K.killSwitch) ? l.disconnectOnSleepDesc : null,
              value: p.get(K.disconnectOnSleep) && !p.get(K.killSwitch),
              enabled: !p.get(K.killSwitch),
              onChanged: (v) => set(K.disconnectOnSleep, v),
            ),
            ToggleRow(title: l.showDisconnectMessage, value: p.get(K.showDisconnectMessage), enabled: p.get(K.disconnectOnSleep) && !p.get(K.killSwitch), onChanged: (v) => set(K.showDisconnectMessage, v)),
          ]),
        ],
        if (!isAndroid)
        SettingsSection(title: l.startup, children: [
          ToggleRow(
            title: l.launchAtLogin,
            value: ref.watch(launchAtLoginProvider).value ?? false,
            onChanged: (v) => ref.read(launchAtLoginProvider.notifier).set(v),
          ),
        ]),
        if (up) ...[
          SettingsSection(title: l.autoSelectSection, footer: l.autoSelectNote, children: [
            FormRow(
              title: l.checkEvery,
              subtitle: l.checkEveryDesc,
              trailing: SelectMenu<int>(options: const [0, 15, 30, 60, 180, 480], selected: p.get(K.smartInterval), label: every, onChanged: (v) => set(K.smartInterval, v)),
            ),
            FormRow(
              title: l.healthTitle,
              subtitle: l.healthDesc,
              trailing: SelectMenu<int>(options: const [0, 15, 30, 60, 300], selected: p.get(K.smartHealth), label: health, onChanged: (v) => set(K.smartHealth, v)),
            ),
            FormRow(
              title: l.tolerance,
              subtitle: l.toleranceDesc,
              trailing: SelectMenu<int>(options: const [0, 25, 50, 100, 200], selected: p.get(K.smartTolerance), label: (v) => l.msN(v), onChanged: (v) => set(K.smartTolerance, v)),
            ),
            ToggleRow(title: l.networkCheckTitle, subtitle: l.networkCheckDesc, value: p.get(K.smartOnNetwork), onChanged: (v) => set(K.smartOnNetwork, v)),
            ToggleRow(title: l.afterTestTitle, subtitle: l.afterTestDesc, value: p.get(K.smartAfterTest), onChanged: (v) => set(K.smartAfterTest, v)),
          ]),
          SettingsSection(title: l.servers, children: [
            ToggleRow(title: l.sortByPing, value: p.get(K.sortByPing), onChanged: (v) => set(K.sortByPing, v)),
          ]),
        ],
        SettingsSection(title: l.subUpdates, children: [
          ToggleRow(title: l.updateAuto, value: p.get(K.subAutoUpdate), onChanged: (v) => set(K.subAutoUpdate, v)),
          FormRow(
            title: l.updateEvery,
            trailing: SelectMenu<int>(
              options: const [1, 3, 6, 12, 24, 48, 168],
              selected: p.get(K.subInterval),
              enabled: p.get(K.subAutoUpdate),
              label: hours,
              onChanged: (v) => set(K.subInterval, v),
            ),
          ),
          ToggleRow(title: l.updateOnOpen, value: p.get(K.subOnOpen), onChanged: (v) => set(K.subOnOpen, v)),
          FormRow(title: l.lastAttempt, trailing: Text(when(p.get(K.subLast)), style: AppText.body.copyWith(color: c.inkSecondary))),
          FormRow(title: l.nextAttempt, trailing: Text(p.get(K.subAutoUpdate) ? next(p.get(K.subLast), p.get(K.subInterval)) : l.off, style: AppText.body.copyWith(color: c.inkSecondary))),
        ]),
        SettingsSection(title: l.ruleUpdates, children: [
          ToggleRow(title: l.updateAuto, value: p.get(K.ruleAutoUpdate), onChanged: (v) => set(K.ruleAutoUpdate, v)),
          FormRow(
            title: l.updateEvery,
            trailing: SelectMenu<int>(
              options: const [6, 12, 24, 48, 168],
              selected: p.get(K.ruleInterval),
              enabled: p.get(K.ruleAutoUpdate),
              label: hours,
              onChanged: (v) => set(K.ruleInterval, v),
            ),
          ),
          ToggleRow(title: l.updateOnOpen, value: p.get(K.ruleOnOpen), onChanged: (v) => set(K.ruleOnOpen, v)),
          FormRow(title: l.lastAttempt, trailing: Text(when(p.get(K.ruleLast)), style: AppText.body.copyWith(color: c.inkSecondary))),
          FormRow(title: l.nextAttempt, trailing: Text(p.get(K.ruleAutoUpdate) ? next(p.get(K.ruleLast), p.get(K.ruleInterval)) : l.off, style: AppText.body.copyWith(color: c.inkSecondary))),
        ]),
        SettingsSection(title: l.confirmations, children: [
          ToggleRow(title: l.confirmDisconnectRow, value: p.get(K.confirmDisconnect), onChanged: (v) => set(K.confirmDisconnect, v)),
          ToggleRow(title: l.confirmProfileRow, value: p.get(K.confirmProfile), onChanged: (v) => set(K.confirmProfile, v)),
          ToggleRow(title: l.confirmKillSwitchRow, value: p.get(K.confirmKillSwitch), onChanged: (v) => set(K.confirmKillSwitch, v)),
          if (!isAndroid)
          FormRow(
            title: l.quitAction,
            trailing: SelectMenu<String>(
              options: const ['ask', 'disconnect', 'keep'],
              selected: p.get(K.quitAction),
              label: (v) => switch (v) { 'keep' => l.quitKeep, 'disconnect' => l.quitDisconnect, _ => l.quitAsk },
              onChanged: (v) => set(K.quitAction, v),
            ),
          ),
        ]),
      ],
    );
  }
}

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
    return FormRow(
      title: l.systemVpnTitle,
      subtitle: desc,
      trailing: AppButton(l.openSettings, compact: true, onPressed: ServiceInstaller.openSystemVpnSettings),
    );
  }
}

/// Android: a warning at the top of Settings while the system may end the app in the background (battery optimization on). It goes
/// when the person has changed it, read again when they come back from the system's list.
class _BatteryWarning extends StatefulWidget {
  const _BatteryWarning();

  @override
  State<_BatteryWarning> createState() => _BatteryWarningState();
}

class _BatteryWarningState extends State<_BatteryWarning> with WidgetsBindingObserver {
  bool _restricted = false;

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
    // Unknown (null) is not a warning: nothing is claimed that was not read.
    final ok = await ServiceInstaller.batteryUnrestricted();
    if (mounted) setState(() => _restricted = ok == false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_restricted) return const SizedBox.shrink();
    final l = AppL10n.of(context);
    return SettingsSection(children: [
      FormRow(
        title: l.batteryWarnTitle,
        subtitle: l.batteryWarnDesc,
        icon: Icon(LucideIcons.batteryWarning, size: 18, color: context.c.warning),
        trailing: AppButton(l.openSettings, compact: true, onPressed: ServiceInstaller.openBatterySettings),
      ),
    ]);
  }
}
