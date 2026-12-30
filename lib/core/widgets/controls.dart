import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'app_menu.dart';
import 'basics.dart';
import 'hit_area.dart';

/// A menu in a capsule whose arrow turns up while it is open (every dropdown in the app). [groupOf] puts a header over each run of
/// options of one group; [decorate] gives an option an icon and a color, [leadingOf] a widget (a flag) in front of its name.
class SprSelect<T> extends StatelessWidget {
  const SprSelect({
    super.key,
    required this.options,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.width,
    this.size = SprSize.medium,
    this.menuWidth,
    this.leading,
    this.enabled = true,
    this.footer,
    this.groupOf,
    this.decorate,
    this.leadingOf,
    this.badgeOf,
    this.subtitleOf,
    this.actionsOf,
    this.selectedLabel,
    this.compactIcon,
    this.title,
    this.sheetAction,
    this.field = false,
  });
  final List<T> options;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final double? width;

  /// As tall as what it stands beside, the round icon too (a [field] has its own).
  final SprSize size;

  /// The open menu's least width (default 230): wider for choices with a line of text under them.
  final double? menuWidth;
  final Widget? leading;
  final bool enabled;

  /// Extra entries after the options (for "New profile…").
  final List<SprMenuEntry<T>>? footer;
  final String? Function(T)? groupOf;
  final ({IconData icon, Color tone})? Function(T)? decorate;
  final Widget? Function(T)? leadingOf;

  /// A word at the end of a choice's row (a warning about it).
  final ({String text, Color tone})? Function(T)? badgeOf;

  /// A line under a choice's name in the open menu.
  final String? Function(T)? subtitleOf;

  /// What can be done to each option (rename, delete), at its row's end.
  final List<SprMenuAction> Function(T)? actionsOf;

  /// The name on the closed button, when it needs more than the name in the menu (the group's name too).
  final String Function(T)? selectedLabel;

  /// On a phone the closed control is this round icon (a settings or three-dots button) instead of the chosen name: the
  /// choices open as a bottom sheet either way.
  final IconData? compactIcon;

  /// The heading of the phone sheet; without one, the settings row it sits in gives its title.
  final String? title;

  /// A phone sheet's button in its top right corner.
  final Widget Function(BuildContext sheet)? sheetAction;

  /// In a form, among text fields: their height, corners and full width.
  final bool field;

