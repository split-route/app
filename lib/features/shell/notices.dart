import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/dialogs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/diagnosis.dart';
import '../../state/notices.dart';
import '../more/diagnosis_page.dart' show openDiagnosis;
import '../more/security_page.dart' show openSecurity;
import '../more/tool_page.dart' show toolIsOpen;

/// The pages a link can open (`splitroute://open?page=<name>`), a notification's among them.
final noticePages = <String, void Function(BuildContext, WidgetRef)>{
  Notice.leak.page: _security,
  Notice.unsafeServer.page: _security,
  Notice.serverDown.page: (context, ref) {
    // The page looks for itself when it opens.
    toolIsOpen(context, ref, Destination.diagnosis) ? unawaited(ref.read(diagnosisProvider.notifier).run()) : openDiagnosis(context, ref);
  },
};

void _security(BuildContext context, WidgetRef ref) {
  if (!toolIsOpen(context, ref, Destination.security)) openSecurity(context, ref);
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
