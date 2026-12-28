import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../domain/release_notes.dart';
import '../../l10n/app_localizations.dart';
import '../../state/updates.dart';
import '../../state/whats_new.dart';
import 'whats_new_dialog.dart';

/// What the update is doing, in one line (About's row, the subtitle of Home's box); null before a check found anything or failed.
/// A failed download or install shows as before it (the button is the way to try again).
String? updateLine(AppL10n l, UpdateState u) {
  final i = u.info;
  if (i == null) {
    return u.failure == null ? null : l.updateCheckFailed(u.failure!);
  }
  if (u.downloading) return l.updateDownloading(i.version);
  return u.staged ? l.updateReady(i.version) : l.updateAvailable(i.version);
}

/// Title of Home's box: what state the update is in.
String updateTitle(AppL10n l, UpdateState u) {
  if (u.downloading) return l.updateTitleDownloading;
  return u.staged ? l.updateTitleReady : l.updateTitleAvailable;
}

/// The next step for a found update: Download, then Install; the release page when the app can't install it itself.
class UpdateButton extends ConsumerWidget {
  const UpdateButton(this.u, {super.key, this.compact = true});
  final UpdateState u;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final up = ref.read(updateProvider.notifier);
    if (!u.selfInstall) {
      return SprButton(
        l.openReleasePage,
        kind: SprButtonKind.solid,
        size: compact ? SprSize.small : SprSize.large,
        onPressed: () => launchUrl(Uri.parse(u.info!.url)),
      );
    }
    return u.staged
        ? SprButton(
            l.installUpdate,
            kind: SprButtonKind.solid,
            size: compact ? SprSize.small : SprSize.large,
            busy: u.installing,
            onPressed: up.install,
          )
        : SizedBox(
            width: 104, // fixed, so the button keeps its size as the percent counts up
            child: SprButton(
              u.downloading
                  ? '${((u.progress ?? 0) * 100).round()}%'
                  : l.downloadUpdate,
              kind: SprButtonKind.solid,
              size: compact ? SprSize.small : SprSize.large,
              busy: u.downloading,
              busyIcon: u.downloading ? const _DownloadingIcon() : null,
              onPressed: up.download,
            ),
          );
  }
}

/// Home's box above the connection card, shown while a newer version is found.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(updateProvider);
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: u.info == null
            ? const SizedBox(width: double.infinity)
            : _box(context, u, ref.watch(updateNotesProvider).value ?? const []),
      ),
    );
  }

  Widget _box(BuildContext context, UpdateState u, List<ReleaseNotes> notes) {
    final l = AppL10n.of(context);
    final c = context.c;
    final whatsNew = notes.isEmpty ? null : SprButton(l.whatsNew, size: SprSize.small, onPressed: () => showWhatsNew(context, notes, update: true));
    return Padding(
      key: const ValueKey('update-box'),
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
            SprIconTile(
              icon: LucideIcons.circleArrowDown,
              tone: c.accent,
              size: 34,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SprFadeText(
                    updateTitle(l, u),
                    style: AppText.bodyStrong.copyWith(color: c.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  SprFadeText(
                    updateLine(l, u)!,
                    style: AppText.caption.copyWith(color: c.inkSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // No room for two buttons beside the text on a phone.
                  if (whatsNew != null && context.isCompact) Padding(padding: const EdgeInsets.only(top: 8), child: whatsNew),
                ],
              ),
            ),
            if (whatsNew != null && !context.isCompact) ...[const SizedBox(width: 12), whatsNew],
            const SizedBox(width: 12),
            UpdateButton(u),
          ],
        ),
      ),
    );
  }
}

/// An arrow that falls through the button while a download runs (the spinner's place).
class _DownloadingIcon extends StatefulWidget {
  const _DownloadingIcon();

  @override
  State<_DownloadingIcon> createState() => _DownloadingIconState();
}

class _DownloadingIconState extends State<_DownloadingIcon>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    return super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      height: 14,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) {
            final t = Curves.easeIn.transform(_ctrl.value);
            return Transform.translate(
              offset: Offset(0, (t * 2 - 1) * 14),
              child: child,
            );
          },
          child: const Icon(
            LucideIcons.arrowDown,
            size: 14,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
