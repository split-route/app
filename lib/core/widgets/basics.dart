import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';

const kFast = Duration(milliseconds: 160);
const kMed = Duration(milliseconds: 240);

/// A rule between rows.
class SprHairline extends StatelessWidget {
  const SprHairline({super.key, this.indent = 0});
  final double indent;

  @override
  Widget build(BuildContext context) => Container(
    height: 1,
    margin: EdgeInsetsDirectional.only(start: indent),
    color: context.c.hairline.withValues(alpha: 0.7),
  );
}

/// A card: a solid surface with an edge. Rows inside are separated by `SprHairline`s.
class SprPanel extends StatelessWidget {
  const SprPanel({
    super.key,
    required this.child,
    this.radius = Radii.panel,
    this.color,
    this.borderColor,
    this.padding,
  });
  final Widget child;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: kMed,
      curve: Curves.easeOut,
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? c.hairline),
      ),
      child: child,
    );
  }
}

/// Hover, press and keyboard focus for anything clickable, with the pointer cursor and Enter/Space.
class SprPressable extends StatefulWidget {
  const SprPressable({
    super.key,
    required this.builder,
    this.onTap,
    this.semanticLabel,
    this.tooltip,
    this.behavior = HitTestBehavior.opaque,
  });
  final Widget Function(
    BuildContext context,
    bool hover,
    bool pressed,
    bool focused,
  )
  builder;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final String? tooltip;
  final HitTestBehavior behavior;

  @override
  State<SprPressable> createState() => _SprPressableState();
}

class _SprPressableState extends State<SprPressable> {
  bool _hover = false, _pressed = false, _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    Widget w = FocusableActionDetector(
      enabled: enabled,
      mouseCursor: enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onShowHoverHighlight: (v) => setState(() => _hover = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => widget.onTap?.call(),
        ),
      },
      child: GestureDetector(
        behavior: widget.behavior,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: widget.onTap,
        child: widget.builder(
          context,
          _hover && enabled,
          _pressed && enabled,
          _focused && enabled,
        ),
      ),
    );
    if (widget.semanticLabel != null) {
      w = Semantics(
        button: true,
        enabled: enabled,
        label: widget.semanticLabel,
        excludeSemantics: true,
        onTap: widget.onTap,
        child: w,
      );
    }
    if (widget.tooltip != null) w = Tooltip(message: widget.tooltip!, child: w);
    return w;
  }
}

Widget focusRing(
  BuildContext context,
  bool focused,
  Widget child, {
  double radius = 8,
}) => DecoratedBox(
  position: DecorationPosition.foreground,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      // Thin and soft, as macOS draws it: it marks the keyboard's place without reading as an error or a selection.
      color: focused ? context.c.accent.withValues(alpha: 0.6) : Colors.transparent,
      width: 1.5,
    ),
  ),
  child: child,
);

/// A switch that is sure of its state while a change is applied (`pending`): it shows the new value and ignores taps.
class SprSwitch extends StatelessWidget {
  const SprSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.pending = false,
    this.label,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool pending;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onChanged != null;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Semantics(
        toggled: value,
        label: label,
        child: SprPressable(
          onTap: enabled && !pending ? () => onChanged!(!value) : null,
          builder: (context, hover, pressed, focused) => focusRing(
            context,
            focused,
            AnimatedContainer(
              duration: kFast,
              curve: Curves.easeOut,
              width: 40,
              height: 24,
              padding: const EdgeInsets.all(3),
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: value
                    ? c.accent
                    : Color.alphaBlend(
                        c.control,
                        c.inkSecondary.withValues(alpha: 0.28),
                      ),
              ),
              child: AnimatedContainer(
                duration: kFast,
                width: pressed ? 20 : 18,
                height: 18,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  color: Colors.white,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: pending
                    ? const Padding(
                        padding: EdgeInsets.all(4),
                        child: CircularProgressIndicator(
                          strokeWidth: 1.6,
                          color: Color(0xFF8A94A6),
                        ),
                      )
                    : null,
              ),
            ),
            radius: 13,
          ),
        ),
      ),
    );
  }
}

enum SprButtonKind { solid, outline, danger, plain }

class SprButton extends StatelessWidget {
  const SprButton(
    this.label, {
    super.key,
    this.onPressed,
    this.kind = SprButtonKind.outline,
    this.icon,
    this.busy = false,
    this.busyIcon,
    this.compact = false,
    this.height,
    this.tone,
  });
  final String label;
  final VoidCallback? onPressed;
  final SprButtonKind kind;
  final IconData? icon;
  final bool busy;

