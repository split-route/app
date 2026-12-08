import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../l10n/app_localizations.dart';
import '../../state/updates.dart';

/// What the update is doing, in one line (About's row, Home's box); null before a check found anything or failed.
String? updateLine(AppL10n l, UpdateState u) {
  final i = u.info;
  if (i == null)
    return u.failure == null ? null : l.updateCheckFailed(u.failure!);
  if (u.downloading)
    return l.updateDownloading(i.version, ((u.progress ?? 0) * 100).round());
  if (u.failure != null) return l.updateFailed(u.failure!);
  if (u.staged) return l.updateReady(i.version);
  return l.updateAvailable(i.version);
}

/// The next step for a found update: Download, then Install; the release page when the app can't install it itself.
class UpdateButton extends ConsumerWidget {
  const UpdateButton(this.u, {super.key});
  final UpdateState u;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final up = ref.read(updateProvider.notifier);
    if (!u.selfInstall) {
      return AppButton(
        l.openReleasePage,
        kind: ButtonKind.solid,
        compact: true,
        onPressed: () => launchUrl(Uri.parse(u.info!.url)),
      );
    }
    return u.staged
        ? AppButton(
            l.installUpdate,
            kind: ButtonKind.solid,
            compact: true,
            busy: u.installing,
            onPressed: up.install,
          )
        : AppButton(
            l.downloadUpdate,
            kind: ButtonKind.solid,
            compact: true,
            busy: u.downloading,
            onPressed: up.download,
          );
  }
}

/// Home's box above the connection card, shown while a newer version is found.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(updateProvider);
    if (u.info == null) return const SizedBox.shrink();
    final l = AppL10n.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Color.alphaBlend(c.accent.withValues(alpha: 0.08), c.surface),
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(color: c.accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            IconTile(
              icon: LucideIcons.circleArrowDown,
              tone: c.accent,
              size: 34,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                updateLine(l, u)!,
                style: AppText.bodyStrong.copyWith(color: c.ink),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            UpdateButton(u),
          ],
        ),
      ),
    );
  }
}
