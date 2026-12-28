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
  const SprDialog({super.key, required this.title, this.subtitle, this.subtitleLtr = false, required this.child, this.actions = const [], this.width = 520, this.leading, this.trailing, this.footer, this.scrollable = true, this.bodyPadding = _defaultBody});
  static const _defaultBody = EdgeInsets.fromLTRB(24, 4, 24, 20);
  final String title;
  final String? subtitle;

  /// The subtitle is a path or an address: written left to right in every language.
  final bool subtitleLtr;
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
    final heading = Padding(
      padding: EdgeInsets.fromLTRB(side, sheet ? 12 : 22, side, 14),
      child: Row(children: [
        if (leading != null) ...[leading!, const SizedBox(width: 12)],
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppText.heading.copyWith(fontSize: 17, color: c.ink)),
            if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(subtitle!, textDirection: subtitleLtr ? TextDirection.ltr : null, style: AppText.secondary.copyWith(color: c.inkSecondary))),
          ]),
        ),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ]),
    );
    final dialog = Dialog(
      alignment: sheet ? Alignment.bottomCenter : Alignment.center,
      insetPadding: sheet ? EdgeInsets.zero : const EdgeInsets.all(24),
      shape: sheet
          ? RoundedRectangleBorder(borderRadius: const BorderRadius.vertical(top: Radius.circular(22)), side: BorderSide(color: c.hairline))
          : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: sheet ? double.infinity : width, maxHeight: maxHeight),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (sheet) _SheetGrip(child: Column(mainAxisSize: MainAxisSize.min, children: [const SprSheetHandle(), heading])) else heading,
          Flexible(child: scrollable ? SingleChildScrollView(child: body) : body),
          if (actions.isNotEmpty) ...[
            const SprHairline(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: side, vertical: 14),
              child: sheet ? _sheetActions() : Row(mainAxisAlignment: MainAxisAlignment.end, children: [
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
    return sheet ? _SheetDrag(child: dialog) : dialog;
  }

  /// A phone: the buttons share the whole width, or go one under another, the main one first, when a name needs more than its share.
  Widget _sheetActions() => SprSheetButtons(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (footer != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: footer!),
          LayoutBuilder(builder: (context, box) {
            final buttons = [for (final a in actions) if (a is! Spacer) a];
            final share = (box.maxWidth - 8 * (buttons.length - 1)) / buttons.length;
            double need(SprButton b) {
              final text = TextPainter(text: TextSpan(text: b.label, style: AppText.bodyStrong), textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context))..layout();
              final width = text.width + 32 + (b.icon != null || b.busy ? 21 : 0);
              text.dispose();
              return width;
            }

            if (buttons.whereType<SprButton>().any((b) => need(b) > share)) {
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final (i, b) in buttons.reversed.indexed) ...[if (i > 0) const SizedBox(height: 8), b],
              ]);
            }
            return Row(children: [
              for (final (i, b) in buttons.indexed) ...[if (i > 0) const SizedBox(width: 8), Expanded(child: b)],
            ]);
          }),
        ]),
      );
}

/// Moves a phone's sheet with the finger on its [_SheetGrip]: far or fast enough down closes it, else it goes back.
class _SheetDrag extends StatefulWidget {
  const _SheetDrag({required this.child});
  final Widget child;

  @override
  State<_SheetDrag> createState() => _SheetDragState();
}

class _SheetDragState extends State<_SheetDrag> {
  double _y = 0;
  bool _held = false;

  void _move(double by) => setState(() {
        _held = true;
        _y = (_y + by).clamp(0, double.infinity);
      });

  Future<void> _release(double speed) async {
    setState(() => _held = false);
    if (_y > 110 || speed > 700) await Navigator.of(context).maybePop();
    // A sheet that is busy may refuse to close.
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) setState(() => _y = 0);
  }

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: _held ? Duration.zero : Motion.medium,
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _y, 0),
        child: widget.child,
      );
}

class _SheetGrip extends StatelessWidget {
  const _SheetGrip({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sheet = context.findAncestorStateOfType<_SheetDragState>();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (d) => sheet?._move(d.delta.dy),
      onVerticalDragEnd: (d) => sheet?._release(d.primaryVelocity ?? 0),
      onVerticalDragCancel: () => sheet?._release(0),
      child: child,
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

typedef ConfirmResult = ({bool ok});

/// A confirmation.
Future<ConfirmResult> showConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
  String? cancelLabel,
  bool hideCancel = false,
}) async {
  final l = AppL10n.of(context);
  final ok = await showAppDialog<bool>(
        context,
        (ctx) => SprDialog(
          title: title,
          width: 420,
          scrollable: false,
          actions: [
            if (!hideCancel) SprButton(cancelLabel ?? l.cancel, onPressed: () => Navigator.pop(ctx, false)),
            SprButton(confirmLabel, kind: destructive ? SprButtonKind.danger : SprButtonKind.solid, onPressed: () => Navigator.pop(ctx, true)),
          ],
          child: Text(message, style: AppText.body.copyWith(color: ctx.c.inkSecondary)),
        ),
      ) ??
      false;
  return (ok: ok);
}

class SprCheckbox extends StatelessWidget {
  const SprCheckbox({super.key, required this.value});
  final bool value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: Motion.fast,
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
    {required String title, required String hint, String? note, String current = '', bool mono = true, int lines = 1, TextInputType? keyboard, String? Function(String)? check}) {
  final ctl = TextEditingController(text: current);
  // A single value is replaced more often than it is corrected.
  if (lines == 1) ctl.selection = TextSelection(baseOffset: 0, extentOffset: current.length);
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
          if (note != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(note, style: AppText.secondary.copyWith(color: ctx.c.inkSecondary))),
          SprTextField(controller: ctl, hint: hint, mono: mono, keyboard: keyboard, invalid: error != null, onChanged: (_) => error == null ? null : setState(() => error = null), autofocus: true, minLines: lines == 1 ? null : lines, maxLines: lines, onSubmitted: lines == 1 ? (_) => commit() : null),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: AppText.secondary.copyWith(color: ctx.c.danger))),
        ]),
      );
    }),
  );
}

/// The question when the app is quit while the connection is on: turn it off, leave it on, or stay. [note] follows what it says.
Future<QuitChoice> showQuitDialog(BuildContext context, AppL10n l, {String note = ''}) async =>
    await showAppDialog<QuitChoice>(
      context,
      (ctx) => SprDialog(
        title: l.quitTitle,
        width: 460,
        scrollable: false,
        actions: [
          SprButton(l.cancel, onPressed: () => Navigator.pop(ctx, QuitChoice.cancel)),
          const Spacer(),
          SprButton(l.quitKeepOn, onPressed: () => Navigator.pop(ctx, QuitChoice.keepOn)),
          SprButton(l.quitTurnOff, kind: SprButtonKind.solid, onPressed: () => Navigator.pop(ctx, QuitChoice.turnOff)),
        ],
        child: Text([l.quitMsg, if (note.isNotEmpty) note].join(' '), style: AppText.body.copyWith(color: ctx.c.inkSecondary)),
      ),
    ) ??
    QuitChoice.cancel;
