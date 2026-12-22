import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/dns_list.dart';
import '../../domain/fake_ip_range.dart';
import '../../l10n/app_localizations.dart';
import '../../link/daemon_link.dart' show LinkState;
import '../../state/prefs.dart';
import '../../state/services.dart';
import 'about_page.dart' show kAppVersion;
import 'dns_list_row.dart';
import 'proxy_section.dart';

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

    // DNS: lists of resolvers, asked in turn; the tunnels' and the direct ones. A tunnel list nobody chose yet is the one resolver the
    // settings kept before lists.
    final tunnelDns = tunnelDnsEntries(p.get(K.dnsList), legacyType: p.get(K.dnsType), legacyServer: p.get(K.dnsServer));
    final directDns = directDnsEntries(p.get(K.dnsDirect));

    // Fake IP: the default range, or one the person typed, kept only in the one text the service accepts.
    final fakeRange = p.get(K.fakeIpRange);
    final fakeCustom = fakeRange.isNotEmpty && fakeRange != defaultFakeIpRange;
    const fakeCustomChoice = '\u0000custom';
    Future<void> editFakeRange() async {
      final v = await showValueDialog(context, title: l.fakeIpRange, hint: defaultFakeIpRange, note: l.fakeIpRangeNote, current: fakeRange, check: (v) => canonicalFakeIpRange(v) == null ? l.fakeIpRangeError : null);
      final canon = v == null ? null : canonicalFakeIpRange(v);
      if (canon != null) await set(K.fakeIpRange, canon == defaultFakeIpRange ? '' : canon);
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
      if (n != null && n >= 1280 && n <= 9000) await set(K.tunMtu, n);
    }

    final outdated = sync.link == LinkState.tooOld;
    return settingsPage(
      context,
      title: l.advanced,
      children: [
        if (!up && !outdated) SprSection(children: [SprFormRow(title: l.serviceUnavailableNote, icon: Icon(LucideIcons.triangleAlert, size: 18, color: c.warning))]),
        if (up) ...[
          SprSection(title: l.traffic, children: [
            SprToggleRow(title: l.blockStun, subtitle: l.blockStunDesc, value: p.get(K.blockStun), onChanged: (v) => set(K.blockStun, v)),
            SprToggleRow(title: l.blockQuic, subtitle: l.blockQuicDesc, value: p.get(K.blockQuic), onChanged: (v) => set(K.blockQuic, v)),
          ]),
          SprSection(title: l.serverAccess, children: [
            SprFormRow(
              title: l.tlsFingerprint,
              subtitle: l.fingerprintDesc,
              trailing: SprSelect<String>(
                options: const ['', 'chrome', 'firefox', 'safari', 'edge', 'ios', 'android', 'random'],
                selected: p.get(K.tlsFingerprint),
                label: (v) => _tlsLabel(l, v),
                onChanged: (v) => set(K.tlsFingerprint, v),
              ),
            ),
            SprToggleRow(title: l.tlsFragment, subtitle: l.tlsFragmentDesc, value: p.get(K.tlsFragment), onChanged: (v) => set(K.tlsFragment, v)),
            SprToggleRow(title: l.tlsRecordFragment, subtitle: l.tlsRecordFragmentDesc, value: p.get(K.tlsRecordFragment), onChanged: (v) => set(K.tlsRecordFragment, v)),
          ]),
          SprSection(title: l.network, children: [
            DnsListRow(
              title: l.dnsServers,
              subtitle: l.dnsDesc,
              entries: tunnelDns,
              allowSystem: false,
              onChanged: (v) => set(K.dnsList, encodeDnsList(v)),
            ),
            DnsListRow(
              title: l.directDns,
              subtitle: l.directDnsDesc,
              entries: directDns,
              allowSystem: true,
              // The default, the system's own, is kept as nothing.
              onChanged: (v) => set(K.dnsDirect, v.length == 1 && v.first.isSystem ? '' : encodeDnsList(v)),
            ),
            SprToggleRow(title: l.preferServerDns, subtitle: l.preferServerDnsDesc, value: p.get(K.preferServerDns), onChanged: (v) => set(K.preferServerDns, v)),
            SprFormRow(
              title: l.tunStack,
              subtitle: l.tunStackDesc,
              trailing: SprSelect<String>(
                options: const ['', 'gvisor'],
                selected: p.get(K.tunStack),
                // Android's default depends on its version: gVisor from 17 on, where the system's stack can't work.
                label: (v) => v == 'gvisor' ? 'gVisor' : (isAndroid ? l.fpAutomatic : l.tunStackSystem),
                onChanged: (v) => set(K.tunStack, v),
              ),
            ),
            SprFormRow(
              title: l.mtu,
              trailing: SprSelect<int>(
                options: [...mtuPresets, customMtu],
                selected: mtuPresets.contains(mtu) ? mtu : customMtu,
                label: (v) => v == customMtu ? l.mtuCustom : (v == 0 ? l.mtuChoice(l.mtuDefault) : l.mtuChoice('$v')),
                onChanged: (v) => v == customMtu ? editMtu() : set(K.tunMtu, v),
              ),
            ),
            SprToggleRow(title: l.fakeIp, subtitle: l.fakeIpDesc, value: p.get(K.fakeIp), onChanged: (v) => set(K.fakeIp, v)),
            if (p.get(K.fakeIp))
            SprFormRow(
              title: l.fakeIpRange,
              trailing: SprSelect<String>(
                options: const ['', fakeCustomChoice],
                selected: fakeCustom ? fakeCustomChoice : '',
                label: (v) => v == fakeCustomChoice ? (fakeCustom ? fakeRange : l.resolverCustom) : l.fakeIpRangeDefault(defaultFakeIpRange),
                onChanged: (v) => v == fakeCustomChoice ? editFakeRange() : set(K.fakeIpRange, ''),
              ),
            ),
          ]),
          const ProxySection(),
        ],
        // Android has no separate service: the tunnel runs inside the app.
        if (!isAndroid)
        SprSection(title: l.systemService, children: [
          if (outdated)
            SprFormRow(
              title: l.serviceUpdateTitle,
              subtitle: l.serviceUpdateDesc(sync.status?.version ?? '', kAppVersion),
              trailing: SprButton(l.restart, busy: _restarting, compact: true, onPressed: _restart),
            ),
          Builder(builder: (context) {
            return SprFormRow(
              title: up ? l.serviceRestartTitle : (outdated ? l.serviceOld : l.serviceStopped),
              subtitle: _error ?? (up ? l.serviceRestartDesc : (sync.status == null ? null : l.serviceRunningVersion(sync.status!.version))),
              icon: Container(width: 9, height: 9, decoration: BoxDecoration(color: up ? c.success : (outdated ? c.warning : c.danger), shape: BoxShape.circle)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                if (up || outdated) ...[
                  SprButton(l.restart, busy: _restarting, compact: true, onPressed: _restart),
                  const SizedBox(width: 8),
                  SprButton(l.uninstall, kind: SprButtonKind.danger, compact: true, onPressed: _uninstall),
                ] else
                  SprButton(l.serviceInstall, kind: SprButtonKind.solid, busy: _installing, compact: true, onPressed: _install),
              ]),
            );
          }),
        ]),
      ],
    );
  }
}
