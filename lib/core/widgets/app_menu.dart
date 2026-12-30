import 'dart:async';

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'basics.dart';
import 'controls.dart' show SprSearchField;

/// The name a menu below it gets as the title of its phone sheet unless it is given one (a settings row gives its own title).
class SprMenuTitle extends InheritedWidget {
  const SprMenuTitle({super.key, required this.title, this.opener, required super.child});
  final String title;

  /// Set when a tap anywhere on the row opens the menu.
  final SprMenuOpener? opener;

  static String? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SprMenuTitle>()?.title;

  @override
  bool updateShouldNotify(SprMenuTitle old) => title != old.title || opener != old.opener;
}

/// Lets a settings row open the dropdown inside it: the dropdown puts its own [open] here.
class SprMenuOpener {
  VoidCallback? open;
}

/// One line of an [SprMenuButton]'s menu.
sealed class SprMenuEntry<T> {
  const SprMenuEntry();
}

/// A choice. With [onTap] it is an action (it does not report [value]); [selected] shows the check.
class SprMenuOption<T> extends SprMenuEntry<T> {
  const SprMenuOption(this.value, this.label, {this.subtitle, this.icon, this.tone, this.leading, this.badge, this.selected = false, this.tintLabel = false, this.onTap, this.actions = const []});
  final T? value;
  final String label;

  /// A smaller line under the name (an address).
  final String? subtitle;
  final IconData? icon;
  final Color? tone;
  final Widget? leading;

  /// A word at the row's end (a warning about this choice).
  final ({String text, Color tone})? badge;
  final bool selected;

  /// The name takes the [tone] too (a destructive choice), not only the icon.
  final bool tintLabel;
  final VoidCallback? onTap;

  /// What can be done to this choice (rename, delete), at the row's end: an icon on a phone, an icon and its name on a wider screen.
  final List<SprMenuAction> actions;
}

/// An action at the end of a menu row. Choosing it closes the menu, like an action row.
class SprMenuAction {
  const SprMenuAction(this.icon, this.label, this.onTap, {this.tone});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? tone;
}

/// A title over a group of choices (a subscription's name over its servers).
class SprMenuHeader<T> extends SprMenuEntry<T> {
  const SprMenuHeader(this.text);
  final String text;
}

class SprMenuDivider<T> extends SprMenuEntry<T> {
  const SprMenuDivider();
}