  /// The open menu's entries; a row's right click or long press opens the same ones (see `SprContextMenu`).
  List<SprMenuEntry<T>> get menuEntries {
    final entries = <SprMenuEntry<T>>[];
    String? group;
    for (final o in options) {
      final g = groupOf?.call(o);
      if (g != null && g != group) entries.add(SprMenuHeader<T>(g));
      group = g ?? group;
      final d = decorate?.call(o);
      entries.add(SprMenuOption<T>(o, label(o), subtitle: subtitleOf?.call(o), icon: d?.icon, tone: d?.tone, leading: leadingOf?.call(o), badge: badgeOf?.call(o), selected: o == selected, actions: actionsOf?.call(o) ?? const []));
    }
    if (footer != null) entries.addAll(footer!);
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final entries = menuEntries;
    final wide = field || width != null;
    final style = context.t.body.copyWith(color: c.ink);
    final height = field ? fieldHeight(context) : context.controls.of(size) + style.growth(context);
    final radius = field ? Radii.row : Radii.full;
    // The closed control shows the chosen option's icon too.
    final chosen = decorate?.call(selected);
    if (compactIcon != null && context.isCompact) {
      return Opacity(
        opacity: enabled ? 1 : 0.45,
        child: SprMenuButton<T>(
          enabled: enabled,
          title: title,
          sheetAction: sheetAction,
          entries: entries,
          onSelected: onChanged,
          builder: (context, open, hover) => IgnorePointer(
            child: SprRoundButton(icon: compactIcon!, tooltip: label(selected), size: size, active: open || hover, onPressed: () {}),
          ),
        ),
      );
    }
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: SprMenuButton<T>(
        enabled: enabled,
        title: title,
        minWidth: menuWidth ?? 230,
        radius: radius,
        entries: entries,
        onSelected: onChanged,
        builder: (context, open, hover) => AnimatedContainer(
          duration: Motion.fast,
          width: width,
          height: height,
          padding: EdgeInsetsDirectional.only(start: Space.m, end: field ? Space.m : Space.s),
          // The hover is the control's own fill with the hover tint over it.
          decoration: BoxDecoration(
            color: Color.alphaBlend(hover || open ? c.hover : Colors.transparent, c.control),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: open ? c.accent : Colors.transparent),
          ),
          child: Row(
            mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: Space.tight)] else if (chosen != null) ...[Icon(chosen.icon, size: IconSize.m, color: chosen.tone), const SizedBox(width: Space.tight)],
              // A menu with a given width spreads: the label takes the room and the chevron sits at the end.
              if (!wide)
                Flexible(
                  child: Text(
                    (selectedLabel ?? label)(selected),
                    style: style,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
                Expanded(
                  child: Text(
                    (selectedLabel ?? label)(selected),
                    style: style,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              const SizedBox(width: Space.xs),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: Motion.fast,
                child: Icon(LucideIcons.chevronDown, size: IconSize.m, color: c.inkSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Text tabs with a pill that slides to the chosen one (range control, dialog tabs).
class SprSegmentTabs<T> extends StatelessWidget {
  const SprSegmentTabs({super.key, required this.options, required this.selected, required this.label, required this.onChanged, this.expand = false, this.iconOf, this.toneOf, this.collapse = false, this.iconsOnly = false, this.position});
  final List<T> options;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final bool expand;

  /// An icon in front of a tab's name, in the color [toneOf] gives (dimmer while the tab is not chosen).
  final IconData? Function(T)? iconOf;
  final Color Function(T)? toneOf;

  /// Only the chosen tab shows its name, in all the room the others leave; the rest shrink to their icon (needs [iconOf] and [expand]).
  final bool collapse;

  /// Every tab shows only its icon; its name is the tooltip and what a screen reader says (needs [iconOf]).
  final bool iconsOnly;

  /// Where the pill is, in tabs, while a swipe between the pages moves it (a fraction between two); null: on [selected].
  final double? position;

  static const _iconCell = 44.0;

  /// A tab's: a tap anywhere in the height of the control counts, though the pill is lower.
  static double _height(BuildContext context) => context.controls.medium + context.t.body.growth(context);

  Widget _collapsed(BuildContext context) {
    final c = context.c;
    final i = options.indexOf(selected);
    return SizedBox(
      height: _height(context),
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth - _iconCell * (options.length - 1);
          double startOf(int k) => k <= i ? _iconCell * k : _iconCell * (k - 1) + wide;
          double widthOf(int k) => k == i ? wide : _iconCell;
          return Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: Motion.medium,
                curve: Curves.easeOutCubic,
                start: startOf(i),
                width: wide,
                top: Space.xs,
                bottom: Space.xs,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(Radii.row),
                    boxShadow: Shadows.thumb,
                  ),
                ),
              ),
              for (var k = 0; k < options.length; k++)
                AnimatedPositionedDirectional(
                  duration: Motion.medium,
                  curve: Curves.easeOutCubic,
                  start: startOf(k),
                  width: widthOf(k),
                  top: 0,
                  bottom: 0,
                  child: SprPressable(
                    ring: Radii.row,
                    onTap: () => onChanged(options[k]),
                    semanticLabel: label(options[k]),
                    builder: (context, hover, pressed, focused) => Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (iconOf?.call(options[k]) case final icon?) Icon(icon, size: IconSize.m, color: k == i ? (toneOf?.call(options[k]) ?? c.ink) : c.inkSecondary),
                          if (k == i) ...[
                            const SizedBox(width: Space.tight),
                            Flexible(
                              child: Text(
                                label(options[k]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.t.bodyStrong.copyWith(color: c.ink),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final i = options.indexOf(selected);
    if (collapse && expand && iconOf != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.xs),
        decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(Radii.panel)),
        child: _collapsed(context),
      );
    }
    final body = Stack(
      children: [
        // The moving pill sits under the labels; every cell has the same width.
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth / options.length;
              return Stack(
                children: [
                  AnimatedPositionedDirectional(
                    // Under a finger it follows at once.
                    duration: position == null ? Motion.medium : Duration.zero,
                    curve: Curves.easeOutCubic,
                    start: w * (position ?? i).clamp(0, options.length - 1),
                    width: w,
                    top: Space.xs,
                    bottom: Space.xs,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(Radii.row),
                        boxShadow: Shadows.thumb,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Row(
          children: [
            for (final o in options)
              Expanded(
                child: SprPressable(
                  ring: Radii.row,
                  onTap: () => onChanged(o),
                  semanticLabel: label(o),
                  tooltip: iconsOnly ? label(o) : null,
                  builder: (context, hover, pressed, focused) => Container(
                    height: _height(context),
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(horizontal: iconsOnly ? (context.isTouch ? (context.controls.hit - IconSize.m) / 2 : Space.m) : (expand && context.isCompact ? Space.xs : Space.l)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (iconOf?.call(o) case final icon?) ...[
                          Icon(icon, size: iconsOnly ? IconSize.m : IconSize.s, color: o == selected ? (toneOf?.call(o) ?? c.ink) : c.inkSecondary),
                          if (!iconsOnly) const SizedBox(width: Space.tight),
                        ],
                        if (!iconsOnly)
                          Flexible(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Holds the room of the chosen tab's bolder name, so that the control is as wide whichever is chosen.
                                if (!expand)
                                  Visibility(
                                    visible: false,
                                    maintainState: true,
                                    maintainAnimation: true,
                                    maintainSize: true,
                                    child: RichText(
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textScaler: MediaQuery.textScalerOf(context),
                                      text: TextSpan(text: label(o), style: DefaultTextStyle.of(context).style.merge(context.t.bodyStrong)),
                                    ),
                                  ),
                                AnimatedDefaultTextStyle(
                                  duration: Motion.fast,
                                  style: (o == selected ? context.t.bodyStrong : context.t.body).copyWith(color: o == selected ? c.ink : c.inkSecondary),
                                  // Tabs of one width: a longer name gets smaller before it is cut.
                                  child: expand ? FittedBox(fit: BoxFit.scaleDown, child: Text(label(o), maxLines: 1)) : Text(label(o), maxLines: 1, overflow: TextOverflow.ellipsis),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.xs),
      decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(Radii.panel)),
      child: expand ? body : IntrinsicWidth(child: body),
    );
  }
}

/// A search input that is always open and as wide as its parent (a page, above the list it filters).
class SprSearchField extends StatefulWidget {
  const SprSearchField({super.key, required this.value, required this.onChanged, required this.hint, this.autofocus = false, this.onSubmitted, this.compact = false});
  final String value;
  final ValueChanged<String> onChanged;
  final String hint;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  /// The size of a menu's rows, for a search inside a dropdown.
  final bool compact;

  @override
  State<SprSearchField> createState() => _SprSearchFieldState();
}

class _SprSearchFieldState extends State<SprSearchField> {
  late final TextEditingController _ctl = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final compact = widget.compact;
    final side = compact ? Space.s : Space.m;
    final style = context.t.body.copyWith(color: c.ink);
    return Container(
      height: (compact ? context.controls.medium : context.controls.large) + style.growth(context),
      decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(compact ? Radii.row : Radii.full)),
      child: Row(
        children: [
          SizedBox(width: side),
          Icon(LucideIcons.search, size: IconSize.m, color: c.inkSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _ctl,
              autofocus: widget.autofocus,
              onSubmitted: widget.onSubmitted,
              onChanged: (v) {
                widget.onChanged(v);
                setState(() {});
              },
              style: style,
              cursorColor: c.accent,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: widget.hint,
                hintStyle: style.copyWith(color: c.inkSecondary),
              ),
            ),
          ),
          if (_ctl.text.isNotEmpty)
            SprPressable(
              onTap: () {
                _ctl.clear();
                widget.onChanged('');
                setState(() {});
              },
              semanticLabel: MaterialLocalizations.of(context).clearButtonTooltip,
              ring: Radii.row, builder: (_, hover, _, _) => SprHitArea(
                child: Padding(
                  padding: EdgeInsets.all(compact ? Space.s : Space.m),
                  child: Icon(LucideIcons.x, size: IconSize.m, color: hover ? c.ink : c.inkSecondary),
                ),
              ),
            )
          else
            SizedBox(width: side),
        ],
      ),
    );
  }
}

/// A group of top-bar buttons.
class SprToolbarGroup extends StatelessWidget {
  const SprToolbarGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: context.isTouch ? Space.xs : Space.s), children[i]],
    ],
  );
}

/// One of several values that can each be on: a word in a capsule.
class SprChoiceChip extends StatelessWidget {
  const SprChoiceChip(this.label, {super.key, required this.on, required this.onTap, this.mark = false});
  final String label;
  final bool on;

  /// Words, not a value of the server's: with a check or a plus before them, and no code font.
  final bool mark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      selected: on,
      child: SprPressable(
        onTap: onTap,
        semanticLabel: label,
        builder: (context, hover, pressed, focused) => focusRing(
          context,
          focused,
          AnimatedContainer(
            duration: Motion.fast,
            padding: EdgeInsets.symmetric(horizontal: Space.m, vertical: context.isTouch ? Space.m : Space.tight),
            decoration: BoxDecoration(color: on ? c.accent.tint : (hover || pressed ? c.hover : c.control), borderRadius: BorderRadius.circular(Radii.full)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (mark) ...[Icon(on ? LucideIcons.check : LucideIcons.plus, size: IconSize.s, color: on ? c.accentText : c.inkSecondary), const SizedBox(width: Space.tight)],
                Flexible(child: Text(label, style: (mark ? context.t.labelStrong : context.t.mono).copyWith(color: on ? c.accentText : c.inkSecondary))),
              ],
            ),
          ),
          radius: Radii.full,
        ),
      ),
    );
  }
}

/// The mark of the one that is chosen among several: a ring, with a dot in it for that one.
class SprRadioMark extends StatelessWidget {
  const SprRadioMark({super.key, required this.on, this.hover = false});
  final bool on, hover;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: Motion.fast,
      width: IconSize.m,
      height: IconSize.m,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: on || hover ? c.accent : c.controlOff, width: 1.5)),
      child: AnimatedContainer(
        duration: Motion.fast,
        width: on ? Space.s : 0,
        height: on ? Space.s : 0,
        decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
      ),
    );
  }
}
