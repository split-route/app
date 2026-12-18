import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'app_menu.dart';
import 'basics.dart';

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
    this.menuWidth,
    this.leading,
    this.enabled = true,
    this.footer,
    this.groupOf,
    this.decorate,
    this.leadingOf,
    this.subtitleOf,
    this.actionsOf,
    this.selectedLabel,
    this.compactIcon,
    this.title,
    this.sheetAction,
  });
  final List<T> options;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final double? width;

  /// The open menu's least width (default 230): wider for choices with a line of text under them.
  final double? menuWidth;
  final Widget? leading;
  final bool enabled;

  /// Extra entries after the options (for "New profile…").
  final List<SprMenuEntry<T>>? footer;
  final String? Function(T)? groupOf;
  final ({IconData icon, Color tone})? Function(T)? decorate;
  final Widget? Function(T)? leadingOf;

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

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final entries = <SprMenuEntry<T>>[];
    String? group;
    for (final o in options) {
      final g = groupOf?.call(o);
      if (g != null && g != group) entries.add(SprMenuHeader<T>(g));
      group = g ?? group;
      final d = decorate?.call(o);
      entries.add(SprMenuOption<T>(o, label(o), subtitle: subtitleOf?.call(o), icon: d?.icon, tone: d?.tone, leading: leadingOf?.call(o), selected: o == selected, actions: actionsOf?.call(o) ?? const []));
    }
    if (footer != null) entries.addAll(footer!);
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
            child: SprRoundButton(icon: compactIcon!, tooltip: label(selected), size: 34, active: open || hover, onPressed: () {}),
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
        entries: entries,
        onSelected: onChanged,
        builder: (context, open, hover) => AnimatedContainer(
          duration: kFast,
          width: width,
          height: 32,
          padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
          // The hover is the control's own fill with the hover tint over it.
          decoration: BoxDecoration(
            color: Color.alphaBlend(hover || open ? c.hover : Colors.transparent, c.control),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: open ? c.accent : Colors.transparent),
          ),
          child: Row(
            mainAxisSize: width == null ? MainAxisSize.min : MainAxisSize.max,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 6)] else if (chosen != null) ...[Icon(chosen.icon, size: 15, color: chosen.tone), const SizedBox(width: 6)],
              // A menu with a given width spreads: the label takes the room and the chevron sits at the end.
              if (width == null)
                Flexible(
                  child: Text(
                    (selectedLabel ?? label)(selected),
                    style: AppText.body.copyWith(color: c.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
                Expanded(
                  child: Text(
                    (selectedLabel ?? label)(selected),
                    style: AppText.body.copyWith(color: c.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              const SizedBox(width: 4),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: kFast,
                child: Icon(LucideIcons.chevronDown, size: 15, color: c.inkSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The closed control of a [SprSelect] that opens something else on a tap (a dialog): the same capsule and arrow, with the text of
/// what is chosen. A settings row treats it like a dropdown (on a phone its description goes behind an info icon).
class SprDialogMenuButton extends StatelessWidget {
  const SprDialogMenuButton({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprPressable(
      onTap: onTap,
      builder: (_, hover, pressed, _) => AnimatedContainer(
        duration: kFast,
        height: 32,
        padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
        decoration: BoxDecoration(
          color: Color.alphaBlend(hover || pressed ? c.hover : Colors.transparent, c.control),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: Text(label, style: AppText.body.copyWith(color: c.ink), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 4),
          Icon(LucideIcons.chevronDown, size: 15, color: c.inkSecondary),
        ]),
      ),
    );
  }
}

/// Text tabs with a pill that slides to the chosen one (range control, dialog tabs).
class SprSegmentTabs<T> extends StatelessWidget {
  const SprSegmentTabs({super.key, required this.options, required this.selected, required this.label, required this.onChanged, this.expand = false, this.iconOf, this.toneOf, this.collapse = false});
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

  static const _iconCell = 44.0;

  Widget _collapsed(BuildContext context) {
    final c = context.c;
    final i = options.indexOf(selected);
    return SizedBox(
      height: 28,
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth - _iconCell * (options.length - 1);
          double startOf(int k) => k <= i ? _iconCell * k : _iconCell * (k - 1) + wide;
          double widthOf(int k) => k == i ? wide : _iconCell;
          return Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: kMed,
                curve: Curves.easeOutCubic,
                start: startOf(i),
                width: wide,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 3, offset: Offset(0, 1))],
                  ),
                ),
              ),
              for (var k = 0; k < options.length; k++)
                AnimatedPositionedDirectional(
                  duration: kMed,
                  curve: Curves.easeOutCubic,
                  start: startOf(k),
                  width: widthOf(k),
                  top: 0,
                  bottom: 0,
                  child: SprPressable(
                    onTap: () => onChanged(options[k]),
                    semanticLabel: label(options[k]),
                    builder: (context, hover, pressed, focused) => Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (iconOf?.call(options[k]) case final icon?) Icon(icon, size: 15, color: (toneOf?.call(options[k]) ?? c.inkSecondary).withValues(alpha: k == i ? 1 : 0.7)),
                          if (k == i) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                label(options[k]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.bodyStrong.copyWith(color: c.ink),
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
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(12)),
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
                    duration: kMed,
                    curve: Curves.easeOutCubic,
                    start: w * i,
                    width: w,
                    top: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 3, offset: Offset(0, 1))],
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
                  onTap: () => onChanged(o),
                  semanticLabel: label(o),
                  builder: (context, hover, pressed, focused) => Container(
                    height: 28,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (iconOf?.call(o) case final icon?) ...[
                          Icon(icon, size: 14, color: (toneOf?.call(o) ?? c.inkSecondary).withValues(alpha: o == selected ? 1 : 0.7)),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: AnimatedDefaultTextStyle(
                            duration: kFast,
                            style: (o == selected ? AppText.bodyStrong : AppText.body).copyWith(color: o == selected ? c.ink : c.inkSecondary),
                            child: Text(label(o), maxLines: 1, overflow: TextOverflow.ellipsis),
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
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(12)),
      child: expand ? body : IntrinsicWidth(child: body),
    );
  }
}

/// The search button of the top bar: a round button that opens into a field.
class SprSearchToolbar extends StatefulWidget {
  const SprSearchToolbar({super.key, required this.value, required this.onChanged, required this.hint});
  final String value;
  final ValueChanged<String> onChanged;
  final String hint;

  @override
  State<SprSearchToolbar> createState() => _SprSearchToolbarState();
}

class _SprSearchToolbarState extends State<SprSearchToolbar> {
  final _focus = FocusNode();
  late final TextEditingController _ctl = TextEditingController(text: widget.value);
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _open = widget.value.isNotEmpty;
    _focus.addListener(() {
      if (!_focus.hasFocus && _ctl.text.isEmpty) setState(() => _open = false);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _ctl.dispose();
    super.dispose();
  }

  void _expand() {
    setState(() => _open = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: kMed,
      curve: Curves.easeOutCubic,
      width: _open ? (context.isCompact ? 190 : 220) : 34,
      height: 34,
      decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(17)),
      clipBehavior: Clip.antiAlias,
      child: _open
          ? Row(
              children: [
                const SizedBox(width: 12),
                Icon(LucideIcons.search, size: 15, color: c.inkSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: _ctl,
                    focusNode: _focus,
                    onChanged: widget.onChanged,
                    style: AppText.body.copyWith(color: c.ink),
                    cursorColor: c.accent,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: widget.hint,
                      hintStyle: AppText.body.copyWith(color: c.inkSecondary),
                    ),
                  ),
                ),
                SprPressable(
                  onTap: () {
                    _ctl.clear();
                    widget.onChanged('');
                    _focus.unfocus();
                    setState(() => _open = false);
                  },
                  semanticLabel: 'Clear',
                  builder: (_, hover, _, _) => Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(LucideIcons.x, size: 14, color: hover ? c.ink : c.inkSecondary),
                  ),
                ),
              ],
            )
          : SprRoundButton(icon: LucideIcons.search, onPressed: _expand, tooltip: widget.hint.replaceAll('…', '')),
    );
  }
}

/// A search input that is always open and as wide as its parent (a phone's page, above the list it filters).
class SprSearchField extends StatefulWidget {
  const SprSearchField({super.key, required this.value, required this.onChanged, required this.hint, this.autofocus = false, this.onSubmitted, this.compact = false});
  final String value;
  final ValueChanged<String> onChanged;
  final String hint;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  /// The size of a menu's rows (32 tall, their radius and padding), for a search inside a dropdown.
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
    final side = compact ? 10.0 : 14.0;
    return Container(
      height: compact ? 32 : 40,
      decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(compact ? Radii.row : 20)),
      child: Row(
        children: [
          SizedBox(width: side),
          Icon(LucideIcons.search, size: compact ? 14 : 16, color: c.inkSecondary),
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
              style: AppText.body.copyWith(color: c.ink),
              cursorColor: c.accent,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: widget.hint,
                hintStyle: AppText.body.copyWith(color: c.inkSecondary),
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
              semanticLabel: 'Clear',
              builder: (_, hover, _, _) => Padding(
                padding: EdgeInsets.all(compact ? 8 : 12),
                child: Icon(LucideIcons.x, size: compact ? 14 : 15, color: hover ? c.ink : c.inkSecondary),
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
      for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 8), children[i]],
    ],
  );
}
