import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'hit_area.dart';

export '../responsive.dart' show SprSize;
export 'cards.dart';
export 'status.dart';

/// A rule between rows.
class SprHairline extends StatelessWidget {
  const SprHairline({super.key, this.indent = 0});
  final double indent;

  @override
  Widget build(BuildContext context) => Container(
    height: 1,
    margin: EdgeInsetsDirectional.only(start: indent),
    color: context.c.hairline,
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
      duration: Motion.medium,
      curve: Curves.easeOutCubic,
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
    this.ring,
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

  /// Draws the [focusRing] around the whole of it, with these corners; without, [builder] draws it where it belongs.
  final double? ring;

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
        child: switch (widget.builder(context, _hover && enabled, _pressed && enabled, _focused && enabled)) {
          final child when widget.ring != null => focusRing(context, _focused && enabled, child, radius: widget.ring!),
          final child => child,
        },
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
  double radius = Radii.row,
}) => DecoratedBox(
  position: DecorationPosition.foreground,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      // Thin, as macOS draws it: it marks the keyboard's place without reading as an error or a selection.
      color: focused ? context.c.accent : Colors.transparent,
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
    this.inRow = false,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool pending;
  final String? label;

  /// The row around it is what is tapped: it needs no room of its own for a finger.
  final bool inRow;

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
          builder: (context, hover, pressed, focused) {
            final drawn = focusRing(
            context,
            focused,
            AnimatedContainer(
              duration: Motion.fast,
              curve: Curves.easeOutCubic,
              width: 40,
              height: 24,
              padding: const EdgeInsets.all(3),
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.full),
                color: value
                    ? c.accent
                    : c.controlOff,
              ),
              child: AnimatedContainer(
                duration: Motion.fast,
                width: pressed ? 20 : 18,
                height: 18,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Radii.full),
                  color: AppColors.onAccent,
                  boxShadow: Shadows.thumb,
                ),
                child: pending
                    ? Padding(
                        padding: const EdgeInsets.all(Space.xs),
                        child: CircularProgressIndicator(strokeWidth: 1.6, color: c.accentFill),
                      )
                    : null,
              ),
            ),
            radius: Radii.full,
          );
            return inRow ? drawn : SprHitArea(child: drawn);
          },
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
    this.size = SprSize.large,
    this.tone,
  });
  final String label;
  final VoidCallback? onPressed;
  final SprButtonKind kind;
  final IconData? icon;
  final bool busy;

  /// Shown instead of the spinner while [busy].
  final Widget? busyIcon;
  final SprSize size;

  /// The text's and the icon's color, when the label says how something went.
  final Color? tone;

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
              ? AppColors.onAccent
              : kind == SprButtonKind.danger
              ? c.danger
              : kind == SprButtonKind.plain
              ? c.accentText
              : c.ink;
          final bg = solid
              ? Color.lerp(
                  c.accentFill,
                  c.accentFillHover,
                  pressed ? 1 : (hover ? 0.5 : 0),
                )!
              : Color.alphaBlend(
                  pressed ? c.control : (hover ? c.hover : Colors.transparent),
                  Colors.transparent,
                );
          final style = context.t.bodyStrong.copyWith(color: fg);
          final radius = size == SprSize.large && context.isTouch ? Radii.panel : Radii.row;
          return SprHitArea(child: focusRing(
            context,
            focused,
            AnimatedContainer(
              duration: Motion.fast,
              height: context.controls.of(size) + style.growth(context),
              padding: EdgeInsets.symmetric(horizontal: size == SprSize.small ? Space.m : Space.l),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(radius),
                border: kind == SprButtonKind.outline || kind == SprButtonKind.danger
                    ? Border.all(
                        color: kind == SprButtonKind.danger
                            ? c.danger.outlineTone
                            : c.inkSecondary.outlineTone,
                      )
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    busyIcon ??
                        SizedBox.square(
                          dimension: IconSize.m,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: fg,
                          ),
                        )
                  else if (icon != null)
                    Icon(icon, size: IconSize.m, color: fg),
                  if (busy || icon != null) const SizedBox(width: Space.tight),
                  Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
                ],
              ),
            ),
            radius: radius,
          ));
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
          margin: const EdgeInsets.only(top: Space.s, bottom: Space.xs),
          decoration: BoxDecoration(color: context.c.inkSecondary.outlineTone, borderRadius: BorderRadius.circular(Radii.full)),
        ),
      );
}

/// "Opens something": an arrow toward the end, whichever way the text runs.
class SprChevron extends StatelessWidget {
  const SprChevron({super.key, this.size = IconSize.m, this.color});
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
          child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.body.copyWith(color: context.c.inkSecondary)),
        ),
        const SizedBox(width: Space.xs),
        const SprChevron(),
      ]);
}

/// Round buttons below show only their icon, with the circle under the pointer or a press (a page's top bar). Every one looks the
/// same: a solid or active one too.
class SprQuietButtons extends InheritedWidget {
  const SprQuietButtons({super.key, this.alignment = AlignmentDirectional.center, required super.child});

  /// Where the circle is in the larger area a finger gets: at the bar's end its icon lines up with the page's edge.
  final AlignmentGeometry alignment;

  static SprQuietButtons? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SprQuietButtons>();

  @override
  bool updateShouldNotify(SprQuietButtons old) => alignment != old.alignment;
}

