import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'basics.dart';
import 'drag_area.dart';

/// One line of an [AppMenuButton]'s menu.
sealed class MenuEntry<T> {
  const MenuEntry();
}

/// A choice. With [onTap] it is an action (it does not report [value]); [selected] shows the check.
class MenuOption<T> extends MenuEntry<T> {
  const MenuOption(this.value, this.label, {this.icon, this.tone, this.leading, this.selected = false, this.tintLabel = false, this.onTap});
  final T? value;
  final String label;
  final IconData? icon;
  final Color? tone;
  final Widget? leading;
  final bool selected;

  /// The name takes the [tone] too (a destructive choice), not only the icon.
  final bool tintLabel;
  final VoidCallback? onTap;
}

/// A title over a group of choices (a subscription's name over its servers).
class MenuHeader<T> extends MenuEntry<T> {
  const MenuHeader(this.text);
  final String text;
}

class MenuDivider<T> extends MenuEntry<T> {
  const MenuDivider();
}

/// A menu that opens under (or over, when there is no room below) its button: hover and hand cursor on every choice, headers, a
/// search field when the list is long, and a short fade. Replaces Material's popup menu, which has none of these.
class AppMenuButton<T> extends StatefulWidget {
  const AppMenuButton({super.key, required this.entries, required this.onSelected, required this.builder, this.enabled = true, this.minWidth = 190});
  final List<MenuEntry<T>> entries;
  final ValueChanged<T> onSelected;
  final Widget Function(BuildContext context, bool open, bool hover) builder;
  final bool enabled;
  final double minWidth;

  /// Lists with more choices than this get a search field.
  static const searchFrom = 8;

  @override
  State<AppMenuButton<T>> createState() => _AppMenuButtonState<T>();
}

class _AppMenuButtonState<T> extends State<AppMenuButton<T>> {
  final _link = LayerLink();
  OverlayEntry? _entry;
  bool _hover = false;

  bool get _open => _entry != null;

  @override
  void dispose() {
    if (_entry != null) DragGate.unblock();
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  void _close() {
    if (_entry != null) DragGate.unblock();
    _entry?.remove();
    _entry = null;
    if (mounted) setState(() {});
  }

  void _show() {
    if (!widget.enabled || _open) return;
    final box = context.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(Offset.zero), size = box.size, screen = MediaQuery.sizeOf(context);
    final below = screen.height - (at.dy + size.height) - 16, above = at.dy - 16;
    final up = below < 220 && above > below;
    final alignEnd = at.dx + size.width / 2 > screen.width / 2;
    final maxHeight = (up ? above : below).clamp(120.0, 420.0);
    final top = up ? (alignEnd ? Alignment.topRight : Alignment.topLeft) : (alignEnd ? Alignment.bottomRight : Alignment.bottomLeft);
    final bottom = up ? (alignEnd ? Alignment.bottomRight : Alignment.bottomLeft) : (alignEnd ? Alignment.topRight : Alignment.topLeft);
    final width = size.width > widget.minWidth ? size.width : widget.minWidth;
    _entry = OverlayEntry(
      builder: (_) => Stack(children: [
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _close, child: const SizedBox.expand())),
        CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: top,
          followerAnchor: bottom,
          offset: Offset(0, up ? -6 : 6),
          child: Align(
            alignment: bottom,
            child: _Panel<T>(
              entries: widget.entries,
              width: width,
              maxHeight: maxHeight,
              up: up,
              alignEnd: alignEnd,
              onClose: _close,
              onPick: (o) {
                _close();
                if (o.onTap != null) {
                  o.onTap!();
                } else {
                  widget.onSelected(o.value as T);
                }
              },
            ),
          ),
        ),
      ]),
    );
    Overlay.of(context).insert(_entry!);
    DragGate.block(); // the window does not start a drag while the menu is open
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => CompositedTransformTarget(
        link: _link,
        child: MouseRegion(
          cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.enabled ? _show : null,
            child: widget.builder(context, _open, _hover && widget.enabled),
          ),
        ),
      );
}

class _Panel<T> extends StatefulWidget {
  const _Panel({required this.entries, required this.width, required this.maxHeight, required this.up, required this.alignEnd, required this.onClose, required this.onPick});
  final List<MenuEntry<T>> entries;
  final double width, maxHeight;
  final bool up, alignEnd;
  final VoidCallback onClose;
  final ValueChanged<MenuOption<T>> onPick;

