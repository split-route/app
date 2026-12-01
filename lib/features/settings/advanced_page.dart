import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import 'settings_tabs.dart';
import '../../link/daemon_link.dart' show LinkState;
import '../../state/prefs.dart';
import '../../state/services.dart';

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

  /// A value that is typed: shows it as text on the row, opens a small dialog on tap.
  Widget _valueButton(BuildContext context, String text, VoidCallback onTap) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      builder: (_, hover, _, _) => AnimatedContainer(
        duration: kFast,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: hover ? Color.alphaBlend(c.hover, c.control) : c.control, borderRadius: BorderRadius.circular(16)),
        child: Text(text, style: Type.mono(12.5, 500).copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    return PageScaffold(
      title: l.advanced,
      children: [
        const SettingsTabs(),
        SettingsSection(title: l.traffic, children: [
          ToggleRow(title: l.blockIpv6, subtitle: l.blockIpv6Desc, value: p.get(K.blockIpv6), onChanged: (v) => set(K.blockIpv6, v)),
          ToggleRow(title: l.blockStun, subtitle: l.blockStunDesc, value: p.get(K.blockStun), onChanged: (v) => set(K.blockStun, v)),
          ToggleRow(title: l.blockQuic, subtitle: l.blockQuicDesc, value: p.get(K.blockQuic), onChanged: (v) => set(K.blockQuic, v)),
        ]),
        SettingsSection(title: l.serverAccess, children: [
          FormRow(
            title: l.bootstrap,
            trailing: SelectMenu<String>(
              options: const ['auto', '1.1.1.1', '8.8.8.8', '9.9.9.9', 'system'],
              selected: p.get(K.bootstrap),
              label: (v) => v == 'auto' ? l.bootstrapAuto : (v == 'system' ? l.bootstrapSystem : v),
              onChanged: (v) => set(K.bootstrap, v),
            ),
          ),
          FormRow(
            title: l.tlsFingerprint,
            trailing: SelectMenu<String>(
              options: const ['', 'chrome', 'firefox', 'safari', 'ios', 'android', 'edge', 'random'],
              selected: p.get(K.tlsFingerprint),
              label: (v) => v.isEmpty ? l.fpDefault : v,
              onChanged: (v) => set(K.tlsFingerprint, v),
            ),
          ),
        ]),
        SettingsSection(title: l.network, children: [
          FormRow(
            title: l.dnsType,
            trailing: SelectMenu<String>(
              options: const ['udp', 'tcp', 'tls', 'https', 'quic'],
              selected: p.get(K.dnsType),
              label: (v) => v.toUpperCase(),
              onChanged: (v) => set(K.dnsType, v),
            ),
          ),
          FormRow(
            title: l.dnsServer,
            trailing: _valueButton(context, p.get(K.dnsServer).isEmpty ? l.dnsDefault : p.get(K.dnsServer), () async {
              final v = await showValueDialog(context, title: l.dnsServer, hint: '1.1.1.1', note: l.valueIpNote, current: p.get(K.dnsServer));
              if (v != null) set(K.dnsServer, v);
            }),
          ),
          FormRow(
            title: l.tunStack,
            trailing: SelectMenu<String>(
              options: const ['system', 'gvisor', 'mixed'],
              selected: p.get(K.tunStack),
              label: (v) => v == 'system' ? l.stackSystem : v,
              onChanged: (v) => set(K.tunStack, v),
            ),
          ),
          FormRow(
            title: l.mtu,
            trailing: _valueButton(context, p.get(K.tunMtu) == 0 ? l.mtuDefault : '${p.get(K.tunMtu)}', () async {
              final v = await showValueDialog(context, title: l.mtu, hint: '1500', note: l.valueMtuNote, current: p.get(K.tunMtu) == 0 ? '' : '${p.get(K.tunMtu)}');
              if (v == null) return;
              final n = int.tryParse(v);
              if (v.isEmpty) set(K.tunMtu, 0);
              if (n != null && n >= 1280 && n <= 9000) set(K.tunMtu, n);
            }),
          ),
        ]),
        SettingsSection(title: l.testSection, children: [
          FormRow(
            title: l.testMethod,
            trailing: SelectMenu<String>(
              options: const ['connect', 'tcp', 'icmp'],
              selected: p.get(K.testMethod),
              label: (v) => switch (v) { 'tcp' => l.methodTcp, 'icmp' => l.methodIcmp, _ => l.methodConnect },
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
          FormRow(
            title: l.testUrl,
            subtitle: l.testUrlNote,
            trailing: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: _valueButton(context, p.get(K.testUrl).replaceFirst('https://', ''), () async {
                final v = await showValueDialog(context, title: l.testUrl, hint: 'https://example.com/generate_204', note: l.testUrlNote, current: p.get(K.testUrl));
                if (v != null && v.startsWith('https://')) set(K.testUrl, v);
              }),
            ),
          ),
        ]),
        SettingsSection(title: l.systemService, children: [
          Builder(builder: (context) {
            final sync = ref.watch(syncProvider);
            final up = sync.link == LinkState.up;
            final old = sync.link == LinkState.tooOld;
            return FormRow(
              title: up ? l.serviceRunning : (old ? l.serviceOld : l.serviceStopped),
              subtitle: _error ?? (sync.status == null ? null : l.serviceRunningVersion(sync.status!.version)),
              icon: Container(width: 9, height: 9, decoration: BoxDecoration(color: up ? c.success : (old ? c.warning : c.danger), shape: BoxShape.circle)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                if (up || old) ...[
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