/// A menu's choices as a sheet from the bottom, as a phone shows them; also what a long press on a row opens.
Future<void> showSprMenuSheet<T>(
  BuildContext context,
  List<SprMenuEntry<T>> entries, {
  String? title,
  ValueChanged<T>? onSelected,
  Widget Function(BuildContext sheet)? sheetAction,
}) async {
  final screen = MediaQuery.sizeOf(context);
  final c = context.c;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: c.surface,
    barrierColor: AppColors.barrier,
    shape: RoundedRectangleBorder(borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.hero)), side: BorderSide(color: c.hairline)),
    builder: (sheet) => SafeArea(
      child: Padding(
        // The keyboard of the search field pushes the sheet up.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SprSheetHandle(),
          if (title != null || sheetAction != null)
            Padding(
              padding: EdgeInsets.fromLTRB(Space.xl, Space.s, sheetAction != null ? Space.m : Space.xl, Space.s),
              child: Row(children: [
                Expanded(child: Text(title ?? '', style: context.t.heading.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (sheetAction != null) sheetAction(sheet),
              ]),
            ),
          Flexible(
            child: _Panel<T>(
              entries: entries,
              width: double.infinity,
              maxHeight: screen.height * 0.7,
              up: false,
              alignEnd: false,
              sheet: true,
              onClose: () => Navigator.pop(sheet),
              onPick: (o) {
                Navigator.pop(sheet);
                if (o.onTap != null) {
                  o.onTap!();
                } else {
                  onSelected?.call(o.value as T);
                }
              },
            ),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    ),
  );
}

/// A menu's choices at a point (a right click), kept inside the window: it opens toward the end and down, and turns back where there
/// is no room.
Future<void> showSprMenuAt<T>(BuildContext context, Offset at, List<SprMenuEntry<T>> entries, {ValueChanged<T>? onSelected, double width = 220}) {
  final done = Completer<void>();
  // The keyboard's place goes back to where it was (the row the menu key was pressed on).
  final back = FocusManager.instance.primaryFocus;
  late final OverlayEntry entry;
  void close() {
    if (done.isCompleted) return;
    entry.remove();
    done.complete();
    if (back != null && back.context != null) back.requestFocus();
  }

  final screen = MediaQuery.sizeOf(context);
  // Rows with actions (a round icon each) need room beside the name, as in a menu under its button.
  final actions = entries.whereType<SprMenuOption<T>>().fold(0, (n, o) => o.actions.length > n ? o.actions.length : n);
  if (190.0 + actions * 40 > width) width = 190.0 + actions * 40;
  entry = OverlayEntry(
    builder: (_) => Stack(children: [
      Positioned.fill(
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: close, onSecondaryTap: close, child: const SizedBox.expand()),
      ),
      CustomSingleChildLayout(
        delegate: _AtPoint(at),
        child: _Panel<T>(
          entries: entries,
          width: width,
          maxHeight: (screen.height - 16).clamp(120.0, 420.0),
          up: false,
          alignEnd: false,
          onClose: close,
          onPick: (o) {
            close();
            if (o.onTap != null) {
              o.onTap!();
            } else {
              onSelected?.call(o.value as T);
            }
          },
        ),
      ),
    ]),
  );
  Overlay.of(context).insert(entry);
  return done.future;
}

class _AtPoint extends SingleChildLayoutDelegate {
  const _AtPoint(this.at);
  final Offset at;
  static const _margin = 8.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => constraints.loosen().deflate(const EdgeInsets.all(_margin));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = at.dx + child.width > size.width - _margin ? at.dx - child.width : at.dx;
    final y = at.dy + child.height > size.height - _margin ? at.dy - child.height : at.dy;
    double fit(double v, double room) => v.clamp(_margin, room < _margin ? _margin : room);
    return Offset(fit(x, size.width - child.width - _margin), fit(y, size.height - child.height - _margin));
  }

  @override
  bool shouldRelayout(_AtPoint old) => old.at != at;
}

/// A row's menu, opened from the row itself: a right click at the pointer on a wider screen, a long press as a sheet on a phone, and
/// the menu key or Shift+F10 while the row has the keyboard focus (under the row then). Screen readers get it as an action of the row.
class SprContextMenu<T> extends StatelessWidget {
  const SprContextMenu({super.key, required this.entries, required this.child, this.title, this.onSelected, this.sheetAction, this.menuWidth = 220});
  final List<SprMenuEntry<T>> entries;
  final String? title;
  final ValueChanged<T>? onSelected;

  /// A phone sheet's button in its top right corner, as `SprMenuButton.sheetAction`.
  final Widget Function(BuildContext sheet)? sheetAction;
  final double menuWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Without choices nothing opens, but the tree stays the same: a row whose menu empties (a phone's edit mode) keeps its state,
    // and its animations run.
    final has = entries.any((e) => e is SprMenuOption<T>);
    final phone = context.isCompact;
    void sheet() => showSprMenuSheet<T>(context, entries, title: title, onSelected: onSelected, sheetAction: sheetAction);
    void atRow() {
      if (phone) return sheet();
      final box = context.findRenderObject()! as RenderBox;
      showSprMenuAt<T>(context, box.localToGlobal(Offset(context.isRtl ? box.size.width : 0, box.size.height)), entries, onSelected: onSelected, width: menuWidth);
    }

    return Semantics(
      customSemanticsActions: has ? {CustomSemanticsAction(label: AppL10n.of(context).more): atRow} : null,
      child: CallbackShortcuts(
        bindings: {
          if (has) const SingleActivator(LogicalKeyboardKey.contextMenu): atRow,
          if (has) const SingleActivator(LogicalKeyboardKey.f10, shift: true): atRow,
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onSecondaryTapUp: phone || !has ? null : (d) => showSprMenuAt<T>(context, d.globalPosition, entries, onSelected: onSelected, width: menuWidth),
          onLongPress: phone && has
              ? () {
                  HapticFeedback.mediumImpact();
                  sheet();
                }
              : null,
          child: child,
        ),
      ),
    );
  }
}

