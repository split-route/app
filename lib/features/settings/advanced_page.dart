import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import 'settings_tabs.dart';
import '../../link/daemon_link.dart' show LinkState;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/resolver_address.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';
import 'about_page.dart' show kAppVersion;

class AdvancedPage extends ConsumerStatefulWidget {
  const AdvancedPage({super.key});
  @override
  ConsumerState<AdvancedPage> createState() => _AdvancedPageState();
}

class _AdvancedPageState extends ConsumerState<AdvancedPage> {
  bool _restarting = false;
  bool _installing = false;
  String? _error;

  /// The service exits and its manager starts the (possibly updated) binary; the status poll sees it come back.
  Future<void> _restart() async {
    setState(() => _restarting = true);
    try {
      await ref.read(apiProvider).restart();
    } catch (_) {}
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _restarting = false);
  }

  Future<void> _install() async {
    final l = AppL10n.of(context);
    setState(() {
      _installing = true;
      _error = null;
    });
    final why = await ref.read(installerProvider).install();
    if (!mounted) return;
    setState(() {
      _installing = false;
      _error = why == null || why == 'canceled' ? null : (why == 'missing' ? l.serviceMissing : l.serviceInstallFailed(why));
    });
  }

  Future<void> _uninstall() async {
    final l = AppL10n.of(context);
    final r = await showConfirm(context, title: l.uninstallTitle, message: l.uninstallMsg, confirmLabel: l.uninstall.replaceAll('…', ''), destructive: true);
    if (!r.ok || !mounted) return;
    final why = await ref.read(installerProvider).uninstall();
    if (mounted && why != null && why != 'canceled') setState(() => _error = l.serviceInstallFailed(why));
  }

  String _tlsLabel(AppL10n l, String f) => switch (f) { '' => l.fpAutomatic, 'ios' => 'iOS', 'android' => 'Android', _ => f[0].toUpperCase() + f.substring(1) };

  String _resolverLabel(AppL10n l, String ip) => switch (ip) {
        '' => l.resolverCloudflare,
        '8.8.8.8' => l.resolverGoogle,
        '9.9.9.9' => l.resolverQuad9,
        _ => ip,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    final sync = ref.watch(syncProvider);
    final up = sync.link == LinkState.up;

    // DNS: the protocol and the resolver. The resolver is one of three presets or an address the person typed, kept only in the one
    // text the service accepts.
    final dnsType = p.get(K.dnsType);
    final dnsServer = p.get(K.dnsServer);
    const resolverPresets = ['', '8.8.8.8', '9.9.9.9'];
    final custom = !resolverPresets.contains(dnsServer);
    const customChoice = '\u0000custom';
    String dnsTypeLabel(String v) => switch (v) { 'tcp' => l.dnsTypeTcp, 'tls' => l.dnsTypeTls, 'https' => l.dnsTypeHttps, 'quic' => l.dnsTypeQuic, _ => l.dnsTypeUdp };
    Future<void> editResolver() async {
      final v = await showValueDialog(context, title: l.dnsServer, hint: '1.1.1.1', note: l.dnsValueNote, current: dnsServer, check: (v) => canonicalResolver(v) == null ? l.dnsValueError : null);
      final canon = v == null ? null : canonicalResolver(v);
      if (canon != null) set(K.dnsServer, canon);
    }

    // The MTU: the usual sizes, or a number from 1280 to 9000.
    final mtu = p.get(K.tunMtu);
    const mtuPresets = [0, 1280, 1400, 1500, 9000];
    const customMtu = -1;
    Future<void> editMtu() async {
      final v = await showValueDialog(context, title: 'MTU', hint: '1500', note: l.mtuValueNote, current: mtu == 0 ? '' : '$mtu', check: (v) {
        final n = int.tryParse(v);
        return n != null && n >= 1280 && n <= 9000 ? null : l.mtuValueError;
      });
      final n = v == null ? null : int.tryParse(v);
      if (n != null && n >= 1280 && n <= 9000) set(K.tunMtu, n);
    }

    // The test address: a preset, or a custom one that is shown and edited beside the menu.
    final testUrl = p.get(K.testUrl);
    final preset = testUrlPresets.where((e) => e.$2 == testUrl).map((e) => e.$1).firstOrNull;
    final urlChoice = preset ?? l.testUrlCustom;
    String? checkUrl(String v) {
      final u = Uri.tryParse(v.trim());
      return u != null && u.scheme == 'https' && u.host.isNotEmpty && u.userInfo.isEmpty && v.trim().length <= 2048 ? null : l.testUrlError;
    }

    Future<void> editUrl() async {
      final v = await showValueDialog(context, title: l.testUrl, hint: 'https://example.com/generate_204', note: l.testUrlNote, current: preset == null ? testUrl : p.get(K.testCustomUrl), mono: true, check: checkUrl);
      if (v != null) {
        set(K.testCustomUrl, v);
        set(K.testUrl, v);
      }
    }

    final method = p.get(K.testMethod);
    final outdated = sync.link == LinkState.tooOld;
    return PageScaffold(
      title: l.advanced,
      children: [
        const SettingsTabs(),
        if (!up && !outdated) SettingsSection(children: [FormRow(title: l.serviceUnavailableNote, icon: Icon(LucideIcons.triangleAlert, size: 18, color: c.warning))]),
        if (up) ...[
          SettingsSection(title: l.traffic, children: [
            ToggleRow(title: l.blockIpv6, subtitle: l.blockIpv6Desc, value: p.get(K.blockIpv6), onChanged: (v) => set(K.blockIpv6, v)),
            ToggleRow(title: l.blockStun, subtitle: l.blockStunDesc, value: p.get(K.blockStun), onChanged: (v) => set(K.blockStun, v)),
            ToggleRow(title: l.blockQuic, subtitle: l.blockQuicDesc, value: p.get(K.blockQuic), onChanged: (v) => set(K.blockQuic, v)),
          ]),
          SettingsSection(title: l.serverAccess, children: [
            FormRow(
              title: l.bootstrap,
              subtitle: l.bootstrapDesc,
              trailing: SelectMenu<String>(
                options: const ['auto', '1.1.1.1', '8.8.8.8', '9.9.9.9', 'system'],
                selected: p.get(K.bootstrap),
                label: (v) => switch (v) { 'auto' => l.bootstrapAuto, 'system' => l.bootstrapSystem, '1.1.1.1' => l.resolverCloudflare, '8.8.8.8' => l.resolverGoogle, _ => l.resolverQuad9 },
                onChanged: (v) => set(K.bootstrap, v),
              ),
            ),
            FormRow(
              title: l.tlsFingerprint,
              subtitle: l.fingerprintDesc,
              trailing: SelectMenu<String>(
                options: const ['', 'chrome', 'firefox', 'safari', 'edge', 'ios', 'android', 'random'],
                selected: p.get(K.tlsFingerprint),
                label: (v) => _tlsLabel(l, v),
                onChanged: (v) => set(K.tlsFingerprint, v),
              ),
            ),
          ]),
          SettingsSection(title: l.network, children: [
            FormRow(
              title: l.dnsServer,
              subtitle: l.dnsDesc,
              trailing: Wrap(spacing: 8, runSpacing: 8, children: [
                SelectMenu<String>(
                  options: const ['udp', 'tcp', 'tls', 'https', 'quic'],
                  selected: dnsType,
                  label: dnsTypeLabel,
                  onChanged: (v) => set(K.dnsType, v),
                ),
                SelectMenu<String>(
                  options: [...resolverPresets, customChoice],
                  selected: custom ? customChoice : dnsServer,
                  label: (v) => v == customChoice ? (custom ? l.resolverCustomValue(dnsServer) : l.resolverCustom) : _resolverLabel(l, v),
                  onChanged: (v) => v == customChoice ? editResolver() : set(K.dnsServer, v),
                ),
              ]),
            ),
            FormRow(
              title: l.stackTitle,
              subtitle: l.stackDesc,
              trailing: Wrap(spacing: 8, runSpacing: 8, children: [
                SelectMenu<String>(
                  options: const ['system', 'gvisor', 'mixed'],
                  selected: p.get(K.tunStack),
                  label: (v) => switch (v) { 'gvisor' => l.stackGvisor, 'mixed' => l.stackMixed, _ => l.stackSystem },
                  onChanged: (v) => set(K.tunStack, v),
                ),
                SelectMenu<int>(
                  options: [...mtuPresets, customMtu],
                  selected: mtuPresets.contains(mtu) ? mtu : customMtu,
                  label: (v) => v == customMtu ? l.mtuCustom : (v == 0 ? l.mtuChoice(l.mtuDefault) : l.mtuChoice('$v')),
                  onChanged: (v) => v == customMtu ? editMtu() : set(K.tunMtu, v),
                ),
              ]),
            ),
          ]),
          SettingsSection(title: l.testSection, children: [
            FormRow(
              title: l.testMethod,
              subtitle: switch (method) { 'tcp' => l.methodTcpDesc, 'icmp' => l.methodIcmpDesc, _ => l.methodConnectDesc },
              trailing: SelectMenu<String>(
                options: const ['tcp', 'icmp', 'connect'],
                selected: method,
                label: (v) => v.toUpperCase(),
                onChanged: (v) => set(K.testMethod, v),
              ),
            ),
            FormRow(
              title: l.testTimeout,
              subtitle: l.timeoutDesc,
              trailing: SelectMenu<int>(
                options: const [1, 2, 3, 5, 10, 15, 30],
                selected: p.get(K.testTimeout),
                label: (v) => l.secondsN(v),
                onChanged: (v) => set(K.testTimeout, v),
              ),
            ),
            if (method == 'connect')
              FormRow(
                title: l.testUrl,
                subtitle: testUrl,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  SelectMenu<String>(
                    options: [for (final e in testUrlPresets) e.$1, l.testUrlCustom],
                    selected: urlChoice,
                    label: (v) => v,
                    onChanged: (v) {
                      final hit = testUrlPresets.where((e) => e.$1 == v).firstOrNull;
                      hit != null ? set(K.testUrl, hit.$2) : editUrl();
                    },
                  ),
                  if (preset == null) ...[
                    const SizedBox(width: 8),
                    RoundButton(icon: LucideIcons.pencil, size: 28, tooltip: l.testUrlEdit, onPressed: editUrl),
                  ],
                ]),
              ),
          ]),
        ],
        SettingsSection(title: l.systemService, children: [
          if (outdated)
            FormRow(
              title: l.serviceUpdateTitle,
              subtitle: l.serviceUpdateDesc(sync.status?.version ?? '', kAppVersion),
              trailing: AppButton(l.restart, busy: _restarting, compact: true, onPressed: _restart),
            ),
          Builder(builder: (context) {
            return FormRow(
              title: up ? l.serviceRestartTitle : (outdated ? l.serviceOld : l.serviceStopped),
              subtitle: _error ?? (up ? l.serviceRestartDesc : (sync.status == null ? null : l.serviceRunningVersion(sync.status!.version))),
              icon: Container(width: 9, height: 9, decoration: BoxDecoration(color: up ? c.success : (outdated ? c.warning : c.danger), shape: BoxShape.circle)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                if (up || outdated) ...[
                  AppButton(l.restart, busy: _restarting, compact: true, onPressed: _restart),
                  const SizedBox(width: 8),
                  AppButton(l.uninstall, kind: ButtonKind.danger, compact: true, onPressed: _uninstall),
                ] else
                  AppButton(l.serviceInstall, kind: ButtonKind.solid, busy: _installing, compact: true, onPressed: _install),
              ]),
            );
          }),
        ]),
      ],
    );
  }
}
