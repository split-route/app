import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/dialogs.dart';
import '../../core/widgets/toast.dart';
import '../../domain/deep_link.dart';
import '../../l10n/app_localizations.dart';
import '../../state/commands.dart';
import '../../state/services.dart' show nativeProvider;
import 'notices.dart' show noticePages;

/// Whether one is on the screen: a page that opens link after link gets one question, not a pile.
var _asking = false;

/// Does what a link asks for ([AppCommand]). One that takes the protection away or moves the traffic asks the person first; the others
/// run without bringing the window up.
Future<void> runLinkCommand(BuildContext context, WidgetRef ref, AppCommand cmd) async {
  if (_asking) return;
  final l = AppL10n.of(context);
  final commands = ref.read(commandsProvider.notifier);
  final native = ref.read(nativeProvider);
  _asking = true;
  try {
    if (commands.asks(cmd)) {
      final named = cmd.action == AppAction.server || cmd.action == AppAction.profile;
      final target = named ? await commands.target(cmd) : null;
      await native.showWindow();
      if (!context.mounted) return;
      if (named && target == null) return showToast(context, cmd.action == AppAction.server ? l.commandNoServer : l.commandNoProfile);
      final (title, label) = switch (cmd.action) {
        AppAction.pause => (l.linkPauseTitle(cmd.minutes), l.pause),
        AppAction.server => (l.linkServerTitle(target!.name), l.linkSwitch),
        AppAction.profile => (l.linkProfileTitle(target!.name), l.linkSwitch),
        _ => (l.linkDisconnectTitle, l.disconnect),
      };
      final r = await showConfirm(context, title: title, message: l.linkCommandMsg, confirmLabel: label);
      if (!r.ok) return;
    }
  } finally {
    _asking = false;
  }
  final why = await commands.run(cmd);
  if (cmd.action == AppAction.open && context.mounted) noticePages[cmd.name]?.call(context, ref);
  if (why == null) return;
  await native.showWindow();
  if (context.mounted) showToast(context, why);
}
