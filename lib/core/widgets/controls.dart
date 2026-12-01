import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/type.dart';
import 'basics.dart';

/// A popup menu in a capsule whose arrow turns up while it is open (every popup in the app).
class SelectMenu<T> extends StatefulWidget {
  const SelectMenu({super.key, required this.options, required this.selected, required this.label, required this.onChanged, this.width, this.leading, this.enabled = true, this.footer});
  final List<T> options;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final double? width;
  final Widget? leading;
  final bool enabled;

  /// Extra menu entries after the options (for "New profile…").
  final List<PopupMenuEntry<T>>? footer;

  @override
  State<SelectMenu<T>> createState() => _SelectMenuState<T>();
}

class _SelectMenuState<T> extends State<SelectMenu<T>> {
  bool _open = false;
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Opacity(
      opacity: widget.enabled ? 1 : 0.45,
      child: PopupMenuButton<T>(
        enabled: widget.enabled,
        tooltip: '',
        padding: EdgeInsets.zero,
        position: PopupMenuPosition.under,
        offset: const Offset(0, 6),
        constraints: const BoxConstraints(minWidth: 160),
        onOpened: () => setState(() => _open = true),
        onCanceled: () => setState(() => _open = false),
        onSelected: (v) {
          setState(() => _open = false);
          widget.onChanged(v);
        },
        itemBuilder: (_) => [
          for (final o in widget.options)
            PopupMenuItem<T>(
              value: o,
              height: 36,
              child: Row(children: [
                SizedBox(width: 20, child: o == widget.selected ? Icon(LucideIcons.check, size: 14, color: c.accent) : null),
                const SizedBox(width: 6),
                Flexible(child: Text(widget.label(o), style: Type.body.copyWith(color: c.ink), overflow: TextOverflow.ellipsis)),
              ]),
            ),
          ...?widget.footer,
        ],
        child: MouseRegion(
          cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: AnimatedContainer(
          duration: kFast,
          width: widget.width,
          height: 32,
          padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
          // The hover is the control's own fill with the hover tint over it.
          decoration: BoxDecoration(
            color: Color.alphaBlend(widget.enabled && (_hover || _open) ? c.hover : Colors.transparent, c.control),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _open ? c.accent : Colors.transparent),
          ),
          child: Row(mainAxisSize: widget.width == null ? MainAxisSize.min : MainAxisSize.max, children: [
            if (widget.leading != null) ...[widget.leading!, const SizedBox(width: 6)],
            // A menu with a given width spreads: the label takes the room and the chevron sits at the end.
            if (widget.width == null)
              Flexible(child: Text(widget.label(widget.selected), style: Type.body.copyWith(color: c.ink), overflow: TextOverflow.ellipsis))
            else
              Expanded(child: Text(widget.label(widget.selected), style: Type.body.copyWith(color: c.ink), overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 4),
            AnimatedRotation(turns: _open ? 0.5 : 0, duration: kFast, child: Icon(LucideIcons.chevronDown, size: 15, color: c.inkSecondary)),
          ]),
        ),
        ),
      ),
    );
  }
}

/// Text tabs with a pill that slides to the chosen one (range control, dialog tabs).
class SegmentTabs<T> extends StatelessWidget {
  const SegmentTabs({super.key, required this.options, required this.selected, required this.label, required this.onChanged, this.expand = false});
  final List<T> options;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final i = options.indexOf(selected);
    final body = Stack(children: [
      // The moving pill sits under the labels; every cell has the same width.
      Positioned.fill(
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth / options.length;
          return Stack(children: [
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
          ]);
        }),
      ),
      Row(children: [
        for (final o in options)
          Expanded(
            child: Pressable(
              onTap: () => onChanged(o),
              semanticLabel: label(o),
              builder: (context, hover, pressed, focused) => Container(
                height: 28,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: AnimatedDefaultTextStyle(
                  duration: kFast,
                  style: (o == selected ? Type.bodyStrong : Type.body).copyWith(color: o == selected ? c.ink : c.inkSecondary),
                  child: Text(label(o), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ),
          ),
      ]),
    ]);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(11)),
      child: expand ? body : IntrinsicWidth(child: body),
    );
  }
}

/// The search button of the top bar: a round button that opens into a field.
class SearchToolbar extends StatefulWidget {
  const SearchToolbar({super.key, required this.value, required this.onChanged, required this.hint});
  final String value;
  final ValueChanged<String> onChanged;
  final String hint;

  @override
  State<SearchToolbar> createState() => _SearchToolbarState();
}

class _SearchToolbarState extends State<SearchToolbar> {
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
      width: _open ? (MediaQuery.sizeOf(context).width < 640 ? 190 : 220) : 34,
      height: 34,
      decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(17)),
      clipBehavior: Clip.antiAlias,
      child: _open
          ? Row(children: [
              const SizedBox(width: 11),
              Icon(LucideIcons.search, size: 15, color: c.inkSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: _ctl,
                  focusNode: _focus,
                  onChanged: widget.onChanged,
                  style: Type.body.copyWith(color: c.ink),
                  cursorColor: c.accent,
                  decoration: InputDecoration(isDense: true, border: InputBorder.none, hintText: widget.hint, hintStyle: Type.body.copyWith(color: c.inkSecondary)),
                ),
              ),
              Pressable(
                onTap: () {
                  _ctl.clear();
                  widget.onChanged('');
                  _focus.unfocus();
                  setState(() => _open = false);
                },
                semanticLabel: 'Clear',
                builder: (_, hover, _, _) => Padding(padding: const EdgeInsets.all(9), child: Icon(LucideIcons.x, size: 14, color: hover ? c.ink : c.inkSecondary)),
              ),
            ])
          : RoundButton(icon: LucideIcons.search, onPressed: _expand, tooltip: widget.hint.replaceAll('…', '')),
    );
  }
}

/// A group of top-bar buttons.
class ToolbarGroup extends StatelessWidget {
  const ToolbarGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 8), children[i]],
      ]);
}
