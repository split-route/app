import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/drag_area.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'destination_meta.dart';

const double kSidebarWidth = 244;
const double kRailWidth = 76;
const double _itemHeight = 44;

/// The window's navigation on a wide window: the full sidebar, or (`rail`) a column of icons on a narrow one.
class Sidebar extends ConsumerWidget {
  const Sidebar({super.key, this.rail = false});
  final bool rail;

  double get _sectionHeight => rail ? 28 : 46;

  double _offset(Destination d) {
    final i = mainPages.indexOf(d);
    if (i >= 0) return i * _itemHeight;
    return mainPages.length * _itemHeight + _sectionHeight + settingsPages.indexOf(d) * _itemHeight;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final nav = ref.watch(navProvider);
    final conn = ref.watch(connectionProvider);
    final server = ref.watch(serversProvider.select((s) => s.selected));
    final on = conn.phase == Phase.on;
    // On macOS the title bar is hidden and the traffic lights sit over the sidebar's top.
    final topInset = Platform.isMacOS ? 40.0 : 16.0;
    final statusText = on ? l.sidebarConnected(server?.name ?? '') : l.sidebarNotConnected;

    void open(Destination d) {
      if (nav.page == d) {
        ref.read(scrollTopProvider.notifier).request();
      } else {
        ref.read(navProvider.notifier).go(d);
      }
    }

    Widget item(Destination d) {
      final selected = nav.page == d;
      return SizedBox(
        height: _itemHeight,
        child: Pressable(
          onTap: () => open(d),
          semanticLabel: d.title(l),
          tooltip: rail ? d.title(l) : null,
          builder: (context, hover, pressed, focused) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: focusRing(
              context,
              focused,
              Container(
                decoration: BoxDecoration(color: !selected && hover ? c.hover : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                padding: EdgeInsets.symmetric(horizontal: rail ? 0 : 10),
                child: Row(mainAxisAlignment: rail ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
                  _Tile(d, selected: selected),
                  if (!rail) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        style: (selected ? Type.sidebarStrong : Type.sidebar).copyWith(color: selected ? Colors.white : c.inkSecondary),
                        child: Text(d.title(l), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ]),
              ),
              radius: 12,
            ),
          ),
        ),
      );
    }

    final listHeight = mainPages.length * _itemHeight + _sectionHeight + settingsPages.length * _itemHeight;
    return AnimatedContainer(
      duration: kMed,
      curve: Curves.easeOutCubic,
      width: rail ? kRailWidth : kSidebarWidth,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(color: c.sidebar, border: BorderDirectional(end: BorderSide(color: c.hairline))),
      child: Column(crossAxisAlignment: rail ? CrossAxisAlignment.center : CrossAxisAlignment.start, children: [
        DragArea(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(rail ? 0 : 20, topInset, rail ? 0 : 16, 20),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const _Logo(),
              if (!rail) ...[
                const SizedBox(width: 12),
                Flexible(child: Text(l.appName, style: Type.heading.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            height: listHeight,
            width: rail ? kRailWidth - 24 : kSidebarWidth - 24,
            child: Stack(children: [
              // One highlight that moves, not one that disappears and another that appears.
              AnimatedPositionedDirectional(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                start: 0,
                end: 0,
                top: _offset(nav.page) + 2,
                height: _itemHeight - 4,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.accentLight, c.accent]),
                    boxShadow: [BoxShadow(color: c.accent.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                ),
              ),
              Column(children: [
                for (final d in mainPages) item(d),
                SizedBox(
                  height: _sectionHeight,
                  child: rail
                      ? Center(child: Container(width: 24, height: 1, color: c.hairline))
                      : Align(
                          alignment: AlignmentDirectional.bottomStart,
                          child: Padding(padding: const EdgeInsetsDirectional.only(start: 12, bottom: 6), child: Text(l.settingsGroup, style: Type.secondary.copyWith(color: c.inkSecondary))),
                        ),
                ),
                for (final d in settingsPages) item(d),
              ]),
            ]),
          ),
        ),
        const Spacer(),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(rail ? 0 : 20, 0, rail ? 0 : 16, 20),
          child: Tooltip(
            message: statusText,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              AnimatedContainer(
                duration: kMed,
                width: 9,
                height: 9,
                decoration: BoxDecoration(shape: BoxShape.circle, color: on ? c.success : Colors.transparent, border: Border.all(color: on ? c.success : c.inkSecondary, width: 1.5)),
              ),
              if (!rail) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: AnimatedSwitcher(
                    duration: kFast,
                    child: Align(
                      key: ValueKey(on),
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(statusText, style: Type.secondary.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}

/// The icon tile. Both states are gradients and the icon's color is animated with the tile, with the same time and curve as the pill
/// that slides to the chosen item: a solid color and a gradient don't blend, which showed as a flicker at the halfway point.
class _Tile extends StatelessWidget {
  const _Tile(this.d, {required this.selected});
  final Destination d;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final from = selected ? Colors.white : d.tile.withValues(alpha: 0.85);
    final to = selected ? Colors.white.withValues(alpha: 0.9) : d.tile;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [from, to]),
      ),
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: selected ? c.accent : Colors.white),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (_, color, _) => Icon(d.icon, size: 15, color: color),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.accentLight, c.accentDeep]),
        boxShadow: [BoxShadow(color: c.accent.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: const Icon(LucideIcons.shieldCheck, size: 20, color: Colors.white),
    );
  }
}
