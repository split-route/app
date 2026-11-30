import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import 'settings_tabs.dart';
import '../../state/prefs.dart';

class GeneralPage extends ConsumerWidget {
  const GeneralPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;

    String hours(int h) => l.hoursN(h);
    return PageScaffold(
      title: l.general,
      children: [
        const SettingsTabs(),
        SettingsSection(title: l.appearance, children: [
          FormRow(
            title: l.theme,
            trailing: SelectMenu<String>(
              options: const ['system', 'light', 'dark'],
              selected: p.get(K.theme),
              label: (v) => switch (v) { 'light' => l.themeLight, 'dark' => l.themeDark, _ => l.themeSystem },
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
        SettingsSection(title: l.killSwitch, children: [
          ToggleRow(
            title: l.killSwitch,
            subtitle: l.killSwitchDesc,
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
          ToggleRow(title: l.killSwitchLan, value: p.get(K.killSwitchLan), enabled: p.get(K.killSwitch), onChanged: (v) => set(K.killSwitchLan, v)),
        ]),
        SettingsSection(title: l.connection, children: [
          ToggleRow(title: l.alwaysOn, subtitle: l.alwaysOnDesc, value: p.get(K.alwaysOn), onChanged: (v) => set(K.alwaysOn, v)),
          ToggleRow(
            title: l.disconnectOnSleep,
            subtitle: p.get(K.killSwitch) ? l.disconnectOnSleepDesc : null,
            value: p.get(K.disconnectOnSleep) && !p.get(K.killSwitch),
            enabled: !p.get(K.killSwitch),
            onChanged: (v) => set(K.disconnectOnSleep, v),
          ),
        ]),
        SettingsSection(title: l.startup, children: [
          ToggleRow(title: l.launchAtLogin, value: p.get(K.launchAtLogin), onChanged: (v) => set(K.launchAtLogin, v)),
        ]),
        SettingsSection(title: l.autoSelectSection, footer: l.autoSelectNote, children: [
          FormRow(
            title: l.tolerance,
            trailing: SelectMenu<int>(
              options: const [50, 100, 200, 300, 500],
              selected: p.get(K.smartTolerance),
              label: (v) => l.msN(v),
              onChanged: (v) => set(K.smartTolerance, v),
            ),
          ),
          FormRow(
            title: l.checkEvery,
            trailing: SelectMenu<int>(
              options: const [0, 5, 15, 30, 60, 180],
              selected: p.get(K.smartInterval),
              label: (v) => v == 0 ? l.never : l.minutesN(v),
              onChanged: (v) => set(K.smartInterval, v),
            ),
          ),
        ]),
        SettingsSection(title: l.servers, children: [
          ToggleRow(title: l.sortByPing, subtitle: l.sortByPingDesc, value: p.get(K.sortByPing), onChanged: (v) => set(K.sortByPing, v)),
        ]),
        SettingsSection(title: l.subUpdates, children: [
          ToggleRow(title: l.updateAuto, value: p.get(K.subAutoUpdate), onChanged: (v) => set(K.subAutoUpdate, v)),
          FormRow(
            title: l.updateEvery,
            trailing: SelectMenu<int>(
              options: const [1, 6, 12, 24, 72],
              selected: p.get(K.subInterval),
              enabled: p.get(K.subAutoUpdate),
              label: hours,
              onChanged: (v) => set(K.subInterval, v),
            ),
          ),
          ToggleRow(title: l.updateOnOpen, value: p.get(K.subOnOpen), onChanged: (v) => set(K.subOnOpen, v)),
        ]),
        SettingsSection(title: l.ruleUpdates, children: [
          ToggleRow(title: l.updateAuto, value: p.get(K.ruleAutoUpdate), onChanged: (v) => set(K.ruleAutoUpdate, v)),
          FormRow(
            title: l.updateEvery,
            trailing: SelectMenu<int>(
              options: const [6, 12, 24, 72, 168],
              selected: p.get(K.ruleInterval),
              enabled: p.get(K.ruleAutoUpdate),
              label: hours,
              onChanged: (v) => set(K.ruleInterval, v),
            ),
          ),
        ]),
        SettingsSection(title: l.confirmations, children: [
          ToggleRow(title: l.confirmDisconnectRow, value: p.get(K.confirmDisconnect), onChanged: (v) => set(K.confirmDisconnect, v)),
          ToggleRow(title: l.confirmKillSwitchRow, value: p.get(K.confirmKillSwitch), onChanged: (v) => set(K.confirmKillSwitch, v)),
          ToggleRow(title: l.confirmRoutingRow, value: p.get(K.confirmRoutingOff), onChanged: (v) => set(K.confirmRoutingOff, v)),
          ToggleRow(title: l.confirmProfileRow, value: p.get(K.confirmProfile), onChanged: (v) => set(K.confirmProfile, v)),
          FormRow(
            title: l.quitAction,
            trailing: SelectMenu<String>(
              options: const ['ask', 'keep', 'disconnect'],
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
