import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'app_menu.dart' show SprMenuOpener, SprMenuTitle;
import 'basics.dart';
import 'controls.dart' show SprSelect;
import 'dialogs.dart';

/// The room a phone's page leaves at its end for the floating bottom bar (its height and margins).
const double kBottomBarRoom = 100;

/// A back button as [SprPageScaffold.leading]: its circle shows only under the pointer, so its chevron lines up with the content, not the
/// circle.
mixin SprBack on Widget {}

/// A page: a title with its buttons on top (a rule shows under it once the content scrolls) and the content below,
/// centered and at most [maxWidth] wide. Choosing the open page in the sidebar again scrolls it to the top.
class SprPageScaffold extends ConsumerStatefulWidget {
  const SprPageScaffold({super.key, this.title, this.actions, this.header, this.leading, required this.children, this.maxWidth = kListMax, this.centerVertically = false, this.empty, this.body, this.footer, this.titleOnScroll = false});

  final String? title;
  final Widget? actions;

  /// Replaces the title and the actions with one widget filling the header (a phone's Home).
  final Widget? header;

  /// The button before the title (back). A phone's header puts the title in the middle, this on its left and the actions on its right.
  final Widget? leading;
  final List<Widget> children;
  final double maxWidth;

  /// Home: the content sits in the middle of the window's height when it is shorter than the window.
  final bool centerVertically;

  /// Sits in the middle of the room left under [children]: what a page says when its list is empty.
  final Widget? empty;

  /// Takes all the room under the title and scrolls by itself, in place of [children] and [empty].
  final Widget? body;

  /// Under the content and always in reach: a phone's page that has no navigation bar.
  final Widget? footer;

  /// The content starts with a large heading of its own: [title] fades in once that has scrolled away.
  final bool titleOnScroll;

  @override
  ConsumerState<SprPageScaffold> createState() => _SprPageScaffoldState();
}

class _SprPageScaffoldState extends ConsumerState<SprPageScaffold> {
  final _scroll = ScrollController();
  bool _scrolled = false;

  /// The large heading at the top of the content is out of sight.
  bool _past = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final s = _scroll.hasClients && _scroll.offset > 2;
      final past = _scroll.hasClients && _scroll.offset > 40;
      if (s != _scrolled || (widget.titleOnScroll && past != _past)) {
        setState(() {
          _scrolled = s;
          _past = past;
        });
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// The top bar's buttons are icons, with a circle only under the pointer.
  static Widget? _quiet(Widget? w, [AlignmentGeometry at = AlignmentDirectional.center]) => w == null ? null : SprQuietButtons(alignment: at, child: w);

  /// The title in the middle of the screen, whatever is at each end; it moves aside only for buttons that would cover it.
  /// Its icons, not their larger touch areas, line up with the content's edges; a chevron is narrower than the others, so its area
  /// starts further out.
  Widget _centeredHeader(AppColors c) {
    Widget? end(Widget? w, EdgeInsetsDirectional inset, AlignmentGeometry at) => w == null ? null : Padding(padding: inset, child: Center(widthFactor: 1, child: _quiet(w, at)));
    return NavigationToolbar(
      leading: end(widget.leading, EdgeInsetsDirectional.only(start: widget.leading is SprBack ? 0 : _edge), AlignmentDirectional.centerStart),
      middle: widget.title == null
          ? null
          // A long one at a large text size gets smaller before it is cut.
          : FittedBox(fit: BoxFit.scaleDown, child: _title(c)),
      trailing: end(widget.actions, const EdgeInsetsDirectional.only(end: _edge), AlignmentDirectional.centerEnd),
      middleSpacing: Space.s,
    );
  }

  /// From the window's side to a bar button's circle: its icon is then at the page's edge.
  static const _edge = Space.tight;

  Widget _title(AppColors c) {
    final text = Text(widget.title!, style: context.t.title.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis);
    if (!widget.titleOnScroll) return text;
    return AnimatedOpacity(opacity: _past ? 1 : 0, duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium, child: text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    ref.listen(scrollTopProvider, (_, _) {
      if (_scroll.hasClients) _scroll.animateTo(0, duration: Motion.medium, curve: Curves.easeOutCubic);
    });
    final hasHeader = widget.title != null || widget.actions != null || widget.header != null;
    final compact = context.isCompact;
    final gutter = compact ? Space.l : Space.xl;
    return Column(
      children: [
        if (hasHeader)
          Container(
            // A wide window has room above the title (the traffic lights sit beside it), so the title is not up against the edge.
            height: 76,
            // A phone's centered title is centered on the screen: the insets of its ends are their own.
            padding: compact && widget.header == null
                ? const EdgeInsets.only(top: Space.l)
                : EdgeInsetsDirectional.only(start: compact ? _edge : (widget.leading is SprBack ? Space.m : gutter), end: compact ? _edge : Space.l, top: compact ? Space.l : Space.m),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: _scrolled ? c.hairline : Colors.transparent)),
            ),
            // Only the title's side drags the window: the buttons on the other side must stay buttons.
            child:
                _quiet(widget.header) ??
                (compact
                    ? _centeredHeader(c)
                    : Row(
                        children: [
                          if (widget.leading != null) Padding(padding: const EdgeInsetsDirectional.only(end: Space.xs), child: _quiet(widget.leading)),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: widget.title == null
                                  ? const SizedBox.expand()
                                  : _title(c),
                            ),
                          ),
                          if (widget.actions != null) _quiet(widget.actions, AlignmentDirectional.centerEnd)!,
                        ],
                      )),
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final side = ((box.maxWidth - widget.maxWidth) / 2).clamp(gutter, double.infinity);
              // The bar sits above the system navigation bar (or gesture area), so the room is that much taller.
              final bottomRoom = widget.footer != null ? Space.l : kBottomBarRoom + MediaQuery.viewPaddingOf(context).bottom;
              if (widget.body case final body?) return body;
              return CustomScrollView(
                controller: _scroll,
                slivers: [
                  if (widget.centerVertically)
                    // Not `SliverFillRemaining`: it asks for intrinsic sizes, which a `LayoutBuilder` below (Home) cannot give.
                    SliverToBoxAdapter(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: Align(
                          child: Padding(
                            // On a wide window the content starts level with the sidebar panel's top (the 10 px strip above is the panel's margin) and ends level
                            // with its bottom (10 px), so when it scrolls its first card lines up with the panel.
                            padding: EdgeInsets.fromLTRB(side, compact ? Space.l : 10, side, compact ? bottomRoom : 10),
                            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: widget.children),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(side, Space.s, side, widget.empty != null ? 0 : (compact ? bottomRoom : Space.xxl)),
                      sliver: SliverList.list(children: widget.children),
                    ),
                  if (widget.empty case final empty? when !widget.centerVertically)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(side, 0, side, MediaQuery.viewPaddingOf(context).bottom),
                        child: Center(child: empty),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (widget.footer case final footer?)
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, Space.s, gutter, Space.m + MediaQuery.viewPaddingOf(context).bottom),
            child: SizedBox(width: double.infinity, child: footer),
          ),
      ],
    );
  }
}

