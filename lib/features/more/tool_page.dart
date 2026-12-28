import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/page_scaffold.dart' show SprBack;
import '../../state/app_state.dart';

/// Opens a page that belongs to another: a phone gets a page of its own over the app, a wider screen shows it beside the sidebar.
void openTool(BuildContext context, WidgetRef ref, Destination d, Widget page) {
  if (!context.isCompact) return ref.read(navProvider.notifier).go(d);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: d.name),
      builder: (context) => Scaffold(
        backgroundColor: context.c.ground,
        body: FocusScope(
          autofocus: true,
          onKeyEvent: (_, event) {
            if (!isEscape(event)) return KeyEventResult.ignored;
            escape(() => Navigator.maybePop(context));
            return KeyEventResult.handled;
          },
          child: SafeArea(bottom: false, child: page),
        ),
      ),
    ),
  );
}

/// Whether the page [d] is the one on screen.
bool toolIsOpen(BuildContext context, WidgetRef ref, Destination d) {
  String? top;
  Navigator.of(context).popUntil((r) {
    top = r.settings.name;
    return true; // only a look at the top one
  });
  return top == d.name || ref.read(navProvider).page == d;
}

/// Leaves a tool shown beside the sidebar for the page it was opened from.
void leaveTool(WidgetRef ref) {
  final nav = ref.read(navProvider);
  if (nav.page == Destination.usage || settingsPages.contains(navOf(nav.page))) return ref.read(navProvider.notifier).go(navOf(nav.page));
  if (nav.previous == Destination.home && nav.page == Destination.warp) return ref.read(navProvider.notifier).go(Destination.home); // its tile
  final stats = nav.previous == Destination.statistics && nav.page != Destination.statistics;
  ref.read(navProvider.notifier).go(stats ? Destination.statistics : Destination.more);
}

bool isEscape(KeyEvent e) => e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape;

/// Esc goes [back]; while something is being typed it leaves the field first.
void escape(VoidCallback back) => primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>() != null ? primaryFocus!.unfocus() : back();

/// Back to the page a tool was opened from.
class ToolBack extends ConsumerWidget with SprBack {
  const ToolBack({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SprRoundButton(
    icon: context.isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: () => Navigator.canPop(context) ? Navigator.pop(context) : leaveTool(ref),
  );
}