/// A menu that opens under (or over, when there is no room below) its button: hover and hand cursor on every choice, headers, a
/// search field when the list is long, and a short fade. Replaces Material's popup menu, which has none of these.
class SprMenuButton<T> extends StatefulWidget {
  const SprMenuButton({super.key, required this.entries, required this.onSelected, required this.builder, this.enabled = true, this.minWidth = 190, this.title, this.sheetAction, this.radius = 16});
  final List<SprMenuEntry<T>> entries;
  final ValueChanged<T> onSelected;
  final Widget Function(BuildContext context, bool open, bool hover) builder;
  final bool enabled;
  final double minWidth;

  /// The heading of the phone sheet; without one, the settings row the menu sits in gives its title.
  final String? title;

  /// A phone sheet's button in its top right corner (an info button), given the sheet's context.
  final Widget Function(BuildContext sheet)? sheetAction;

  /// The button's corners, for the line around it while it has the keyboard's focus.
  final double radius;

  /// Lists with more choices than this get a search field.
  static const searchFrom = 8;

  @override
  State<SprMenuButton<T>> createState() => _SprMenuButtonState<T>();
}

class _SprMenuButtonState<T> extends State<SprMenuButton<T>> {
  final _link = LayerLink();
  OverlayEntry? _entry;
  bool _hover = false, _focused = false;

  /// Where the keyboard was before the menu took it.
  FocusNode? _back;

  bool get _open => _entry != null;

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  void _close() {
    _entry?.remove();
    _entry = null;
    if (!mounted) return;
    setState(() {});
    if (_back?.context != null) _back!.requestFocus();
    _back = null;
  }

  /// A phone: the choices are a sheet from the bottom, not a menu hanging off a small button.
  Future<void> _showSheet() =>
      showSprMenuSheet<T>(context, widget.entries, title: widget.title ?? SprMenuTitle.of(context), onSelected: widget.onSelected, sheetAction: widget.sheetAction);

  void _show() {
    if (!widget.enabled || _open) return;
    if (context.isCompact) {
      _showSheet();
      return;
    }
    final box = context.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(Offset.zero), size = box.size, screen = MediaQuery.sizeOf(context);
    final below = screen.height - (at.dy + size.height) - 16, above = at.dy - 16;
    final up = below < 220 && above > below;
    final alignEnd = at.dx + size.width / 2 > screen.width / 2;
    final maxHeight = (up ? above : below).clamp(120.0, 420.0);
    final top = up ? (alignEnd ? Alignment.topRight : Alignment.topLeft) : (alignEnd ? Alignment.bottomRight : Alignment.bottomLeft);
    final bottom = up ? (alignEnd ? Alignment.bottomRight : Alignment.bottomLeft) : (alignEnd ? Alignment.topRight : Alignment.topLeft);
    // Rows with actions (a round icon each) need room beside the name.
    final actions = widget.entries.whereType<SprMenuOption<T>>().fold(0, (n, o) => o.actions.length > n ? o.actions.length : n);
    final least = widget.minWidth + actions * 40;
    final width = size.width > least ? size.width : least;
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
    _back = FocusManager.instance.primaryFocus;
    Overlay.of(context).insert(_entry!);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // In a row that opens it, the row is what the keyboard reaches.
    final opener = context.dependOnInheritedWidgetOfExactType<SprMenuTitle>()?.opener;
    opener?.open = _show;
    return CompositedTransformTarget(
      link: _link,
      child: Semantics(
        button: true,
        enabled: widget.enabled,
        child: FocusableActionDetector(
          enabled: widget.enabled && opener == null,
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _show())},
          child: MouseRegion(
            cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
            onEnter: (_) => setState(() => _hover = true),
            onExit: (_) => setState(() => _hover = false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.enabled ? _show : null,
              child: ExcludeFocus(child: focusRing(context, _focused, widget.builder(context, _open, _hover && widget.enabled), radius: widget.radius)),
            ),
          ),
        ),
      ),
    );
  }
}

