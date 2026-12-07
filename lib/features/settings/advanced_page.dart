import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/app_menu.dart' show MenuDivider, MenuOption;
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import 'proxy_section.dart';
import '../../domain/fake_ip_range.dart';
import '../../l10n/app_localizations.dart';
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

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    final sync = ref.watch(syncProvider);
    final up = sync.link == LinkState.up;

    // DNS: one choice of provider and protocol, or an address the person typed (kept only in the one text the service accepts) that
    // keeps the protocol chosen last.
    final dnsType = p.get(K.dnsType);
    final dnsServer = p.get(K.dnsServer);
    const providers = [('Cloudflare', ''), ('Google', '8.8.8.8'), ('Quad9', '9.9.9.9'), ('AdGuard', '94.140.14.14'), ('AliDNS', '223.5.5.5')];
    const protocols = [('udp', 'UDP', 'UDP'), ('tcp', 'TCP', 'TCP'), ('tls', 'TLS (DoT)', 'DoT'), ('https', 'HTTPS (DoH)', 'DoH'), ('quic', 'QUIC (DoQ)', 'DoQ')];
    // A choice is "protocol|address", grouped by protocol in the menu.
    final choices = [for (final (t, _, _) in protocols) for (final (_, ip) in providers) '$t|$ip'];
    final choice = '$dnsType|$dnsServer';
    final custom = !choices.contains(choice);
    const customChoice = '\u0000custom';
    String providerOf(String v) => providers.firstWhere((x) => x.$2 == v.split('|').last).$1;
    String dnsAddress(String t, String ip) {
      if (ip.contains('://')) return ip; // a custom resolver the person typed as a URL
      final a = ip.isEmpty ? '1.1.1.1' : ip;
      final host = a.contains(':') ? '[$a]' : a;
      return switch (t) { 'tcp' => 'tcp://$host', 'tls' => 'tls://$host', 'https' => 'https://$host/dns-query', 'quic' => 'quic://$host', _ => a };
    }
    Future<void> editResolver() async {
      final v = await showValueDialog(context, title: l.dnsServer, hint: 'https://dns.example.com/dns-query', note: l.dnsValueNote, current: dnsServer, check: (v) => parseResolverEndpoint(v, type: dnsType) == null ? l.dnsValueError : null);
      final ep = v == null ? null : parseResolverEndpoint(v, type: dnsType);
      if (ep != null) {
        set(K.dnsType, ep.type);
        set(K.dnsServer, ep.text);
      }
    }

    // Fake IP: the default range, or one the person typed, kept only in the one text the service accepts.
    final fakeRange = p.get(K.fakeIpRange);
    final fakeCustom = fakeRange.isNotEmpty && fakeRange != defaultFakeIpRange;
    const fakeCustomChoice = '\u0000custom';
    Future<void> editFakeRange() async {
      final v = await showValueDialog(context, title: l.fakeIpRange, hint: defaultFakeIpRange, note: l.fakeIpRangeNote, current: fakeRange, check: (v) => canonicalFakeIpRange(v) == null ? l.fakeIpRangeError : null);
      final canon = v == null ? null : canonicalFakeIpRange(v);
      if (canon != null) set(K.fakeIpRange, canon == defaultFakeIpRange ? '' : canon);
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
      return u != null && (u.scheme == 'http' || u.scheme == 'https') && u.host.isNotEmpty && u.userInfo.isEmpty && v.trim().length <= 2048 ? null : l.testUrlError;
    }

    Future<void> editUrl() async {
      final v = await showValueDialog(context, title: l.testUrl, hint: 'http://example.com/generate_204', note: l.testUrlNote, current: preset == null ? testUrl : p.get(K.testCustomUrl), mono: true, check: checkUrl);
      if (v != null) {
        set(K.testCustomUrl, v);
        set(K.testUrl, v);
      }
    }

    final method = p.get(K.testMethod);
    final outdated = sync.link == LinkState.tooOld;
    return settingsPage(
      context,
      title: l.advanced,
      children: [
        if (!up && !outdated) SettingsSection(children: [FormRow(title: l.serviceUnavailableNote, icon: Icon(LucideIcons.triangleAlert, size: 18, color: c.warning))]),
        if (up) ...[
          SettingsSection(title: l.traffic, children: [
            ToggleRow(title: l.blockIpv6, value: p.get(K.blockIpv6), onChanged: (v) => set(K.blockIpv6, v)),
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
            ToggleRow(title: l.tlsFragment, subtitle: l.tlsFragmentDesc, value: p.get(K.tlsFragment), onChanged: (v) => set(K.tlsFragment, v)),
            ToggleRow(title: l.tlsRecordFragment, subtitle: l.tlsRecordFragmentDesc, value: p.get(K.tlsRecordFragment), onChanged: (v) => set(K.tlsRecordFragment, v)),
          ]),
          SettingsSection(title: l.network, children: [
            FormRow(
              title: l.dnsServer,
              subtitle: l.dnsDesc,
              trailing: SelectMenu<String>(
                options: choices,
                selected: custom ? customChoice : choice,
                groupOf: (v) => protocols.firstWhere((x) => x.$1 == v.split('|').first).$2,
                label: providerOf,
                selectedLabel: (v) => v == customChoice ? l.resolverCustomValue(dnsServer) : '${providerOf(v)} ${protocols.firstWhere((x) => x.$1 == v.split('|').first).$3}',
                subtitleOf: (v) => dnsAddress(v.split('|').first, v.split('|').last),
                onChanged: (v) {
                  set(K.dnsType, v.split('|').first);
                  set(K.dnsServer, v.split('|').last);
                },
                footer: [
                  const MenuDivider<String>(),
                  MenuOption<String>(null, custom ? l.resolverCustomValue(dnsServer) : l.resolverCustom, icon: LucideIcons.pencil, selected: custom, subtitle: custom ? dnsAddress(dnsType, dnsServer) : null, onTap: editResolver),
                ],
              ),
            ),
            ToggleRow(title: l.preferServerDns, subtitle: l.preferServerDnsDesc, value: p.get(K.preferServerDns), onChanged: (v) => set(K.preferServerDns, v)),
            FormRow(
              title: l.mtu,
              trailing: SelectMenu<int>(
                options: [...mtuPresets, customMtu],
                selected: mtuPresets.contains(mtu) ? mtu : customMtu,
                label: (v) => v == customMtu ? l.mtuCustom : (v == 0 ? l.mtuChoice(l.mtuDefault) : l.mtuChoice('$v')),
                onChanged: (v) => v == customMtu ? editMtu() : set(K.tunMtu, v),
              ),
            ),
            ToggleRow(title: l.fakeIp, subtitle: l.fakeIpDesc, value: p.get(K.fakeIp), onChanged: (v) => set(K.fakeIp, v)),
            if (p.get(K.fakeIp))
            FormRow(
              title: l.fakeIpRange,
              trailing: SelectMenu<String>(
                options: const ['', fakeCustomChoice],
                selected: fakeCustom ? fakeCustomChoice : '',
                label: (v) => v == fakeCustomChoice ? (fakeCustom ? fakeRange : l.resolverCustom) : l.fakeIpRangeDefault(defaultFakeIpRange),
                onChanged: (v) => v == fakeCustomChoice ? editFakeRange() : set(K.fakeIpRange, ''),
              ),
            ),
          ]),
          const ProxySection(),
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
                subtitleLines: 1,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  SelectMenu<String>(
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
                    RoundButton(icon: LucideIcons.pencil, size: 28, tooltip: l.testUrlEdit, onPressed: editUrl),
                  ],
                ]),
              ),
          ]),
        ],
        // Android has no separate service: the tunnel runs inside the app.
        if (!isAndroid)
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
