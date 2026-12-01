import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/dialogs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../../store/legacy_import.dart';

/// Offers once, when the app opens with nothing in it, to copy the earlier (Swift) app's data. The answer is remembered.
class LegacyOffer extends ConsumerStatefulWidget {
  const LegacyOffer({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<LegacyOffer> createState() => _LegacyOfferState();
}

class _LegacyOfferState extends ConsumerState<LegacyOffer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final root = ref.read(legacyRootProvider);
      if (ref.read(prefsProvider).get(D.legacyHandled) || !root.exists) return;
      // Only into an empty app: data that is already here is never mixed with the old.
      final repo = ref.read(repoProvider);
      if ((await repo.servers()).isNotEmpty || (await repo.subscriptions()).isNotEmpty || !mounted) return;
      await offerLegacyImport(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Asks, and imports on a yes. [ask] false (the Settings row) imports without the first question.
Future<void> offerLegacyImport(BuildContext context, WidgetRef ref, {bool ask = true}) async {
  final l = AppL10n.of(context);
  final importer = ref.read(legacyImporterProvider);
  LegacyPreview preview;
  try {
    preview = importer.preview();
  } catch (_) {
    return;
  }
  if (ask) {
    final r = await showConfirm(context, title: l.legacyTitle, message: l.legacyMsg(preview.servers, preview.subscriptions, preview.rules), confirmLabel: l.legacyImport, cancelLabel: l.legacyLater, offerDontAsk: true, dontAskLabel: l.legacyNever, rememberOnCancel: true);
    if (r.dontAskAgain) await ref.read(prefsProvider.notifier).set(D.legacyHandled, true);
    if (!r.ok || !context.mounted) return;
  }
  final res = await importer.run();
  await ref.read(prefsProvider.notifier).set(D.legacyHandled, true);
  if (!context.mounted) return;
  await showConfirm(
    context,
    title: l.legacyRow,
    message: '${l.legacyDone(res.servers, res.subscriptions, res.rules)}${res.skipped.isEmpty ? '' : '\n\n${l.legacySkipped(res.skipped.join('; '))}'}',
    confirmLabel: l.done,
    hideCancel: true,
  );
}
