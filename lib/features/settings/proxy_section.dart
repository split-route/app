import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../domain/proxy_credentials.dart';
import '../../l10n/app_localizations.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';

export '../../domain/proxy_credentials.dart';

/// Advanced: proxy mode. The proxy replaces the VPN (no tunnel, no system permission on Android): other programs are pointed at it.
/// Loopback by default, with a login any program on this device must give; shared on the network it always has one.
class ProxySection extends ConsumerWidget {
  const ProxySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    final secrets = ref.watch(secretsProvider);
    final on = p.get(D.proxyMode);
    final lan = p.get(D.proxyLan);
    final auth = lan || p.get(D.proxyAuth);
    final port = p.get(D.proxyPort);

    Future<void> ensurePassword() async {
      // Before the proxy can start: the snapshot must never carry a login with no password.
      if (secrets.proxyPassword.isEmpty) await secrets.setProxyPassword(newProxyPassword());
    }

    Future<void> copy(String text) async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) showToast(context, l.copied);
    }

    Future<void> editPort() async {
      final v = await showValueDialog(context, title: l.proxyPort, hint: '7890', current: '$port', check: (v) => validProxyPort(v) ? null : l.proxyPortError);
      if (v != null) await set(D.proxyPort, int.parse(v));
    }

    Future<void> editUser() async {
      final v = await showValueDialog(context, title: l.proxyUser, hint: 'splitroute', current: p.get(D.proxyUser), check: (v) => validProxyUser(v) ? null : l.proxyUserError);
      if (v != null) await set(D.proxyUser, v);
    }

    return SprSection(title: l.proxySection, children: [
      SprToggleRow(
        title: l.proxyMode,
        subtitle: l.proxyModeDesc,
        value: on,
        onChanged: (v) async {
          if (v) await ensurePassword();
          await set(D.proxyMode, v);
        },
      ),
      if (on) ...[
        SprFormRow(
          title: l.proxyAddress,
          subtitle: lan ? l.proxyAddressLan(port) : '127.0.0.1:$port',
          trailing: SprRoundButton(icon: LucideIcons.copy, size: 28, tooltip: l.copy, onPressed: () => copy(lan ? '$port' : '127.0.0.1:$port')),
        ),
        SprFormRow(title: l.proxyPort, subtitle: '$port', trailing: SprRoundButton(icon: LucideIcons.pencil, size: 28, tooltip: l.edit, onPressed: editPort)),
        SprToggleRow(
          title: l.proxyLan,
          subtitle: l.proxyLanDesc,
          value: lan,
          onChanged: (v) async {
            if (v) {
              await ensurePassword();
              await set(D.proxyAuth, true); // shared: never without the login
            }
            await set(D.proxyLan, v);
          },
        ),
        SprToggleRow(
          title: l.proxyAuth,
          subtitle: l.proxyAuthDesc,
          value: auth,
          enabled: !lan,
          onChanged: (v) async {
            if (v) await ensurePassword();
            await set(D.proxyAuth, v);
          },
        ),
        if (auth) ...[
          SprFormRow(title: l.proxyUser, subtitle: p.get(D.proxyUser), trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            SprRoundButton(icon: LucideIcons.copy, size: 28, tooltip: l.copy, onPressed: () => copy(p.get(D.proxyUser))),
            const SizedBox(width: 8),
            SprRoundButton(icon: LucideIcons.pencil, size: 28, tooltip: l.edit, onPressed: editUser),
          ])),
          SprFormRow(title: l.proxyPassword, subtitle: '••••••••••••••••••••', trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            SprRoundButton(icon: LucideIcons.copy, size: 28, tooltip: l.copy, onPressed: () => copy(secrets.proxyPassword)),
            const SizedBox(width: 8),
            SprRoundButton(icon: LucideIcons.refreshCw, size: 28, tooltip: l.proxyRegenerate, onPressed: () => secrets.setProxyPassword(newProxyPassword())),
          ])),
        ],
      ],
    ]);
  }
}
