import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../domain/release_notes.dart';
import '../../l10n/app_localizations.dart';
import '../../state/updates.dart';
import 'update_widgets.dart';

/// What changed in [notes]' versions, the newest first. [update]: they are of an update that is not installed yet, whose next step is
/// offered here too.
Future<void> showWhatsNew(BuildContext context, List<ReleaseNotes> notes, {bool update = false}) => showAppDialog<void>(
      context,
      (context) {
        final l = AppL10n.of(context);
        return SprDialog(
          title: l.whatsNew,
          subtitle: notes.length == 1 ? l.version(notes.single.version) : null,
          width: 480,
          actions: [
            SprButton(l.close, onPressed: () => Navigator.pop(context)),
            if (update)
              Consumer(builder: (_, ref, _) {
                final u = ref.watch(updateProvider);
                return u.info == null ? const SizedBox.shrink() : UpdateButton(u, compact: false);
              }),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, n) in notes.indexed) ...[
                if (notes.length > 1)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 14, bottom: 8),
                    child: Text(l.version(n.version), style: context.t.bodyStrong.copyWith(color: context.c.ink)),
                  ),
                _Lines(n),
              ],
            ],
          ),
        );
      },
    );

class _Lines extends StatelessWidget {
  const _Lines(this.notes);
  final ReleaseNotes notes;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fa = Localizations.localeOf(context).languageCode == 'fa' && notes.fa.isNotEmpty;
    return Directionality(
      textDirection: fa ? TextDirection.rtl : TextDirection.ltr, // English in a Persian app when that is all there is
      child: Column(
        children: [
          for (final line in fa ? notes.fa : notes.en)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•', style: context.t.body.copyWith(color: c.accent)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(line, style: context.t.body.copyWith(color: c.ink))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