/// The round button of the top bar and of row ends.
class SprRoundButton extends StatelessWidget {
  const SprRoundButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = SprSize.medium,
    this.busy = false,
    this.color,
    this.active = false,
    this.solid = false,
  });
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final SprSize size;
  final bool busy;
  final Color? color;

  /// Switched on; with a [color], its circle is tinted with it.
  final bool active;

  /// A filled accent button (Add).
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bar = SprQuietButtons.of(context);
    final quiet = bar != null;
    final solid = this.solid && !quiet;
    // A page's top bar: a 24 icon in a 40 circle for a finger (Material's app bar; iOS is about the same), a 20 in a 36 for a pointer,
    // where toolbar icons run smaller next to the page title.
    final touch = context.isTouch;
    final size = quiet ? (touch ? 40.0 : 36.0) : context.controls.of(this.size);
    final iconSize = quiet ? (touch ? IconSize.xl : IconSize.l) : (size < 32 ? IconSize.s : (size < 44 ? IconSize.m : IconSize.l));
    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: SprPressable(
        onTap: busy ? null : onPressed,
        semanticLabel: tooltip,
        tooltip: tooltip,
        builder: (context, hover, pressed, focused) => SprHitArea(alignment: bar?.alignment ?? AlignmentDirectional.center, child: focusRing(
          context,
          focused,
          AnimatedContainer(
            duration: Motion.fast,
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: quiet && active && color != null
                  ? (pressed || hover ? color!.tintStrong : color!.tint)
                  : quiet
                  ? (pressed ? c.control : (hover || active ? Color.alphaBlend(c.hover, c.control) : Colors.transparent))
                  : solid
                  ? Color.lerp(c.accentFill, c.accentFillHover, pressed ? 1 : (hover ? 0.5 : 0))
                  : active
                  ? (color ?? c.accent).tint
                  : Color.alphaBlend(
                      pressed
                          ? c.control
                          : (hover ? c.hover : Colors.transparent),
                      c.control,
                    ),
            ),
            child: AnimatedSwitcher(
              duration: Motion.fast,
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
                          ? AppColors.onAccent
                          : (color ?? (active && !quiet ? c.accent : c.ink)),
                    ),
            ),
          ),
          radius: Radii.full,
        )),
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
    this.size = TileSize.row,
  });
  final IconData icon;
  final Color tone;
  final double size;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.medium,
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: tone.tint,
      borderRadius: BorderRadius.circular(size > TileSize.row ? Radii.panel : Radii.row),
    ),
    child: Center(
      child: AnimatedSwitcher(
        duration: Motion.medium,
        child: Icon(
          icon,
          key: ValueKey('$icon$tone'),
          size: size > TileSize.row ? IconSize.l : IconSize.m,
          color: tone,
        ),
      ),
    ),
  );
}

/// How tall a field of a form is: a text field and a dropdown beside it are the same.
double fieldHeight(BuildContext context) => context.controls.large + context.t.body.growth(context);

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
    final style = (mono ? context.t.mono : context.t.body).copyWith(
      color: c.ink,
    );
    OutlineInputBorder border(Color col, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.row),
      borderSide: BorderSide(color: col, width: w),
    );
    final exact = mono || obscure || keyboard != null;
    // An address or a key reads left to right in Persian too: its dots and slashes would move.
    final direction = mono || keyboard != null ? TextDirection.ltr : null;
    final around = (context.controls.large - style.fontSize! * style.height!) / 2;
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
        visualDensity: VisualDensity.standard,
        hintText: hint,
        hintTextDirection: direction,
        hintStyle: style.copyWith(color: c.inkSecondary),
        // The search fields' fill, no line until it has the focus.
        filled: true,
        fillColor: c.control,
        contentPadding: EdgeInsets.symmetric(horizontal: Space.m, vertical: around),
        enabledBorder: border(invalid ? c.danger : Colors.transparent),
        focusedBorder: border(invalid ? c.danger : c.accent, 1.5),
        border: border(Colors.transparent),
        suffixIcon: suffix,
        // A button in the field never makes it taller than the others.
        suffixIconConstraints: BoxConstraints(minWidth: 40, maxHeight: context.controls.large),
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
    duration: Motion.medium,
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
  Widget build(BuildContext context) {
    if (_joined.hasMatch(value)) return SprFadeText(value, style: style, maxLines: 1);
    final scaled = (style ?? context.t.body).scaled(context);
    // It keeps the widths its characters had in the old size: in another one it starts anew.
    return TextRoller(value, key: ValueKey((scaled.fontSize, scaled.fontWeight)), style: scaled, options: options);
  }
}

/// The highlight of a row that has no room of its own at the sides: it goes [reach] past it, so what is in the row stays in line with
/// what is around it. What clips the row must leave that room.
class SprRowHighlight extends StatelessWidget {
  const SprRowHighlight({super.key, required this.on, this.inset = 0, required this.child});
  final bool on;

  /// Kept free above and below.
  final double inset;
  final Widget child;

  static const reach = Space.s;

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
            duration: Motion.fast,
            decoration: BoxDecoration(color: on ? c.hover : c.hover.clear, borderRadius: BorderRadius.circular(Radii.row)),
          ),
        ),
        child,
      ],
    );
  }
}
