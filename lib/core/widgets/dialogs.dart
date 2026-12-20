import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/native_events.dart' show QuitChoice;
import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'basics.dart';

/// A sheet in the look of the app: a title, a body and buttons at the end.
class SprDialog extends StatelessWidget {
  const SprDialog({super.key, required this.title, this.subtitle, required this.child, this.actions = const [], this.width = 520, this.leading, this.trailing, this.footer, this.scrollable = true, this.bodyPadding = _defaultBody});
  static const _defaultBody = EdgeInsets.fromLTRB(24, 4, 24, 20);
  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;
  final double width;
  final Widget? leading;

  /// At the end of the title's row (a round icon button).
  final Widget? trailing;

  /// At the start of the buttons' row (a count of what is chosen, say).
  final Widget? footer;
  final bool scrollable;

  /// Around the content; a list of rows that have their own inner padding takes less at the sides.
  final EdgeInsetsGeometry bodyPadding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // A phone: a sheet from the bottom, full width, instead of a floating box. Its sides match the page's (16), and the title, the
    // content and the buttons share one edge.
    final sheet = context.isCompact;
    final side = sheet ? 16.0 : 24.0;
    final body = Padding(padding: bodyPadding == _defaultBody ? EdgeInsets.fromLTRB(side, 4, side, 20) : bodyPadding, child: child);
    final maxHeight = sheet ? MediaQuery.sizeOf(context).height * 0.92 : 640.0;
    return Dialog(
      alignment: sheet ? Alignment.bottomCenter : Alignment.center,
      insetPadding: sheet ? EdgeInsets.zero : const EdgeInsets.all(24),
      shape: sheet
          ? RoundedRectangleBorder(borderRadius: const BorderRadius.vertical(top: Radius.circular(22)), side: BorderSide(color: c.hairline))
          : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: sheet ? double.infinity : width, maxHeight: maxHeight),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: EdgeInsets.fromLTRB(side, 22, side, 14),
            child: Row(children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: AppText.heading.copyWith(fontSize: 17, color: c.ink)),
                  if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(subtitle!, style: AppText.secondary.copyWith(color: c.inkSecondary))),
                ]),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            ]),
          ),
          Flexible(child: scrollable ? SingleChildScrollView(child: body) : body),
          if (actions.isNotEmpty) ...[
            const SprHairline(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: side, vertical: 14),
              child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (footer != null) ...[Expanded(child: footer!), const SizedBox(width: 12)],
                for (var i = 0; i < actions.length; i++) ...[if (i > 0) const SizedBox(width: 8), actions[i]],
              ]),
            ),
          ],
          // A sheet reaches the screen's bottom edge, where a phone has its navigation bar or gesture strip: the buttons keep clear of it,
          // with a little room besides (the keyboard, when open, has already taken that inset).
          if (sheet) SizedBox(height: MediaQuery.paddingOf(context).bottom + 8),
        ]),
      ),
    );
  }
}

Future<T?> showAppDialog<T>(BuildContext context, WidgetBuilder builder) {
  const barrier = Color(0x73000000);
  // A phone's dialog is a sheet: it slides up from the bottom edge (a fade would leave it hanging in the air), and slides back down.
  if (context.isCompact) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: barrier,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, _, _) => builder(context),
      transitionBuilder: (context, animation, _, child) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic)),
        child: child,
      ),
    );
  }
  return showDialog<T>(context: context, barrierColor: barrier, builder: builder);
}

typedef ConfirmResult = ({bool ok, bool dontAskAgain});