/// A group of settings: a small title over a panel of rows.
class SprSection extends StatelessWidget {
  const SprSection({super.key, this.title, this.action, required this.children, this.footer, this.gap = Space.xl, this.boxed = true});

  final String? title;

  /// At the end of the title's line: a small button for all the rows.
  final Widget? action;
  final List<Widget> children;
  final String? footer;

  /// The room under it, for the next one (none at the end of a dialog).
  final double gap;

  /// False in a dialog, which is a box already: the rows start at its title's edge, with no lines between them.
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // A row that a switch above it shows or hides slides in or out.
    final rows = AnimatedSize(
      duration: Motion.fast,
      alignment: Alignment.topCenter,
      clipBehavior: boxed ? Clip.hardEdge : Clip.none,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0 && boxed) const SprHairline(indent: Space.l), children[i]],
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: EdgeInsets.only(bottom: action == null ? Space.s : Space.xs),
              child: Row(children: [
                Expanded(child: Text(title!, style: context.t.labelStrong.copyWith(color: c.inkSecondary))),
                ?action,
              ]),
            ),
          if (boxed) SprPanel(child: rows) else _RowEdge(child: rows),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: Text(footer!, style: context.t.label.copyWith(color: c.inkSecondary)),
            ),
        ],
      ),
    );
  }
}