  @override
  State<_Panel<T>> createState() => _PanelState<T>();
}

class _PanelState<T> extends State<_Panel<T>> {
  final _query = TextEditingController();
  final _scope = FocusScopeNode();
  String _q = '';

  @override
  void initState() {
    super.initState();
    // `autofocus` is skipped when the page below already has the focus, so ask for it once the panel is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scope.requestFocus();
    });
  }

  bool get _searchable => widget.entries.whereType<MenuOption<T>>().where((o) => o.onTap == null).length > AppMenuButton.searchFrom;

  @override
  void dispose() {
    _scope.dispose();
    _query.dispose();
    super.dispose();
  }

  /// The entries that match the search: a header stays only with a match under it, dividers and actions only without a search.
  List<MenuEntry<T>> get _shown {
    if (_q.isEmpty) return widget.entries;
    final q = _q.toLowerCase(), out = <MenuEntry<T>>[];
    MenuHeader<T>? pending;
    for (final e in widget.entries) {
      switch (e) {
        case MenuHeader<T>():
          pending = e;
        case MenuOption<T>() when e.onTap == null && e.label.toLowerCase().contains(q):
          if (pending != null) out.add(pending);
          pending = null;
          out.add(e);
        default:
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final shown = _shown;
    final firstMatch = shown.whereType<MenuOption<T>>().firstOrNull;
    final panel = Material(
      type: MaterialType.transparency,
      // Its own focus scope: an overlay is not a route, and without a scope the focus would stay on the page below, which
      // would take the keys (and Escape) instead of the menu.
      child: FocusScope(
        node: _scope,
        onKeyEvent: (_, e) {
          if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape) {
            widget.onClose();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Container(
          width: widget.width,
          constraints: BoxConstraints(maxHeight: widget.maxHeight, maxWidth: 340),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.hairline),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_searchable)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                  child: AppField(
                    controller: _query,
                    hint: l.search,
                    autofocus: true,
                    onChanged: (v) => setState(() => _q = v.trim()),
                    onSubmitted: (_) {
                      if (firstMatch != null) widget.onPick(firstMatch);
                    },
                  ),
                ),
              Flexible(
                child: shown.isEmpty
                    ? Padding(padding: const EdgeInsets.all(16), child: Text(l.nothingFound, style: AppText.secondary.copyWith(color: c.inkSecondary)))
                    : ListView(shrinkWrap: true, padding: const EdgeInsets.all(6), children: [
                        for (final e in shown)
                          switch (e) {
                            MenuHeader<T>() => Padding(
                                padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                                child: Text(e.text, style: AppText.caption.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                            MenuDivider<T>() => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Container(height: 1, color: c.hairline)),
                            MenuOption<T>() => _Row<T>(option: e, onTap: () => widget.onPick(e)),
                          },
                      ]),
              ),
            ]),
          ),
        ),
      ),
    );
    // A short fade and a small grow from the corner the menu hangs on.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(
          scale: 0.96 + 0.04 * t,
          alignment: Alignment(widget.alignEnd ? 1 : -1, widget.up ? 1 : -1),
          child: child,
        ),
      ),
      child: panel,
    );
  }
}

class _Row<T> extends StatelessWidget {
  const _Row({required this.option, required this.onTap});
  final MenuOption<T> option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final o = option;
    final tone = o.tone ?? c.ink;
    return Pressable(
      onTap: onTap,
      semanticLabel: o.label,
      builder: (context, hover, pressed, focused) => Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: pressed ? c.control : (hover || focused ? c.hover : Colors.transparent), borderRadius: BorderRadius.circular(8)),
        child: Row(children: [
          SizedBox(width: 20, child: o.selected ? Icon(LucideIcons.check, size: 14, color: c.accent) : null),
          if (o.leading != null) ...[o.leading!, const SizedBox(width: 8)] else if (o.icon != null) ...[Icon(o.icon, size: 15, color: o.tone ?? c.inkSecondary), const SizedBox(width: 8)],
          Expanded(child: Text(o.label, style: AppText.body.copyWith(color: o.tintLabel ? tone : c.ink), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}
