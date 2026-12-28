import 'dart:io' show InternetAddressType, NetworkInterface;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../domain/proxy_credentials.dart';
import '../../domain/snapshot_builder.dart' show shareRev;
import '../../l10n/app_localizations.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../shared/actions.dart' show setProxyMode;
import '../shared/privacy.dart' show copySecret;

export '../../domain/proxy_credentials.dart';

/// This device's addresses on its local networks, for other devices to point at; the tunnel's own is left out.
final lanAddressesProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  final all = await NetworkInterface.list(type: InternetAddressType.IPv4);
  return [
    for (final i in all)
      for (final a in i.addresses)
        if (RegExp(r'^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)').hasMatch(a.address) && !a.address.startsWith('172.19.0.')) a.address,
  ];
});

/// Advanced: the local proxy. In proxy mode it replaces the VPN (no tunnel, no system permission on Android) and other programs are
/// pointed at it; shared, it also serves the other devices of the network, in proxy mode or beside the VPN. It asks for a login unless
/// the person turns that off.
class ProxySection extends ConsumerWidget {
  const ProxySection({super.key, this.inDialog = false});

  /// In the dialog of Home, which has the choice of the mode above it.
  final bool inDialog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    final secrets = ref.watch(secretsProvider);
    final on = p.get(D.proxyMode);
    // Sharing beside the VPN has its own switch: one left on in proxy mode must not open the VPN to the network.
    final shareKey = on ? D.proxyLan : D.proxyShare;
    final lan = p.get(shareKey);
    final auth = p.get(D.proxyAuth);
    final status = ref.watch(syncProvider.select((s) => (rev: s.status?.apiRev ?? 0, error: s.status?.proxyError ?? '')));
    final ips = lan ? ref.watch(lanAddressesProvider).value ?? const <String>[] : const <String>[];
    final port = p.get(D.proxyPort), http = httpPortBeside(port, p.get(D.proxyHttpPort));

    Future<void> ensurePassword() async {
      // Before the proxy can start: the snapshot must never carry a login with no password.
      if (secrets.proxyPassword.isEmpty) await secrets.setProxyPassword(newProxyPassword());
    }

    Future<void> copy(String text) async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) showToast(context, l.copied);
    }

    /// The address and port of one kind of proxy, to copy, and to change the port of.
    Widget address(String kind, PrefKey<int> key, int port, int other) {
      Future<void> edit() async {
        final v = await showValueDialog(
          context,
          title: l.proxyPortOf(kind),
          hint: '${key.def}',
          current: '$port',
          keyboard: TextInputType.number,
          check: (v) => !validProxyPort(v) ? l.proxyPortError : (v == '$other' ? l.proxyPortTaken : null),
        );
        if (v == null) return;
        // Kept as they are shown, so that changing one never moves the other.
        await set(D.proxyHttpPort, key == D.proxyHttpPort ? int.parse(v) : other);
        await set(D.proxyPort, key == D.proxyPort ? int.parse(v) : other);
      }

      return SprFormRow(
        title: kind,
        subtitle: !lan ? '127.0.0.1:$port' : (ips.isEmpty ? l.proxyAddressLan(port) : ips.map((ip) => '$ip:$port').join('\n')),
        beside: true,
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          SprRoundButton(icon: LucideIcons.copy, size: SprSize.small, tooltip: l.copy, onPressed: () => copy(!lan ? '127.0.0.1:$port' : (ips.isEmpty ? '$port' : '${ips.first}:$port'))),
          const SizedBox(width: 8),
          SprRoundButton(icon: LucideIcons.pencil, size: SprSize.small, tooltip: l.edit, onPressed: edit),
        ]),
      );
    }

    Future<void> editUser() async {
      final v = await showValueDialog(context, title: l.proxyUser, hint: 'splitroute', current: p.get(D.proxyUser), check: (v) => validProxyUser(v) ? null : l.proxyUserError);
      if (v != null) await set(D.proxyUser, v);
    }

    return SprSection(title: inDialog ? null : l.proxySection, gap: inDialog ? 0 : 20, boxed: !inDialog, children: [
      if (!inDialog)
        SprToggleRow(
        title: l.proxyMode,
        subtitle: l.proxyModeDesc,
        value: on,
        onChanged: (v) async {
          if (v) await ensurePassword();
          if (context.mounted) await setProxyMode(context, ref, v);
        },
      ),
      SprToggleRow(
        title: l.proxyLan,
        subtitle: !lan
            ? l.proxyLanDesc
            : status.rev < shareRev && (!on || !auth)
                ? l.tunExcludeOldService
                : (status.error.isNotEmpty ? l.proxyShareFailed(status.error) : l.proxyLanDesc),
        value: lan,
        onChanged: (v) async {
          if (v) {
            await ensurePassword();
            await set(D.proxyAuth, true); // opening it to the network starts with the login; turning that off is a choice of its own
          }
          await set(shareKey, v);
        },
      ),
      if (on || lan) ...[
        address('SOCKS5', D.proxyPort, port, http),
        address('HTTP', D.proxyHttpPort, http, port),
        SprToggleRow(
          title: l.proxyAuth,
          subtitle: lan ? (auth ? l.proxyAuthLanDesc : l.proxyAuthLanOff) : l.proxyAuthDesc,
          value: auth,
          onChanged: (v) async {
            if (v) await ensurePassword();
            await set(D.proxyAuth, v);
          },
        ),
        if (auth) ...[
          SprFormRow(title: l.proxyUser, subtitle: p.get(D.proxyUser), beside: true, trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            SprRoundButton(icon: LucideIcons.copy, size: SprSize.small, tooltip: l.copy, onPressed: () => copy(p.get(D.proxyUser))),
            const SizedBox(width: 8),
            SprRoundButton(icon: LucideIcons.pencil, size: SprSize.small, tooltip: l.edit, onPressed: editUser),
          ])),
          _PasswordRow(onCopy: (text) => copySecret(context, ref, text)),
        ],
      ],
    ]);
  }
}

