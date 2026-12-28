import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';

/// The links other programs can open to have the app do something (see `parseCommandLink`), to look up and copy.
class LinksSection extends StatelessWidget {
  const LinksSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return SprSection(title: l.appLinks, footer: isMacOS ? l.appLinksNoteMac : null, children: [
      SprFormRow(
        title: l.appLinksRow,
        subtitle: l.appLinksDesc,
        beside: true,
        trailing: SprButton(l.appLinksShow, size: SprSize.small, onPressed: () => showAppDialog<void>(context, (_) => const _Links())),
      ),
    ]);
  }
}

class _Links extends StatelessWidget {
  const _Links();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final links = [
      (l.trayOpen, 'splitroute://open'),
      (l.connect, 'splitroute://connect'),
      (l.disconnect, 'splitroute://disconnect'),
      (l.hotkeyToggle, 'splitroute://toggle'),
      (l.pause, 'splitroute://pause?minutes=15'),
      (l.linkChooseServer, 'splitroute://servers/use?name={name}'),
      (l.linkChooseProfile, 'splitroute://routing/profile?name={name}'),
      (l.linkUpdateSubs, 'splitroute://update-subs'),
      (l.trayTest, 'splitroute://test'),
      (l.linkAddServers, 'splitroute://servers/import?data={data}&name={name}'),
    ];
    return SprDialog(
      title: l.appLinks,
      width: 480,
      actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (title, link) in links)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: AppText.body.copyWith(color: c.ink)),
                    const SizedBox(height: 2),
                    Text(link, textDirection: TextDirection.ltr, style: AppText.mono(12, 500).copyWith(color: c.inkSecondary)),
                  ]),
                ),
                const SizedBox(width: 12),
                SprButton(l.copy, size: SprSize.small, onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: link));
                  if (context.mounted) showToast(context, l.copied);
                }),
              ]),
            ),
          Text(l.appLinksAsk, style: AppText.secondary.copyWith(color: c.inkSecondary, height: 1.45)),
        ],
      ),
    );
  }
}
