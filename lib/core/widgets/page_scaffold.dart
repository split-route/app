import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'basics.dart';

/// The room a phone's page leaves at its end for the floating bottom bar (its height and margins).
const double kBottomBarRoom = 100;

/// A page: a title with its buttons on top (a rule shows under it once the content scrolls) and the content below,
/// centered and at most 860 wide. Choosing the open page in the sidebar again scrolls it to the top.
class PageScaffold extends ConsumerStatefulWidget {
  const PageScaffold({
    super.key,
    this.title,
    this.actions,
    required this.children,
    this.maxWidth = 860,
    this.centerVertically = false,
  });

  final String? title;
  final Widget? actions;
  final List<Widget> children;
  final double maxWidth;

  /// Home: the content sits in the middle of the window's height when it is shorter than the window.
  final bool centerVertically;

  @override
  ConsumerState<PageScaffold> createState() => _PageScaffoldState();
}

class _PageScaffoldState extends ConsumerState<PageScaffold> {
  final _scroll = ScrollController();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final s = _scroll.hasClients && _scroll.offset > 2;
      if (s != _scrolled) setState(() => _scrolled = s);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    ref.listen(scrollTopProvider, (_, _) {
      if (_scroll.hasClients)
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
    });
    final hasHeader = widget.title != null || widget.actions != null;
    final compact = context.isCompact;
    final gutter = compact ? 16.0 : 24.0;
    return Column(children: [
      if (hasHeader)
        Container(
          // A wide window has room above the title (the traffic lights sit beside it), so the title is not up against the edge.
          height: 76,
          padding: EdgeInsetsDirectional.only(
            start: compact ? 16 : 28,
            end: compact ? 12 : 20,
            top: compact ? 16 : 14,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: _scrolled ? c.hairline : Colors.transparent,
              ),
            ),
          ),
          // Only the title's side drags the window: the buttons on the other side must stay buttons.
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: widget.title == null
                      ? const SizedBox.expand()
                      : Text(
                          widget.title!,
                          style: AppText.title.copyWith(color: c.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ),
              if (widget.actions != null) widget.actions!,
            ],
          ),
        ),
      Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final side = ((box.maxWidth - widget.maxWidth) / 2).clamp(
                gutter,
                double.infinity,
              );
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
                            padding: EdgeInsets.fromLTRB(
                              side,
                              compact ? 16 : 10,
                              side,
                              compact ? kBottomBarRoom : 10,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: widget.children,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        side,
                        8,
                        side,
                        compact ? kBottomBarRoom : 32,
                      ),
                      sliver: SliverList.list(children: widget.children),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A group of settings: a small title over a panel of rows.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    this.title,
    required this.children,
    this.footer,
  });

  final String? title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
              child: Text(
                title!,
                style: AppText.secondary.copyWith(
                  color: c.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Panel(
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const Hairline(indent: 16),
                  children[i],
                ],
              ],
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, top: 8),
              child: Text(
                footer!,
                style: AppText.secondary.copyWith(color: c.inkSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

/// A label on the left, its control on the right. In a narrow row (a phone) the control goes under the label, full width
/// (`stack`), so a long title is never squeezed; a switch stays on the right (`stack: false`).
class FormRow extends StatelessWidget {
  const FormRow({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.icon,
    this.stack = true,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Widget? icon;
  final bool stack;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppText.body.copyWith(color: c.ink)),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle!,
              style: AppText.secondary.copyWith(color: c.inkSecondary),
            ),
          ),
      ],
    );
    final row = LayoutBuilder(
      builder: (context, box) {
        final stacked = stack && trailing != null && box.maxWidth < 480;
        return Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        if (icon != null) ...[icon!, const SizedBox(width: 12)],
                        Expanded(child: texts),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: trailing!,
                    ),
                  ],
                )
              : Row(
                  children: [
                    if (icon != null) ...[icon!, const SizedBox(width: 12)],
                    Expanded(child: texts),
                    if (trailing != null) ...[
                      const SizedBox(width: 12),
                      trailing!,
                    ],
                  ],
                ),
        );
      },
    );
    if (onTap == null) return row;
    return Pressable(
      onTap: onTap,
      builder: (_, hover, _, _) => AnimatedContainer(
        duration: kFast,
        color: hover ? c.hover : Colors.transparent,
        child: row,
      ),
    );
  }
}

/// A row with a switch; the whole row is the switch.
class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : 0.5,
    child: FormRow(
      title: title,
      subtitle: subtitle,
      onTap: enabled ? () => onChanged(!value) : null,
      stack: false,
      trailing: IgnorePointer(
        child: AppSwitch(
          value: value,
          onChanged: enabled ? onChanged : null,
          label: title,
        ),
      ),
    ),
  );
}

/// Set on a phone, where General, Advanced and About are one "Settings" page with tabs: the tab pages then give only their content
/// (the host has the title and the tabs, and slides the content when the tab changes).
class SettingsEmbed extends InheritedWidget {
  const SettingsEmbed({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SettingsEmbed>() != null;

  @override
  bool updateShouldNotify(SettingsEmbed old) => false;
}

/// A settings tab page: the whole page on a wide window, only its content inside the phone's Settings page.
Widget settingsPage(
  BuildContext context, {
  required String title,
  required List<Widget> children,
}) => SettingsEmbed.of(context)
    ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)
    : PageScaffold(title: title, children: children);
