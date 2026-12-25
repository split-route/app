import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart' show setTheme;
import '../../core/platform.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart' show SprButton, SprRoundButton;
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../link/daemon_link.dart' show LinkState;
import '../../link/service_installer.dart' show ServiceInstaller;
import '../../link/service_installer.dart';
import '../../state/automation.dart' show updateTimesProvider;
import '../../state/native_events.dart' show launchAtLoginProvider;
import '../../state/prefs.dart';
import '../../state/services.dart';
import 'auto_connect_section.dart';
import 'backup_section.dart';
import 'hotkeys_section.dart';
import 'kill_switch_section.dart';

class GeneralPage extends ConsumerWidget {
  const GeneralPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;

    String hours(int h) => h == 1 ? l.hour1 : (h < 48 ? l.hoursChoice(h) : l.daysChoice(h ~/ 24));
    String when(DateTime? t) => t == null ? l.never : DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_Hm().format(t);
    // The next one of [times], "Soon" when that time has come (a failed one is tried again shortly).
    String next(DateTime? t, bool auto) => !auto ? l.off : (t != null && !t.isAfter(DateTime.now()) ? l.soon : when(t));
    final times = ref.watch(updateTimesProvider).value;

    final sync = ref.watch(syncProvider);
    final warnings = sync.status?.warnings ?? const <String>[];
    final up = sync.link == LinkState.up;
    final c = context.c;

    // The test address: a preset, or a custom one that is shown and edited beside the menu.
    final testUrl = p.get(K.testUrl);
    final preset = testUrlPresets.where((e) => e.$2 == testUrl).map((e) => e.$1).firstOrNull;
    final urlChoice = preset ?? l.testUrlCustom;
    String? checkUrl(String v) {
      final u = Uri.tryParse(v.trim());
      return u != null && (u.scheme == 'http' || u.scheme == 'https') && u.host.isNotEmpty && u.userInfo.isEmpty && v.trim().length <= 2048 ? null : l.testUrlError;
    }

    Future<void> editUrl() async {
      final v = await showValueDialog(context, title: l.testUrl, hint: 'http://example.com/generate_204', note: l.testUrlNote, current: preset == null ? testUrl : p.get(K.testCustomUrl), mono: true, check: checkUrl);
      if (v != null) {
        await set(K.testCustomUrl, v);
        await set(K.testUrl, v);
      }
    }