/// Rows below have no room of their own at the sides.
class _RowEdge extends InheritedWidget {
  const _RowEdge({required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_RowEdge>() != null;

  @override
  bool updateShouldNotify(_RowEdge old) => false;
}

/// A label on the left, its control on the right. In a narrow row (a phone) the control goes under the label, full width
/// (`stack`), so a long title is never squeezed; a switch stays on the right (`stack: false`).
class SprFormRow extends StatelessWidget {
  const SprFormRow({super.key, required this.title, this.subtitle, this.trailing, this.onTap, this.icon, this.stack = true, this.beside = false, this.fade = false, this.subtitleLines, this.opensMenu = false});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Widget? icon;
  final bool stack;

  /// The control stays on the right even in a narrow row, with the subtitle still under the title (a short control, like a button).
  final bool beside;

  /// Title and subtitle cross-fade when they change.
  final bool fade;

  /// A tap on the row opens the dropdown somewhere in [trailing]; a [SprSelect] on its own needs no saying.
  final bool opensMenu;

  /// Cuts the subtitle to this many lines, with an ellipsis (an address).
  final int? subtitleLines;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    // A phone: a switch or a dropdown sits beside the title, and the help text is behind an info icon after it.
    final phone = context.isCompact && (trailing is SprSelect || trailing is SprRowValue || (!stack && trailing != null));
    final help = phone && subtitle != null;
    final control = trailing;
    final opener = onTap == null && (opensMenu || (control is SprSelect && control.enabled)) ? SprMenuOpener() : null;
    final tap = onTap ?? (opener == null ? null : () => opener.open?.call());
    final name = fade ? SprFadeText(title, style: context.t.body.copyWith(color: c.ink)) : Text(title, style: context.t.body.copyWith(color: c.ink));
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The info icon follows the title, so the controls of all rows end on one line.
        if (help)
          Row(children: [
            Flexible(child: name),
            SprPressable(
              onTap: () => showAppDialog<void>(
                context,
                (ctx) => SprDialog(
                  title: title,
                  actions: [SprButton(l.close, onPressed: () => Navigator.pop(ctx))],
                  child: Text(subtitle!, style: context.t.body.copyWith(color: c.inkSecondary)),
                ),
              ),
              semanticLabel: title,
              ring: Radii.row, builder: (_, hover, _, _) => Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(Space.s, 14, 20, 14), // 44 by 44, the icon near the name
                child: Icon(LucideIcons.info, size: IconSize.m, color: hover ? c.ink : c.inkSecondary),
              ),
            ),
          ])
        else
          name,
        if (subtitle != null && !help)
          Padding(
            padding: const EdgeInsets.only(top: Space.hair),
            child: fade
                ? SprFadeText(subtitle!, style: context.t.label.copyWith(color: c.inkSecondary))
                : Text(subtitle!, style: context.t.label.copyWith(color: c.inkSecondary), maxLines: subtitleLines, overflow: subtitleLines == null ? null : TextOverflow.ellipsis),
          ),
      ],
    );
    final edge = _RowEdge.of(context);
    final row = LayoutBuilder(
      builder: (context, box) {
        final stacked = !phone && stack && !beside && trailing != null && trailing is! SprSelect && box.maxWidth < 480;
        return Container(
          constraints: BoxConstraints(minHeight: context.controls.row),
          // The info icon has room of its own around it.
          padding: EdgeInsets.symmetric(horizontal: edge ? 0 : Space.l, vertical: help ? Space.xs : Space.s),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        if (icon != null) ...[icon!, const SizedBox(width: Space.m)],
                        Expanded(child: texts),
                      ],
                    ),
                    const SizedBox(height: Space.s),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SprMenuTitle(title: title, opener: opener, child: trailing!),
                    ),
                  ],
                )
              : Row(
                  children: [
                    if (icon != null) ...[icon!, const SizedBox(width: Space.m)],
                    Expanded(child: texts),
                    if (trailing != null) ...[const SizedBox(width: Space.m), SprMenuTitle(title: title, opener: opener, child: trailing!)],
                  ],
                ),
        );
      },
    );
    if (tap == null) return row;
    return SprPressable(
      onTap: tap,
      builder: (context, hover, _, focused) => focusRing(context, focused, edge
          ? SprRowHighlight(on: hover, inset: 2, child: row)
          : AnimatedContainer(duration: Motion.fast, color: hover ? c.hover : Colors.transparent, child: row)),
    );
  }
}

/// A row with a switch; the whole row is the switch.
class SprToggleRow extends StatelessWidget {
  const SprToggleRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged, this.enabled = true});

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : 0.5,
    child: SprFormRow(
      title: title,
      subtitle: subtitle,
      onTap: enabled ? () => onChanged(!value) : null,
      stack: false,
      trailing: IgnorePointer(
        child: SprSwitch(value: value, onChanged: enabled ? onChanged : null, label: title, inRow: true),
      ),
    ),
  );
}

/// Set on a phone, where General, Advanced and About are one "Settings" page with tabs: the tab pages then give only their content
/// (the host has the title and the tabs, and slides the content when the tab changes).
class SprSettingsEmbed extends InheritedWidget {
  const SprSettingsEmbed({super.key, required super.child});

  static bool of(BuildContext context) => context.getInheritedWidgetOfExactType<SprSettingsEmbed>() != null;

  @override
  bool updateShouldNotify(SprSettingsEmbed old) => false;
}

/// A settings tab page: the whole page on a wide window, only its content inside the phone's Settings page.
Widget settingsPage(BuildContext context, {required String title, required List<Widget> children}) =>
    SprSettingsEmbed.of(context) ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children) : SprPageScaffold(title: title, children: children);
