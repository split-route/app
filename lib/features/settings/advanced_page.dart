import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/dns_hosts.dart';
import '../../domain/dns_list.dart';
import '../../domain/fake_ip_range.dart';
import '../../domain/other_vpn.dart';
import '../../domain/snapshot_builder.dart' show dnsBypassRev, networkRev, otherVpnRev, speedRev;
import '../../domain/tun_exclude.dart';
import '../../l10n/app_localizations.dart';
import '../../link/daemon_link.dart' show LinkState;
import '../../state/prefs.dart';
import '../../state/rules.dart' show rulesProvider;
import '../../state/security.dart' show ipv6RuleProvider;
import '../../state/service_install.dart';
import '../../state/services.dart';
import 'dns_list_row.dart';
import 'logs_page.dart';
import 'proxy_section.dart';

const _natBehaviors = ['', 'address_dependent', 'address_and_port_dependent'];

class AdvancedPage extends ConsumerStatefulWidget {
  const AdvancedPage({super.key});
  @override
  ConsumerState<AdvancedPage> createState() => _AdvancedPageState();
}

class _AdvancedPageState extends ConsumerState<AdvancedPage> {
  bool _restarting = false;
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
    final ipv6 = ref.watch(ipv6RuleProvider);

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
      final v = await showValueDialog(context, title: 'MTU', hint: '1500', note: l.mtuValueNote, keyboard: TextInputType.number, current: mtu == 0 ? '' : '$mtu', check: (v) {
        final n = int.tryParse(v);
        return n != null && n >= 1280 && n <= 9000 ? null : l.mtuValueError;
      });
      final n = v == null ? null : int.tryParse(v);
      if (n != null && n >= 1280 && n <= 9000) await set(K.tunMtu, n);
    }

    // Networks the tunnel leaves out, one per line.
    final excluded = parseTunExclude(p.get(K.tunExclude), fakeIpRange: fakeRange);
    String? excludeProblem(String v) => switch (parseTunExclude(v, fakeIpRange: fakeRange).bad) {
          null => null,
          (final e, TunExcludeProblem.tooWide) => l.tunExcludeTooWide(e),
          (final e, TunExcludeProblem.own) => l.tunExcludeOwn(e),
          (_, TunExcludeProblem.tooMany) => l.tunExcludeTooMany(maxTunExclude),
          (final e, _) => l.tunExcludeInvalid(e),
        };
    Future<void> editExcluded() async {
      final v = await showValueDialog(context, title: l.tunExclude, hint: '192.168.50.0/24\n203.0.113.7', note: l.tunExcludeNote, current: p.get(K.tunExclude).isEmpty ? '' : excluded.networks.join('\n'), lines: 6, check: excludeProblem);
      if (v != null) await set(K.tunExclude, parseTunExclude(v, fakeIpRange: fakeRange).networks.join('\n'));
    }

    // This Mac's addresses in other VPNs, which the kill switch lets pass.
    final others = parseOtherVpn(p.get(K.otherVpn), fakeIpRange: fakeRange).addresses;
    Future<void> editOthers() async {
      final network = await networkAddresses();
      if (!context.mounted) return;
      final v = await showValueDialog(context, title: l.otherVpn, hint: '100.92.0.7', note: l.otherVpnNote, current: others.join('\n'), lines: 3, check: (v) => switch (parseOtherVpn(v, fakeIpRange: fakeRange, network: network).bad) {
            null => null,
            (final e, OtherVpnProblem.own) => l.tunExcludeOwn(e),
            (final e, OtherVpnProblem.network) => l.otherVpnNetwork(e),
            (_, OtherVpnProblem.tooMany) => l.otherVpnTooMany(maxOtherVpn),
            (final e, _) => l.otherVpnInvalid(e),
          });
      if (v != null) await set(K.otherVpn, parseOtherVpn(v, fakeIpRange: fakeRange, network: network).addresses.join('\n'));
    }

    // Names with fixed addresses, like a hosts file.
    final hosts = parseDnsHosts(p.get(K.dnsHosts));
    Future<void> editHosts() async {
      final v = await showValueDialog(context, title: l.dnsHosts, hint: '192.168.1.5 nas.home\n10.0.0.7 build', note: l.dnsHostsNote, current: hosts.text, lines: 8, check: (v) => switch (parseDnsHosts(v).bad) { null => null, final line => l.dnsHostsError(line) });
      if (v != null) await set(K.dnsHosts, parseDnsHosts(v).text);
    }

    Widget choice<T>(String title, String? subtitle, PrefKey<T> key, List<T> options, String Function(T) label) => SprFormRow(
          title: title,
          subtitle: subtitle,
          trailing: SprSelect<T>(options: options, selected: p.get(key), label: label, onChanged: (v) => set(key, v)),
        );
    String natLabel(String v) => switch (v) { '' => l.udpAny, 'address_dependent' => l.udpPerAddress, _ => l.udpPerPort };
    final newOld = (sync.status?.apiRev ?? networkRev) < networkRev;

    final outdated = sync.link == LinkState.tooOld;
    return settingsPage(
      context,
      title: l.advanced,
      children: [
        if (!up && !outdated) SprSection(children: [SprFormRow(title: l.serviceUnavailableNote, icon: Icon(LucideIcons.triangleAlert, size: 18, color: c.warning))]),
        if (up) ...[
          SprSection(title: l.traffic, children: [
            SprToggleRow(
              title: l.blockIpv6,
              subtitle: l.builtinIpv6Desc,
              value: ipv6?.enabled ?? false,
              enabled: ipv6 != null,
              onChanged: (v) => ref.read(rulesProvider.notifier).setEnabled(ipv6!.id, v),
            ),
            SprToggleRow(title: l.blockStun, subtitle: l.blockStunDesc, value: p.get(K.blockStun), onChanged: (v) => set(K.blockStun, v)),
            if ((sync.status?.apiRev ?? 0) >= dnsBypassRev) SprToggleRow(
              title: l.blockDnsBypass,
              subtitle: isAndroid ? '${l.blockDnsBypassDesc} ${l.blockDnsBypassAndroid}' : l.blockDnsBypassDesc,
              value: p.get(K.blockDnsBypass),
              onChanged: (v) => set(K.blockDnsBypass, v),
            ),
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
          SprSection(title: l.dnsSection, footer: newOld ? l.networkOldService : null, children: [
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
            SprFormRow(
              title: l.dnsHosts,
              subtitle: l.dnsHostsDesc,
              onTap: editHosts,
              stack: false,
              trailing: SprRowValue(hosts.hosts.isEmpty ? l.tunExcludeNone : l.dnsHostsCount(hosts.hosts.length)),
            ),
            SprToggleRow(title: l.mdns, subtitle: l.mdnsDesc, value: p.get(K.mdns), onChanged: (v) => set(K.mdns, v)),
            SprToggleRow(title: l.dnsCache, subtitle: l.dnsCacheDesc, value: p.get(K.dnsCache), onChanged: (v) => set(K.dnsCache, v)),
            if (p.get(K.dnsCache)) ...[
              choice(l.dnsCacheSize, null, K.dnsCacheSize, const [0, 4096, 16384, 65536], (v) => l.dnsCacheNames(v == 0 ? 1024 : v)),
              SprToggleRow(title: l.dnsStale, subtitle: l.dnsStaleDesc, value: p.get(K.dnsStale), onChanged: (v) => set(K.dnsStale, v)),
            ],
          ]),
          SprSection(title: l.tunSection, footer: newOld ? l.networkOldService : null, children: [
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
                label: (v) => v == customMtu ? l.mtuCustom : (v == 0 ? l.mtuDefault : '$v'),
                onChanged: (v) => v == customMtu ? editMtu() : set(K.tunMtu, v),
              ),
            ),
            SprFormRow(
              title: l.tunExclude,
              subtitle: excluded.networks.isNotEmpty && (sync.status?.apiRev ?? 0) < speedRev ? l.tunExcludeOldService : l.tunExcludeDesc,
              onTap: editExcluded,
              stack: false,
              trailing: SprRowValue(excluded.networks.isEmpty ? l.tunExcludeNone : l.tunExcludeCount(excluded.networks.length)),
            ),
            if (isMacOS)
              SprFormRow(
                title: l.otherVpn,
                subtitle: others.isNotEmpty && (sync.status?.apiRev ?? 0) < otherVpnRev ? l.tunExcludeOldService : l.otherVpnDesc,
                onTap: editOthers,
                stack: false,
                trailing: SprRowValue(others.isEmpty ? l.tunExcludeNone : others.join(', ')),
              ),
            choice(l.udpTimeout, l.udpTimeoutDesc, K.udpTimeout, const [30, 60, 0, 900, 1800, 3600], (v) => v == 30 ? l.secondsN(v) : l.minutesN(v == 0 ? 5 : v ~/ 60)),
            choice(l.udpMapping, l.udpMappingDesc, K.udpMapping, _natBehaviors, natLabel),
            choice(l.udpFiltering, l.udpFilteringDesc, K.udpFiltering, _natBehaviors, natLabel),
            choice(l.udpNatMax, l.udpNatMaxDesc, K.udpNatMax, const [1024, 4096, 0, 65536], (v) => '${v == 0 ? 16384 : v}'),
          ]),
          const ProxySection(),
        ],
        // Android has no separate service: the tunnel runs inside the app.
        if (!isAndroid)
        SprSection(title: l.systemService, children: [
          if (ref.watch(serviceOutdatedProvider))
            SprFormRow(
              title: l.serviceUpdateTitle,
              subtitle: l.serviceUpdateDesc,
              beside: true,
              // Not a restart: the service runs its own copy of the program, which only an install replaces.
              trailing: SprButton(l.serviceUpdate, kind: SprButtonKind.solid, size: SprSize.small, onPressed: ref.read(serviceInstallProvider.notifier).run),
            ),
          Builder(builder: (context) {
            return SprFormRow(
              title: up ? l.serviceRestartTitle : (outdated ? l.serviceOld : l.serviceStopped),
              subtitle: _error ?? (up ? l.serviceRestartDesc : (sync.status == null ? null : l.serviceRunningVersion(sync.status!.version))),
              icon: Container(width: 9, height: 9, decoration: BoxDecoration(color: up ? c.success : (outdated ? c.warning : c.danger), shape: BoxShape.circle)),
              trailing: Wrap(spacing: Space.s, runSpacing: Space.s, alignment: WrapAlignment.end, children: [
                if (up || outdated) ...[
                  SprButton(l.restart, busy: _restarting, size: SprSize.small, onPressed: _restart),
                  SprButton(l.uninstall, kind: SprButtonKind.danger, size: SprSize.small, onPressed: _uninstall),
                ] else
                  SprButton(l.serviceInstall, kind: SprButtonKind.solid, size: SprSize.small, onPressed: ref.read(serviceInstallProvider.notifier).run),
              ]),
            );
          }),
        ]),
        SprSection(children: [
          SprFormRow(title: l.logs, subtitle: l.logsDesc, beside: true, onTap: () => openLogs(context, ref), trailing: const SprChevron()),
        ]),
      ],
    );
  }
}