  /// Shown instead of the spinner while [busy].
  final Widget? busyIcon;
  final bool compact;

  /// The text's and the icon's color, when the label says how something went.
  final Color? tone;

  /// Taller (or shorter) than the usual 40 (28 when [compact]).
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onPressed != null && !busy;
    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: SprPressable(
        onTap: enabled ? onPressed : null,
        semanticLabel: label,
        builder: (context, hover, pressed, focused) {
          final solid = kind == SprButtonKind.solid;
          final fg = tone != null
              ? tone!
              : solid
              ? Colors.white
              : kind == SprButtonKind.danger
              ? c.danger
              : kind == SprButtonKind.plain
              ? c.accent
              : c.ink;
          final bg = solid
              ? Color.lerp(
                  c.accent,
                  c.accentDeep,
                  pressed ? 0.7 : (hover ? 0.25 : 0),
                )!
              : Color.alphaBlend(
                  pressed ? c.control : (hover ? c.hover : Colors.transparent),
                  Colors.transparent,
                );
          return focusRing(
            context,
            focused,
            AnimatedContainer(
              duration: kFast,
              height: height ?? (SprSheetButtons.of(context) ? 46 : (compact ? 28 : 40)),
              padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(SprSheetButtons.of(context) ? Radii.panel : Radii.row),
                border: kind == SprButtonKind.outline || kind == SprButtonKind.danger
                    ? Border.all(
                        color: kind == SprButtonKind.danger
                            ? c.danger.withValues(alpha: 0.5)
                            : c.hairline,
                      )
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    busyIcon ??
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: fg,
                          ),
                        )
                  else if (icon != null)
                    Icon(icon, size: 15, color: fg),
                  if (busy || icon != null) const SizedBox(width: 6),
                  Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(color: fg))),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The short bar at the top of a phone's sheet: it can be pulled down to close it.
class SprSheetHandle extends StatelessWidget {
  const SprSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 36,
          height: 4,
          margin: const EdgeInsets.only(top: 10, bottom: 4),
          decoration: BoxDecoration(color: context.c.inkSecondary.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(2)),
        ),
      );
}

/// The buttons at the end of a phone's sheet are as tall as a finger needs.
class SprSheetButtons extends InheritedWidget {
  const SprSheetButtons({super.key, required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SprSheetButtons>() != null;

  @override
  bool updateShouldNotify(SprSheetButtons old) => false;
}

/// "Opens something": an arrow toward the end, whichever way the text runs.
class SprChevron extends StatelessWidget {
  const SprChevron({super.key, this.size = 16, this.color});
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Icon(context.isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight, size: size, color: color ?? context.c.inkSecondary);
}

/// What a settings row is set to, when a tap on the row opens a dialog to change it (a dropdown has its own capsule).
class SprRowValue extends StatelessWidget {
  const SprRowValue(this.value, {super.key});
  final String value;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 190),
          child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(color: context.c.inkSecondary)),
        ),
        const SizedBox(width: 4),
        const SprChevron(),
      ]);
}

/// The round button of the top bar and of row ends.
/// Round buttons below show only their icon, with the circle under the pointer or a press (a page's top bar). Every one looks the
/// same: a solid or active one too.
class SprQuietButtons extends InheritedWidget {
  const SprQuietButtons({super.key, required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SprQuietButtons>() != null;

  @override
  bool updateShouldNotify(SprQuietButtons old) => false;
}

class SprRoundButton extends StatelessWidget {
  const SprRoundButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 34,
    this.busy = false,
    this.color,
    this.active = false,
    this.solid = false,
  });
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;
  final bool busy;
  final Color? color;

  /// Switched on; with a [color], its circle is tinted with it.
  final bool active;