    return settingsPage(
      context,
      title: l.general,
      children: [
        if (!up) SprSection(children: [SprFormRow(title: l.serviceUnavailableNote, icon: Icon(LucideIcons.triangleAlert, size: 18, color: c.warning))]),
        if (isAndroid) const _BatteryWarning(),
        if (warnings.isNotEmpty)
          SprSection(title: l.warnings, children: [for (final w in warnings) SprFormRow(title: w, icon: Icon(LucideIcons.triangleAlert, size: 18, color: c.warning))]),
        SprSection(title: l.appearance, children: [
          SprFormRow(
            title: l.theme,
            // Beside the title on every layout: three icons on a phone, icons and names on a wider screen. The reveal starts at the control.
            beside: true,
            trailing: Builder(builder: (select) => SprSegmentTabs<String>(
              options: const ['system', 'light', 'dark'],
              selected: p.get(K.theme),
              label: (v) => switch (v) { 'light' => l.themeLight, 'dark' => l.themeDark, _ => l.themeSystem },
              iconOf: (v) => switch (v) { 'light' => LucideIcons.sun, 'dark' => LucideIcons.moon, _ => LucideIcons.sunMoon },
              iconsOnly: context.isCompact,
              onChanged: (v) => setTheme(select, ref, v),
            )),
          ),
          SprFormRow(
            title: l.speedUnit,
            trailing: SprSelect<String>(
              options: const ['bits', 'bytes'],
              selected: p.get(K.speedUnit),
              label: (v) => v == 'bytes' ? l.unitBytes : l.unitBits,
              onChanged: (v) => set(K.speedUnit, v),
            ),
          ),
          SprFormRow(
            title: l.language,
            trailing: SprSelect<String>(
              options: const ['en', 'fa'],
              selected: languageOf(p.get(K.locale)),
              label: languageName,
              onChanged: (v) => set(K.locale, v),
            ),
          ),
        ]),
        if (isMacOS) const HotkeysSection(),
        if (up) ...[
          const KillSwitchSection(),
          if (isMacOS || isAndroid) const AutoConnectSection(),
          SprSection(title: l.connection, children: [
            // Waking, sleeping and "always on" are the desktop's: Android has its own Always-on VPN (the row above).
            if (!isAndroid) ...[
            SprToggleRow(title: l.alwaysOn, subtitle: l.alwaysOnDesc, value: p.get(K.alwaysOn), onChanged: (v) => set(K.alwaysOn, v)),
            SprToggleRow(
              title: l.disconnectOnSleep,
              subtitle: p.get(K.killSwitch) ? l.disconnectOnSleepDesc : null,
              value: p.get(K.disconnectOnSleep) && !p.get(K.killSwitch),
              enabled: !p.get(K.killSwitch),
              onChanged: (v) => set(K.disconnectOnSleep, v),
            ),
            SprToggleRow(title: l.showDisconnectMessage, value: p.get(K.showDisconnectMessage), enabled: p.get(K.disconnectOnSleep) && !p.get(K.killSwitch), onChanged: (v) => set(K.showDisconnectMessage, v)),
            ],
            SprFormRow(
              title: l.testUrl,
              subtitle: testUrl,
              subtitleLines: 2,
              beside: true,
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                SprSelect<String>(
                  options: [for (final e in testUrlPresets) e.$1, l.testUrlCustom],
                  selected: urlChoice,
                  label: (v) => v,
                  subtitleOf: (v) => testUrlPresets.where((e) => e.$1 == v).map((e) => e.$2).firstOrNull,
                  onChanged: (v) {
                    final hit = testUrlPresets.where((e) => e.$1 == v).firstOrNull;
                    hit != null ? set(K.testUrl, hit.$2) : editUrl();
                  },
                ),
                if (preset == null) ...[
                  const SizedBox(width: 8),
                  SprRoundButton(icon: LucideIcons.pencil, size: 28, tooltip: l.testUrlEdit, onPressed: editUrl),
                ],
              ]),
            ),
          ]),
        ],
        if (!isAndroid)
        SprSection(title: l.startup, children: [
          SprToggleRow(
            title: l.launchAtLogin,
            value: ref.watch(launchAtLoginProvider).value ?? false,
            onChanged: (v) => ref.read(launchAtLoginProvider.notifier).set(v),
          ),
        ]),
        SprSection(title: l.subUpdates, children: [
          SprToggleRow(title: l.updateAuto, subtitle: isAndroid || isMacOS ? l.updateClosed : null, value: p.get(K.subAutoUpdate), onChanged: (v) => set(K.subAutoUpdate, v)),
          SprFormRow(
            title: l.updateEvery,
            trailing: SprSelect<int>(
              options: const [1, 3, 6, 12, 24, 48, 168],
              selected: p.get(K.subInterval),
              enabled: p.get(K.subAutoUpdate),
              label: hours,
              onChanged: (v) => set(K.subInterval, v),
            ),
          ),
          SprToggleRow(title: l.updateOnOpen, value: p.get(K.subOnOpen), onChanged: (v) => set(K.subOnOpen, v)),
          SprFormRow(title: l.lastAttempt, beside: true, trailing: Text(times == null ? '' : when(times.subs.last), style: AppText.body.copyWith(color: c.inkSecondary))),
          SprFormRow(title: l.nextAttempt, beside: true, trailing: Text(times == null ? '' : next(times.subs.next, p.get(K.subAutoUpdate)), style: AppText.body.copyWith(color: c.inkSecondary))),
        ]),
        SprSection(title: l.ruleUpdates, children: [
          SprToggleRow(title: l.updateAuto, value: p.get(K.ruleAutoUpdate), onChanged: (v) => set(K.ruleAutoUpdate, v)),
          SprFormRow(
            title: l.updateEvery,
            trailing: SprSelect<int>(
              options: const [6, 12, 24, 48, 168],
              selected: p.get(K.ruleInterval),
              enabled: p.get(K.ruleAutoUpdate),
              label: hours,
              onChanged: (v) => set(K.ruleInterval, v),
            ),
          ),
          SprToggleRow(title: l.updateOnOpen, value: p.get(K.ruleOnOpen), onChanged: (v) => set(K.ruleOnOpen, v)),
          SprFormRow(title: l.lastAttempt, beside: true, trailing: Text(times == null ? '' : when(times.rules.last), style: AppText.body.copyWith(color: c.inkSecondary))),
          SprFormRow(title: l.nextAttempt, beside: true, trailing: Text(times == null ? '' : next(times.rules.next, p.get(K.ruleAutoUpdate)), style: AppText.body.copyWith(color: c.inkSecondary))),
        ]),
        const BackupSection(),
      ],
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
    return SprSection(children: [
      SprFormRow(
        title: l.batteryWarnTitle,
        subtitle: l.batteryWarnDesc,
        icon: Icon(LucideIcons.batteryWarning, size: 18, color: context.c.warning),
        trailing: SprButton(l.openSettings, compact: true, onPressed: ServiceInstaller.openBatterySettings),
      ),
    ]);
  }
}