/// The password: hidden until the eye is pressed, copied, typed by the person or made anew.
class _PasswordRow extends ConsumerStatefulWidget {
  const _PasswordRow({required this.onCopy});
  final Future<void> Function(String) onCopy;

  @override
  ConsumerState<_PasswordRow> createState() => _PasswordRowState();
}

class _PasswordRowState extends ConsumerState<_PasswordRow> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    ref.watch(secretsChangesProvider); // the secrets are one object whatever they hold
    final secrets = ref.read(secretsProvider);

    Future<void> edit() async {
      final v = await showValueDialog(
        context,
        title: l.proxyPassword,
        hint: l.proxyPassword,
        note: l.proxyPasswordRule,
        current: secrets.proxyPassword,
        check: (v) => validProxyPassword(v) ? null : l.proxyPasswordRule,
      );
      if (v != null) await secrets.setProxyPassword(v);
    }

    Widget button(IconData icon, String tooltip, VoidCallback onPressed) => Padding(
      padding: const EdgeInsetsDirectional.only(start: 8),
      child: SprRoundButton(icon: icon, size: SprSize.small, tooltip: tooltip, onPressed: onPressed),
    );
    return SprFormRow(
      title: l.proxyPassword,
      subtitle: _shown ? secrets.proxyPassword : '••••••••••••••••••••',
      beside: true,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        button(_shown ? LucideIcons.eyeOff : LucideIcons.eye, _shown ? l.hidePassword : l.showPassword, () => setState(() => _shown = !_shown)),
        button(LucideIcons.copy, l.copy, () => widget.onCopy(secrets.proxyPassword)),
        button(LucideIcons.pencil, l.edit, edit),
        button(LucideIcons.refreshCw, l.proxyRegenerate, () => secrets.setProxyPassword(newProxyPassword())),
      ]),
    );
  }
}

void showConnectionMode(BuildContext context) => showAppDialog<void>(context, (_) => const ConnectionModeDialog());

/// How this device's traffic gets into the connection, and sharing it with other devices.
class ConnectionModeDialog extends ConsumerWidget {
  const ConnectionModeDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final proxy = ref.watch(prefsProvider.select((p) => p.get(D.proxyMode)));
    return SprDialog(
      title: l.modeTitle,
      width: 480,
      actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SprSegmentTabs<bool>(options: const [false, true], selected: proxy, expand: true, label: (v) => v ? l.modeProxy : l.modeTun, onChanged: (v) => setProxyMode(context, ref, v)),
          const SizedBox(height: 10),
          SprFadeText(proxy ? l.modeProxyDesc : l.modeTunDesc, style: AppText.secondary.copyWith(color: context.c.inkSecondary)),
          const SizedBox(height: 16),
          const ProxySection(inDialog: true),
        ],
      ),
    );
  }
}