/// A confirmation with an optional "Don't ask again". Cancel asks again next time.
Future<ConfirmResult> showConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
  bool offerDontAsk = false,
  String? dontAskLabel,
  String? cancelLabel,
  bool hideCancel = false,

  /// The "don't ask again" box counts even when the answer is no (an offer, not a safety question).
  bool rememberOnCancel = false,
}) async {
  var dontAsk = false;
  final l = AppL10n.of(context);
  final ok = await showAppDialog<bool>(
        context,
        (ctx) => StatefulBuilder(
          builder: (ctx, setState) => SprDialog(
            title: title,
            width: 420,
            scrollable: false,
            actions: [
              if (!hideCancel) SprButton(cancelLabel ?? l.cancel, onPressed: () => Navigator.pop(ctx, false)),
              SprButton(confirmLabel, kind: destructive ? SprButtonKind.danger : SprButtonKind.solid, onPressed: () => Navigator.pop(ctx, true)),
            ],
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(message, style: AppText.body.copyWith(color: ctx.c.inkSecondary)),
              if (offerDontAsk) ...[
                const SizedBox(height: 14),
                SprPressable(
                  onTap: () => setState(() => dontAsk = !dontAsk),
                  builder: (_, _, _, _) => Row(mainAxisSize: MainAxisSize.min, children: [
                    SprCheckbox(value: dontAsk),
                    const SizedBox(width: 8),
                    Text(dontAskLabel ?? l.dontAskAgain, style: AppText.body.copyWith(color: ctx.c.ink)),
                  ]),
                ),
              ],
            ]),
          ),
        ),
      ) ??
      false;
  return (ok: ok, dontAskAgain: dontAsk && (ok || rememberOnCancel));
}

class SprCheckbox extends StatelessWidget {
  const SprCheckbox({super.key, required this.value});
  final bool value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: kFast,
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: value ? c.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: value ? c.accent : c.inkSecondary, width: 1.4),
      ),
      child: value ? const Icon(LucideIcons.check, size: 14, color: Colors.white) : null,
    );
  }
}

/// A single text value, saved or cancelled (DNS server, MTU, test address). [check] returns what is wrong with a value, or null:
/// the dialog stays open and says so until it is right.
Future<String?> showValueDialog(BuildContext context,
    {required String title, required String hint, String? note, String current = '', bool mono = true, String? Function(String)? check}) {
  final ctl = TextEditingController(text: current);
  final l = AppL10n.of(context);
  String? error;
  return showAppDialog<String>(
    context,
    (ctx) => StatefulBuilder(builder: (ctx, setState) {
      void commit() {
        final v = ctl.text.trim();
        final problem = check?.call(v);
        if (problem != null) {
          setState(() => error = problem);
          return;
        }
        Navigator.pop(ctx, v);
      }

      return SprDialog(
        title: title,
        width: 440,
        scrollable: false,
        actions: [
          SprButton(l.cancel, onPressed: () => Navigator.pop(ctx)),
          SprButton(l.save, kind: SprButtonKind.solid, onPressed: commit),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          SprTextField(controller: ctl, hint: hint, mono: mono, autofocus: true, onSubmitted: (_) => commit()),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: AppText.secondary.copyWith(color: ctx.c.danger)))
          else if (note != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(note, style: AppText.secondary.copyWith(color: ctx.c.inkSecondary))),
        ]),
      );
    }),
  );
}

/// The question when the app is quit while the connection is on: turn it off, leave it on, or stay. [remember] saves the answer.
Future<({QuitChoice choice, bool remember})> showQuitDialog(BuildContext context, AppL10n l) async {
  var remember = false;
  final r = await showAppDialog<QuitChoice>(
    context,
    (ctx) => StatefulBuilder(
      builder: (ctx, setState) => SprDialog(
        title: l.quitTitle,
        width: 460,
        scrollable: false,
        actions: [
          SprButton(l.cancel, onPressed: () => Navigator.pop(ctx, QuitChoice.cancel)),
          const Spacer(),
          SprButton(l.quitKeepOn, onPressed: () => Navigator.pop(ctx, QuitChoice.keepOn)),
          SprButton(l.quitTurnOff, kind: SprButtonKind.solid, onPressed: () => Navigator.pop(ctx, QuitChoice.turnOff)),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(l.quitMsg, style: AppText.body.copyWith(color: ctx.c.inkSecondary)),
          const SizedBox(height: 14),
          SprPressable(
            onTap: () => setState(() => remember = !remember),
            builder: (_, _, _, _) => Row(mainAxisSize: MainAxisSize.min, children: [SprCheckbox(value: remember), const SizedBox(width: 8), Text(l.dontAskAgain, style: AppText.body.copyWith(color: ctx.c.ink))]),
          ),
        ]),
      ),
    ),
  );
  return (choice: r ?? QuitChoice.cancel, remember: remember);
}