  /// A filled accent button (Add).
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final quiet = SprQuietButtons.of(context);
    final solid = this.solid && !quiet;
    // A page's top bar: a 24 icon in a 40 circle on phones (Material's app bar; iOS is about the same),
    // a 20 in a 36 on desktop, where toolbar icons run smaller next to the page title.
    final bar = quiet;
    final compact = context.isCompact;
    final size = bar ? (compact ? 40.0 : 36.0) : this.size;
    final iconSize = bar ? (compact ? 24.0 : 20.0) : size * 0.44;
    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: SprPressable(
        onTap: busy ? null : onPressed,
        semanticLabel: tooltip,
        tooltip: tooltip,
        builder: (context, hover, pressed, focused) => focusRing(
          context,
          focused,
          AnimatedContainer(
            duration: kFast,
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: quiet && active && color != null
                  ? color!.withValues(alpha: pressed || hover ? 0.26 : 0.18)
                  : quiet
                  ? (pressed ? c.control : (hover || active ? Color.alphaBlend(c.hover, c.control) : Colors.transparent))
                  : solid
                  ? Color.lerp(
                      c.accent,
                      c.accentDeep,
                      pressed ? 0.7 : (hover ? 0.3 : 0),
                    )
                  : active
                  ? (color ?? c.accent).withValues(alpha: 0.16)
                  : Color.alphaBlend(
                      pressed
                          ? c.control
                          : (hover ? c.hover : Colors.transparent),
                      c.control,
                    ),
            ),
            child: AnimatedSwitcher(
              duration: kFast,
              child: busy
                  ? SizedBox(
                      key: const ValueKey('busy'),
                      width: 14,
                      height: 14,
                      child: Center(
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: c.inkSecondary,
                          ),
                        ),
                      ),
                    )
                  : Icon(
                      icon,
                      key: ValueKey(icon.codePoint),
                      size: iconSize,
                      color: solid
                          ? Colors.white
                          : (color ?? (active && !quiet ? c.accent : c.ink)),
                    ),
            ),
          ),
          radius: size / 2,
        ),
      ),
    );
  }
}

/// A rounded square holding an icon, tinted with its color.
class SprIconTile extends StatelessWidget {
  const SprIconTile({
    super.key,
    required this.icon,
    required this.tone,
    this.size = 28,
  });
  final IconData icon;
  final Color tone;
  final double size;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: kMed,
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: tone.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(size * 0.28),
    ),
    child: Center(
      child: AnimatedSwitcher(
        duration: kMed,
        child: Icon(
          icon,
          key: ValueKey('$icon$tone'),
          size: size * 0.52,
          color: tone,
        ),
      ),
    ),
  );
}

/// A colored capsule with a dot, like "Protected".
class SprStatusPill extends StatefulWidget {
  const SprStatusPill({
    super.key,
    required this.text,
    required this.tone,
    this.blink = false,
  });
  final String text;
  final Color tone;
  final bool blink;

  @override
  State<SprStatusPill> createState() => _SprStatusPillState();
}

class _SprStatusPillState extends State<SprStatusPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.blink) _ctl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(SprStatusPill old) {
    super.didUpdateWidget(old);
    if (widget.blink && !_ctl.isAnimating) _ctl.repeat(reverse: true);
    if (!widget.blink && _ctl.isAnimating) {
      _ctl.stop();
      _ctl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: kMed,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: widget.tone.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeTransition(
          opacity: Tween(begin: 1.0, end: 0.25).animate(_ctl),
          child: AnimatedContainer(
            duration: kMed,
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: widget.tone,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 8),
        AnimatedSwitcher(
          duration: kFast,
          child: Text(
            widget.text,
            key: ValueKey(widget.text),
            style: fontStyle(12, 600, widget.tone),
          ),
        ),
      ],
    ),
  );
}

/// A small chip: "ON", a count, a latency.
class SprChip extends StatelessWidget {
  const SprChip(this.text, {super.key, required this.tone, this.mono = false});
  final String text;
  final Color tone;
  final bool mono;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: kMed,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: tone.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: (mono ? AppText.mono(11.5, 500) : fontStyle(11, 500)).copyWith(color: tone)),
  );
}

/// A note line under a card: a warning or an error.
class SprNote extends StatelessWidget {
  const SprNote(this.text, {super.key, this.error = false});
  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final tone = error ? context.c.danger : context.c.warning;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(LucideIcons.triangleAlert, size: 14, color: tone),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: AppText.secondary.copyWith(color: tone)),
        ),
      ],
    );
  }
}

class SprEmptyState extends StatelessWidget {
  const SprEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actions = const [],
  });
  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: c.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: c.accent, size: 26),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: AppText.heading.copyWith(color: c.ink),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                message,
                style: AppText.body.copyWith(color: c.inkSecondary),
                textAlign: TextAlign.center,
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 18),
                Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: actions),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// How tall a field of a form is: a text field and a dropdown beside it are the same.
double fieldHeight(BuildContext context) => context.isCompact ? 46 : 38;

