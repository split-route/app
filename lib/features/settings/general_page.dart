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
import '../../domain/sync.dart' show SyncState;
import '../../l10n/app_localizations.dart';
import '../../link/daemon_link.dart' show LinkState;
import '../../link/service_installer.dart' show ServiceInstaller;
import '../../link/service_installer.dart';
import '../../state/native_events.dart' show launchAtLoginProvider;
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../shared/actions.dart' show setKillSwitch;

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
        if (up) ...[
          SprSection(title: l.killSwitch, footer: isAndroid ? l.killSwitchNoteAndroid : l.killSwitchNote, children: [
            SprToggleRow(
              title: l.killSwitchRowTitle,
              subtitle: _killSwitchLine(l, p.get(K.killSwitch), sync),
              value: p.get(K.killSwitch),
              onChanged: (v) => setKillSwitch(context, ref, v),
            ),
            SprToggleRow(title: l.killSwitchLan, subtitle: l.killSwitchLanDesc, value: p.get(K.killSwitchLan), enabled: p.get(K.killSwitch), onChanged: (v) => set(K.killSwitchLan, v)),
            if (isAndroid) const _SystemVpnRow(),
          ]),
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
              subtitleLines: 1,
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
          SprToggleRow(title: l.updateAuto, value: p.get(K.subAutoUpdate), onChanged: (v) => set(K.subAutoUpdate, v)),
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
          SprFormRow(title: l.lastAttempt, trailing: Text(when(p.get(K.subLast)), style: AppText.body.copyWith(color: c.inkSecondary))),
          SprFormRow(title: l.nextAttempt, trailing: Text(p.get(K.subAutoUpdate) ? next(p.get(K.subLast), p.get(K.subInterval)) : l.off, style: AppText.body.copyWith(color: c.inkSecondary))),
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
          SprFormRow(title: l.lastAttempt, trailing: Text(when(p.get(K.ruleLast)), style: AppText.body.copyWith(color: c.inkSecondary))),
          SprFormRow(title: l.nextAttempt, trailing: Text(p.get(K.ruleAutoUpdate) ? next(p.get(K.ruleLast), p.get(K.ruleInterval)) : l.off, style: AppText.body.copyWith(color: c.inkSecondary))),
        ]),
        SprSection(title: l.confirmations, children: [
          SprToggleRow(title: l.confirmDisconnectRow, value: p.get(K.confirmDisconnect), onChanged: (v) => set(K.confirmDisconnect, v)),
          SprToggleRow(title: l.confirmProfileRow, value: p.get(K.confirmProfile), onChanged: (v) => set(K.confirmProfile, v)),
          SprToggleRow(title: l.confirmKillSwitchRow, value: p.get(K.confirmKillSwitch), onChanged: (v) => set(K.confirmKillSwitch, v)),
          if (!isAndroid)
          SprFormRow(
            title: l.quitAction,
            trailing: SprSelect<String>(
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
    return SprFormRow(
      title: l.systemVpnTitle,
      subtitle: desc,
      trailing: SprButton(l.openSettings, compact: true, onPressed: ServiceInstaller.openSystemVpnSettings),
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
