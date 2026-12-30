import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_version.dart';
import '../../core/licenses.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../state/prefs.dart';
import '../../state/updates.dart';
import '../../state/whats_new.dart';
import '../shared/update_widgets.dart';
import '../shared/whats_new_dialog.dart';
import 'licenses_page.dart';

export '../../core/app_version.dart' show kAppVersion;

class AboutPage extends ConsumerStatefulWidget {
  const AboutPage({super.key});
  @override
  ConsumerState<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends ConsumerState<AboutPage> {
  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    final u = ref.watch(updateProvider);
    final up = ref.read(updateProvider.notifier);
    return settingsPage(
      context,
      title: l.about,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: SprPanel(
            radius: Radii.card,
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Radii.card),
                    color: c.accentFill,
                  ),
                  child: const Icon(
                    LucideIcons.shieldCheck,
                    size: 34,
                    color: AppColors.onAccent,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.appName,
                        style: context.t.title.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l.version(kAppVersion),
                        style: context.t.body.copyWith(color: c.inkSecondary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.aboutTagline,
                        style: context.t.body.copyWith(color: c.inkSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SprSection(
          title: l.about,
          children: [
            SprFormRow(
              title: u.info != null ? updateTitle(l, u) : l.checkUpdates,
              beside: true,
              fade: true,
              subtitle: updateLine(l, u) ?? (u.checked ? l.upToDate : null),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (u.info != null) UpdateButton(u),
                  // With an update found there is nothing left to check: checking again would drop the found version, and a download
                  // in progress with it.
                  if (u.info == null)
                    SprButton(
                      l.checkUpdates,
                      busy: u.checking,
                      size: SprSize.small,
                      onPressed: up.check,
                    ),
                ],
              ),
            ),
            if (u.info != null && (ref.watch(updateNotesProvider).value ?? const []).isNotEmpty)
              SprFormRow(
                title: l.whatsNew,
                trailing: const SprChevron(),
                onTap: () => showWhatsNew(context, ref.read(updateNotesProvider).value!, update: true),
              ),
            SprToggleRow(
              title: l.autoCheck,
              value: p.get(K.autoUpdateCheck),
              onChanged: (v) => set(K.autoUpdateCheck, v),
            ),
            SprToggleRow(
              title: l.autoDownload,
              value: p.get(K.autoUpdateDownload),
              enabled: p.get(K.autoUpdateCheck),
              onChanged: (v) => set(K.autoUpdateDownload, v),
            ),
          ],
        ),
        SprSection(
          title: l.license,
          children: [
            SprFormRow(
              title: 'GPL-3.0-or-later',
              subtitle: l.licenseDesc,
              beside: true,
              trailing: SprButton(l.licenses, size: SprSize.small, onPressed: () => openLicenses(context, ref)),
            ),
            SprFormRow(
              title: l.sourceCode,
              subtitle: kSourceUrl.substring('https://'.length),
              beside: true,
              trailing: SprButton(l.openSettings, size: SprSize.small, onPressed: () => launchUrl(Uri.parse(kSourceUrl), mode: LaunchMode.externalApplication)),
            ),
          ],
        ),
      ],
    );
  }
}