/// A text field in the look of the app. A [mono] or [obscure] one, or one with a [keyboard] of its own, holds an address, a key or a
/// number: the phone's keyboard must not correct it.
class SprTextField extends StatelessWidget {
  const SprTextField({
    super.key,
    this.controller,
    this.hint,
    this.obscure = false,
    this.onChanged,
    this.mono = false,
    this.maxLines = 1,
    this.minLines,
    this.autofocus = false,
    this.suffix,
    this.onSubmitted,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.keyboard,
    this.invalid = false,
    this.focusNode,
  });
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final bool obscure;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool mono;
  final int maxLines;
  final int? minLines;
  final bool autofocus;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;
  final TextInputType? keyboard;

  /// Its text is refused: a red line around it (the reason is the form's to say).
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = (mono ? AppText.mono(13, 500) : AppText.body).copyWith(
      color: c.ink,
    );
    OutlineInputBorder border(Color col, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: col, width: w),
    );
    final exact = mono || obscure || keyboard != null;
    // An address or a key reads left to right in Persian too: its dots and slashes would move.
    final direction = mono || keyboard != null ? TextDirection.ltr : null;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboard ?? (maxLines == 1 ? null : TextInputType.multiline),
      textDirection: direction,
      autocorrect: !exact,
      enableSuggestions: !exact,
      smartDashesType: exact ? SmartDashesType.disabled : null,
      smartQuotesType: exact ? SmartQuotesType.disabled : null,
      obscureText: obscure,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      maxLines: maxLines,
      minLines: minLines,
      autofocus: autofocus,
      style: style,
      textAlign: textAlign,
      inputFormatters: inputFormatters,
      cursorColor: c.accent,
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintTextDirection: direction,
        hintStyle: style.copyWith(color: c.inkSecondary.withValues(alpha: 0.7)),
        // The search fields' fill, no line until it has the focus.
        filled: true,
        fillColor: c.control,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: context.isCompact ? 17 : 13),
        enabledBorder: border(invalid ? c.danger : Colors.transparent),
        focusedBorder: border(invalid ? c.danger : c.accent, 1.5),
        border: border(Colors.transparent),
        suffixIcon: suffix,
        // A button in the field never makes it taller than the others.
        suffixIconConstraints: const BoxConstraints(minWidth: 40),
      ),
    );
  }
}

/// Cross-fades when [value] changes (a status line that moves from one state to the next).
class SprFadeText extends StatelessWidget {
  const SprFadeText(this.value, {super.key, this.style, this.maxLines, this.overflow});
  final String value;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 250),
    layoutBuilder: (current, previous) => Stack(
      alignment: AlignmentDirectional.topStart,
      children: [...previous, ?current],
    ),
    child: Text(value, key: ValueKey(value), style: style, maxLines: maxLines, overflow: overflow),
  );
}

/// Text whose characters roll when it changes. Persian letters join, and [TextRoller] places every character by itself, left to right:
/// a text that has any fades instead.
class SprRollText extends StatelessWidget {
  const SprRollText(this.value, {super.key, this.style, this.options = const TextRollerOptions()});
  final String value;
  final TextStyle? style;
  final TextRollerOptions options;

  static final _joined = RegExp('[\u0620-\u065F\u066E-\u06EF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFC]');

  @override
  Widget build(BuildContext context) => _joined.hasMatch(value) ? SprFadeText(value, style: style, maxLines: 1) : TextRoller(value, style: style, options: options);
}

/// The highlight of a row that has no room of its own at the sides: it goes [reach] past it, so what is in the row stays in line with
/// what is around it. What clips the row must leave that room.
class SprRowHighlight extends StatelessWidget {
  const SprRowHighlight({super.key, required this.on, this.inset = 0, required this.child});
  final bool on;

  /// Kept free above and below.
  final double inset;
  final Widget child;

  static const reach = 10.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -reach,
          right: -reach,
          top: inset,
          bottom: inset,
          child: AnimatedContainer(
            duration: kFast,
            decoration: BoxDecoration(color: on ? c.hover : c.hover.withValues(alpha: 0), borderRadius: BorderRadius.circular(Radii.row)),
          ),
        ),
        child,
      ],
    );
  }
}

/// A word in its own color on a tint of it: a state, or a warning beside a name.
class SprPill extends StatelessWidget {
  const SprPill(this.text, this.tone, {super.key});
  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: kMed,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: tone.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
    child: SprFadeText(text, style: AppText.secondary.copyWith(color: tone, fontWeight: FontWeight.w600)),
  );
}
