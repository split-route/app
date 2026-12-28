import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/dialogs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/diagnosis.dart';
import '../../state/notices.dart';
import '../more/check_page.dart' show openCheck;
import '../more/tool_page.dart' show toolIsOpen;

/// The pages a link can open (`splitroute://open?page=<name>`), a notification's among them.
final noticePages = <String, void Function(BuildContext, WidgetRef)>{
  for (final n in Notice.values) n.page: (context, ref) => _check(context, ref, again: n == Notice.serverDown),
};

/// The page looks at the connection by itself when it opens; [again] also when it is open already.
void _check(BuildContext context, WidgetRef ref, {required bool again}) {
  if (!toolIsOpen(context, ref, Destination.check)) return openCheck(context, ref);
  if (again) unawaited(ref.read(diagnosisProvider.notifier).run());
}

bool _showing = false;

/// Shows what [noticesProvider] holds, one dialog after the other.
Future<void> showNotices(BuildContext context, WidgetRef ref) async {
  if (_showing) return;
  _showing = true;
  try {
    while (context.mounted) {
      final l = AppL10n.of(context), n = ref.read(noticesProvider).firstOrNull;
      if (n == null) return;
      ref.read(noticesProvider.notifier).shown(n.notice);
      final r = await showConfirm(context, title: n.title, message: n.body, confirmLabel: l.details, cancelLabel: l.close);
      if (!context.mounted) return;
      if (r.ok) noticePages[n.notice.page]!(context, ref);
    }
  } finally {
    _showing = false;
  }
}