class _Panel<T> extends StatefulWidget {
  const _Panel({required this.entries, required this.width, required this.maxHeight, required this.up, required this.alignEnd, required this.onClose, required this.onPick, this.sheet = false});
  final List<SprMenuEntry<T>> entries;
  final double width, maxHeight;
  final bool up, alignEnd;

  /// In a bottom sheet: no frame of its own, full width, taller rows.
  final bool sheet;
  final VoidCallback onClose;
  final ValueChanged<SprMenuOption<T>> onPick;

  @override
  State<_Panel<T>> createState() => _PanelState<T>();
}

class _PanelState<T> extends State<_Panel<T>> {
  final _scope = FocusScopeNode();
  final _scroll = ScrollController();
  String _q = '';

  @override
  void initState() {
    super.initState();
    // `autofocus` is skipped when the page below already has the focus, so ask for it once the panel is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scope.requestFocus();
      _showChosen();
    });
  }

  /// A long list opens at the chosen one, not at its start.
  void _showChosen() {
    final at = widget.entries.indexWhere((e) => e is SprMenuOption<T> && e.selected);
    if (at < 0 || !_scroll.hasClients) return;
    double height(SprMenuEntry<T> e) => switch (e) {
          SprMenuHeader<T>() => 30,
          SprMenuDivider<T>() => 9,
          SprMenuOption<T>() => _Row.heightOf(e, widget.sheet),
        };
    final p = _scroll.position, over = widget.entries.take(at).fold(0.0, (h, e) => h + height(e));
    if (over + 60 > p.viewportDimension) p.jumpTo((over - p.viewportDimension / 2).clamp(0, p.maxScrollExtent));
  }

  bool get _searchable => widget.entries.whereType<SprMenuOption<T>>().where((o) => o.onTap == null).length > SprMenuButton.searchFrom;

  @override
  void dispose() {
    _scope.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The entries that match the search: a header stays only with a match under it, dividers and actions only without a search.
  List<SprMenuEntry<T>> get _shown {
    if (_q.isEmpty) return widget.entries;
    final q = _q.toLowerCase(), out = <SprMenuEntry<T>>[];
    SprMenuHeader<T>? pending;
    for (final e in widget.entries) {
      switch (e) {
        case SprMenuHeader<T>():
          pending = e;
        case SprMenuOption<T>() when e.onTap == null && e.label.toLowerCase().contains(q):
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
    final firstMatch = shown.whereType<SprMenuOption<T>>().firstOrNull;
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
          // The arrows walk the choices, from the search field too.
          if (e is! KeyUpEvent && (e.logicalKey == LogicalKeyboardKey.arrowDown || e.logicalKey == LogicalKeyboardKey.arrowUp)) {
            final from = _scope.focusedChild ?? _scope;
            e.logicalKey == LogicalKeyboardKey.arrowDown ? from.nextFocus() : from.previousFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Container(
          width: widget.width,
          constraints: BoxConstraints(maxHeight: widget.maxHeight, maxWidth: widget.sheet ? double.infinity : 340),
          decoration: widget.sheet
              ? null
              : BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(Radii.panel),
                  border: Border.all(color: c.hairline),
                  boxShadow: Shadows.floating,
                ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.panel),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_searchable)
                Padding(
                  // On a computer the search is a row's size, its icon over the rows' icons; a phone's sheet keeps a finger's size.
                  padding: widget.sheet ? const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.xs) : const EdgeInsets.fromLTRB(Space.tight, Space.tight, Space.tight, 0),
                  child: SprSearchField(
                    compact: !widget.sheet,
                    value: '',
                    hint: l.search,
                    autofocus: !widget.sheet,
                    onChanged: (v) => setState(() => _q = v.trim()),
                    onSubmitted: (_) {
                      if (firstMatch != null) widget.onPick(firstMatch);
                    },
                  ),
                ),
              Flexible(
                child: shown.isEmpty
                    ? Padding(padding: const EdgeInsets.all(16), child: Text(l.nothingFound, style: context.t.label.copyWith(color: c.inkSecondary)))
                    : ListView(controller: _scroll, shrinkWrap: true, padding: widget.sheet ? const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.tight) : const EdgeInsets.all(Space.tight), children: [
                        for (final e in shown)
                          switch (e) {
                            SprMenuHeader<T>() => Padding(
                                padding: const EdgeInsets.fromLTRB(Space.s, Space.s, Space.s, Space.xs),
                                child: Text(e.text, style: context.t.labelStrong.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                            SprMenuDivider<T>() => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Container(height: 1, color: c.hairline)),
                            SprMenuOption<T>() => _Row<T>(
                                option: e,
                                tall: widget.sheet,
                                onTap: () => widget.onPick(e),
                                onAction: (a) => widget.onPick(SprMenuOption<T>(null, a.label, onTap: a.onTap)),
                              ),
                          },
                      ]),
              ),
            ]),
          ),
        ),
      ),
    );
    // A short fade and a small grow from the corner the menu hangs on.
    if (widget.sheet) return panel;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.of(context).disableAnimations ? Duration.zero : Motion.fast,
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
  const _Row({required this.option, required this.onTap, required this.onAction, this.tall = false});
  final SprMenuOption<T> option;
  final bool tall;

  final VoidCallback onTap;
  final ValueChanged<SprMenuAction> onAction;

  static double heightOf(SprMenuOption<Object?> o, bool tall) => o.subtitle == null ? (tall ? 48 : 36) : (tall ? 58 : 50);

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final o = option;
    final tone = o.tone ?? c.ink;
    final name = o.selected ? context.t.bodyStrong : context.t.body;
    return SprPressable(
      onTap: onTap,
      semanticLabel: o.badge == null ? o.label : '${o.label}, ${o.badge!.text}',
      builder: (context, hover, pressed, focused) => Container(
        height: heightOf(o, tall) + name.growth(context) + (o.subtitle == null ? 0 : context.t.label.growth(context)),
        padding: const EdgeInsets.symmetric(horizontal: Space.s),
        decoration: BoxDecoration(color: pressed ? c.control : (hover || focused ? c.hover : Colors.transparent), borderRadius: BorderRadius.circular(Radii.row)),
        child: Row(children: [
          if (o.leading != null) ...[o.leading!, SizedBox(width: tall ? Space.m : Space.s)] else if (o.icon != null) ...[Icon(o.icon, size: IconSize.m, color: o.tone ?? c.inkSecondary), SizedBox(width: tall ? Space.m : Space.s)],
          Expanded(
            child: o.subtitle == null
                ? Text(o.label, style: name.copyWith(color: o.tintLabel ? tone : c.ink), maxLines: 1, overflow: TextOverflow.ellipsis)
                : Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(o.label, style: name.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(o.subtitle!, style: context.t.label.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
          ),
          if (o.badge case final b?) Padding(padding: const EdgeInsetsDirectional.only(start: Space.s), child: SprPill(b.text, tone: b.tone)),
          // The check is at the end, so every name starts on one line, the title's.
          if (o.selected) Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: Icon(LucideIcons.check, size: IconSize.m, color: c.accent)),
          for (final a in o.actions) ...[const SizedBox(width: 4), _ActionChip(a, large: tall, onTap: () => onAction(a))],
        ]),
      ),
    );
  }
}

/// A row's action: a round icon button, its name in a tooltip (names beside a row's own did not fit). Larger on a phone.
class _ActionChip extends StatelessWidget {
  const _ActionChip(this.action, {required this.large, required this.onTap});
  final SprMenuAction action;
  final bool large;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final side = large ? 44.0 : 28.0;
    return Tooltip(
      message: action.label,
      child: SprPressable(
        onTap: onTap,
        semanticLabel: action.label,
        ring: Radii.row, builder: (context, hover, pressed, _) => AnimatedContainer(
          duration: Motion.fast,
          width: side,
          height: side,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: pressed ? c.control : (hover ? c.hover : Colors.transparent), shape: BoxShape.circle),
          child: Icon(action.icon, size: IconSize.m, color: action.tone ?? c.inkSecondary),
        ),
      ),
    );
  }
}

