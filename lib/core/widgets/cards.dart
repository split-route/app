import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'basics.dart';

/// The one card of a page. With [onTap] it opens something, and has hover, press, a focus ring and a name for screen readers ([label]).
class SprCard extends StatelessWidget {
  const SprCard({super.key, required this.child, this.onTap, this.label, this.padding = const EdgeInsets.all(Space.l), this.tone, this.radius = Radii.card, this.footer});
  final Widget child;

  /// A row at the card's end, as wide as the card, with a line over it: a setting of what the card is about.
  final Widget? footer;
  final VoidCallback? onTap;
  final String? label;
  final EdgeInsetsGeometry padding;

  /// Tints the card and its edge, when what it says needs to be seen first.
  final Color? tone;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final base = tone == null ? c.surface : Color.alphaBlend(tone!.tintSubtle, c.surface);
    final content = footer == null
        ? child
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [Padding(padding: padding, child: child), const SprHairline(), footer!],
          );
    Widget panel(Color over) => SprPanel(radius: radius, padding: footer == null ? padding : null, borderColor: tone?.outlineTone, color: Color.alphaBlend(over, base), child: content);
    if (onTap == null) return panel(Colors.transparent);
    return SprPressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, hover, pressed, focused) => focusRing(context, focused, panel(pressed ? c.control : (hover ? c.hover : Colors.transparent)), radius: radius),
    );
  }
}

/// The top of a card: its icon, its title, a word about it, and one thing at the end (a pill, tabs, a chevron).
class SprCardHeader extends StatelessWidget {
  const SprCardHeader(this.title, {super.key, this.icon, this.tone, this.hint, this.trailing, this.quiet = false});
  final String title;
  final IconData? icon;

  /// The icon's; without one it only decorates.
  final Color? tone;
  final String? hint;
  final Widget? trailing;

  /// The title is a label of the number under it, which is what the card is about.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    final name = Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet ? t.bodyStrong.copyWith(color: c.inkSecondary) : t.heading.copyWith(color: c.ink));
    return Row(
      children: [
        if (icon != null) ...[SprIconTile(icon: icon!, tone: tone ?? c.inkSecondary), const SizedBox(width: Space.s)],
        Expanded(
          child: hint == null
              ? name
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [name, Text(hint!, style: t.label.copyWith(color: c.inkSecondary))]),
        ),
        if (trailing != null) ...[const SizedBox(width: Space.m), trailing!],
      ],
    );
  }
}

/// How large an [SprMetric] is: the live number of its card, or a total.
enum MetricRole { live, total }

/// A number and its unit on one baseline. The digits are all as wide, and roll to the next value; its room is the same whatever it says,
/// and it gets smaller rather than cut. With no [value] there is nothing to measure yet: a blank bar, never a zero.
class SprMetric extends StatelessWidget {
  const SprMetric(this.value, this.unit, {super.key, this.role = MetricRole.live, this.options = const TextRollerOptions()});
  final String? value;
  final String unit;
  final MetricRole role;
  final TextRollerOptions options;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    final style = (role == MetricRole.live ? t.metric : t.display).copyWith(color: c.ink);
    final height = MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return SizedBox(
      height: height,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: value == null
            ? SprSkeleton(width: 76, height: height * 0.6)
            : FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  // The unit follows the number in every language.
                  textDirection: TextDirection.ltr,
                  spacing: Space.tight,
                  children: [
                    SprRollText(value!, style: style, options: options),
                    SprRollText(unit, style: t.body.copyWith(color: c.inkSecondary), options: options),
                  ],
                ),
              ),
      ),
    );
  }
}

/// A small label over its value, for what stands under an [SprMetric]. No [value] is a blank bar.
class SprFigure extends StatelessWidget {
  const SprFigure(this.label, this.value, {super.key, this.options = const TextRollerOptions()});
  final String label;
  final String? value;
  final TextRollerOptions options;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    // Two speeds share half a phone: a size that fits both, rather than one of them shrunk.
    final style = (context.isTouch ? t.labelStrong : t.bodyStrong).copyWith(color: c.ink);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.label.copyWith(color: c.inkSecondary)),
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: value == null
                ? const SprSkeleton(width: 44)
                : FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: SprRollText(value!, style: style, options: options)),
          ),
        ),
      ],
    );
  }
}

/// The place of what is not there yet.
class SprSkeleton extends StatelessWidget {
  const SprSkeleton({super.key, required this.width, this.height = Space.m, this.radius = Radii.control});
  final double width, height, radius;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(color: context.c.control, borderRadius: BorderRadius.circular(radius)),
        ),
      );
}

/// A row of a list: what it is at the start, its name over a line about it, and a value or a control at the end. The line to the next row
/// starts under the text.
class SprRow extends StatelessWidget {
  const SprRow({super.key, required this.title, this.subtitle, this.leading, this.trailing, this.onTap, this.label, this.divider = false, this.selected = false, this.leadingWidth = TileSize.row, this.padding = Space.l});
  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final VoidCallback? onTap;

  /// What a screen reader says of a row that opens something; without one, its texts.
  final String? label;
  final bool divider, selected;
  final double leadingWidth;

  /// At its sides.
  final double padding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    final start = padding + (leading == null ? 0 : leadingWidth + Space.m);
    Widget row(Color fill) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: Motion.fast,
              color: fill,
              constraints: BoxConstraints(minHeight: context.controls.row),
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: Space.s),
              child: Row(
                children: [
                  if (leading != null) ...[SizedBox(width: leadingWidth, child: Center(child: leading)), const SizedBox(width: Space.m)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: (selected ? t.bodyStrong : t.body).copyWith(color: c.ink)),
                        if (subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.label.copyWith(color: c.inkSecondary)),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[const SizedBox(width: Space.m), trailing!],
                ],
              ),
            ),
            if (divider) SprHairline(indent: start),
          ],
        );
    final rest = selected ? c.accent.tintSubtle : Colors.transparent;
    if (onTap == null) return row(rest);
    return SprPressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, hover, pressed, focused) => focusRing(context, focused, row(pressed ? c.control : (hover ? Color.alphaBlend(c.hover, rest) : rest)), radius: Radii.row),
    );
  }
}
