import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../domain/auto_connect.dart';
import '../../l10n/app_localizations.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';

/// Connects on networks the person doesn't trust, and the list of the ones they do.
class AutoConnectSection extends ConsumerWidget {
  const AutoConnectSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    final on = p.get(K.autoConnect);
    final trusted = parseTrusted(p.get(K.trustedNetworks));

    Future<void> add() async {
      final n = await ref.read(nativeProvider).currentNetwork();
      if (!context.mounted) return;
      if (n == null) return showToast(context, l.autoConnectNoAccess);
      final key = isAndroid ? n.bssid : n.router;
      if (key.isEmpty) return showToast(context, l.networkNotFound);
      if (trusted.any((t) => t.keys.contains(key.toLowerCase()))) return showToast(context, l.trustedAlready);
      // macOS doesn't tell the Wi-Fi's name: the person gives one.
      final name = isAndroid
          ? n.ssid
          : await showValueDialog(context, title: l.trustedName, hint: l.trustedNameHint, note: l.trustedNameNote, mono: false, check: (v) => v.trim().isEmpty ? l.trustedNameEmpty : null);
      if (name == null) return;
      await set(K.trustedNetworks, encodeTrusted(addTrusted(parseTrusted(ref.read(prefsProvider).get(K.trustedNetworks)), name.trim(), key)));
    }

    Future<void> remove(TrustedNetwork t) async {
      final r = await showConfirm(context, title: l.trustedRemoveTitle, message: l.trustedRemoveMsg(t.name), confirmLabel: l.delete, destructive: true);
      if (r.ok) await set(K.trustedNetworks, encodeTrusted([for (final x in parseTrusted(ref.read(prefsProvider).get(K.trustedNetworks))) if (x.name != t.name) x]));
    }

    return SprSection(title: l.autoConnect, footer: on ? (isAndroid ? l.autoConnectNoteAndroid : l.autoConnectNote) : null, children: [
      SprToggleRow(
        title: l.autoConnectRow,
        subtitle: p.get(K.killSwitch) && !p.get(D.proxyMode) ? l.autoConnectDescKill : l.autoConnectDesc,
        value: on,
        onChanged: (v) => set(K.autoConnect, v),
      ),
      if (on) ...[
        if (isAndroid) SprToggleRow(title: l.autoConnectMobile, value: p.get(K.autoConnectMobile), onChanged: (v) => set(K.autoConnectMobile, v)),
        SprFormRow(
          title: l.trustedNetworks,
          subtitle: l.trustedNetworksDesc,
          beside: true,
          trailing: SprButton(l.trustedAdd, size: SprSize.small, onPressed: add),
        ),
        for (final t in trusted)
          SprFormRow(
            title: t.name,
            subtitle: t.keys.length == 1 ? t.keys.single : l.trustedPoints(t.keys.length),
            beside: true,
            trailing: SprRoundButton(icon: LucideIcons.trash2, size: SprSize.small, tooltip: l.delete, onPressed: () => remove(t)),
          ),
      ],
    ]);
  }
}
