import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/drag_area.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'destination_meta.dart';

const double kSidebarWidth = 256;
const double kRailWidth = 96;
const double _itemHeight = 48;

/// The icon rail's entries are squares (the chosen one is a highlighted square, not a bar across the rail).
const double _railItemHeight = 64;
const double _railSquare = 60;

/// The window's navigation on a wide window: the full sidebar, or (`rail`) a column of icons on a narrow one.
class Sidebar extends ConsumerWidget {
  const Sidebar({super.key, this.rail = false});

  final bool rail;

  double get _sectionHeight => rail ? 28 : 46;

  double get _h => rail ? _railItemHeight : _itemHeight;

  double _offset(Destination d) {
    final i = mainPages.indexOf(d);
    if (i >= 0) return i * _h;
    return mainPages.length * _h +
        _sectionHeight +
        settingsPages.indexOf(d) * _h;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final nav = ref.watch(navProvider);
    // On macOS the title bar is hidden and the traffic lights sit over the sidebar's top.
    final topInset = Platform.isMacOS ? 40.0 : 16.0;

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
        height: _h,
        child: Pressable(
          onTap: () => open(d),
          semanticLabel: d.title(l),
          tooltip: rail ? d.title(l) : null,
          builder: (context, hover, pressed, focused) =>
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: rail ? (_railItemHeight - _railSquare) / 2 : 2,
                  horizontal: rail ? (kRailWidth - 24 - _railSquare) / 2 : 0,
                ),
                child: focusRing(
                  context,
                  focused,
                  Container(
                    decoration: BoxDecoration(
                      color: !selected && hover ? c.hover : Colors.transparent,
                      borderRadius: BorderRadius.circular(rail ? 16 : 12),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: rail ? 0 : 10),
                    child: Row(
                      mainAxisAlignment: rail
                          ? MainAxisAlignment.center
                          : MainAxisAlignment.start,
                      children: [
                        _Tile(d, selected: selected, big: rail),
                        if (!rail) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 160),
                              curve: Curves.easeOutCubic,
                              style:
                              (selected
                                  ? AppText.sidebarStrong
                                  : AppText.sidebar)
                                  .copyWith(
                                color: selected
                                    ? Colors.white
                                    : c.inkSecondary,
                              ),
                              child: Text(
                                d.title(l),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  radius: rail ? 16 : 12,
                ),
              ),
        ),
      );
    }

    final listHeight =
        mainPages.length * _h + _sectionHeight + settingsPages.length * _h;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: rail ? kRailWidth : kSidebarWidth,
      clipBehavior: Clip.hardEdge,
      // A floating panel inset from the window's edges, like Telegram's: rounded, a hairline rim and a soft shadow.
      margin: const EdgeInsetsDirectional.fromSTEB(10, 10, 0, 10),
      decoration: BoxDecoration(
        color: c.sidebar,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.hairline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: rail
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          DragArea(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                rail ? 0 : 20,
                topInset,
                rail ? 0 : 16,
                20,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _Logo(),
                  if (!rail) ...[
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        l.appName,
                        style: AppText.heading.copyWith(color: c.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // The list scrolls when the window is too short for it (the rail's squares are taller than rows); `flex: 100` gives it nearly
          // all the free height, the empty drag area under it the rest.
          Flexible(
            flex: 100,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  height: listHeight,
                  width: rail ? kRailWidth - 24 : kSidebarWidth - 24,
                  child: Stack(
                    children: [
                      // One highlight that moves, not one that disappears and another that appears.
                      AnimatedPositionedDirectional(
                        duration: const Duration(milliseconds: 160),
                        curve: Curves.easeOutCubic,
                        start: rail ? (kRailWidth - 24 - _railSquare) / 2 : 0,
                        end: rail ? (kRailWidth - 24 - _railSquare) / 2 : 0,
                        top:
                        _offset(nav.page) +
                            (rail ? (_railItemHeight - _railSquare) / 2 : 2),
                        height: rail ? _railSquare : _h - 4,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(rail ? 16 : 12),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [c.accentLight, c.accent],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: c.accent.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          for (final d in mainPages) item(d),
                          SizedBox(
                            height: _sectionHeight,
                            child: rail
                                ? Center(
                              child: Container(
                                width: 24,
                                height: 1,
                                color: c.hairline,
                              ),
                            )
                                : Align(
                              alignment: AlignmentDirectional.bottomStart,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 12,
                                  bottom: 6,
                                ),
                                child: Text(
                                  l.settingsGroup,
                                  style: AppText.secondary.copyWith(
                                    color: c.inkSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          for (final d in settingsPages) item(d),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The icon tile. Both states are gradients and the icon's color is animated with the tile, with the same time and curve as the pill
/// that slides to the chosen item: a solid color and a gradient don't blend, which showed as a flicker at the halfway point.
class _Tile extends StatelessWidget {
  const _Tile(this.d, {required this.selected, this.big = false});

  final Destination d;
  final bool selected;

  /// The icon rail's bigger tile.
  final bool big;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // In the rail the chosen entry is a blue square, so its tile gives way to it (no white tile on top: the blue would show only as a
    // thin edge); in the sidebar the tile turns white on the blue bar.
    final clear = Colors.white.withValues(alpha: 0);
    final from = selected
        ? (big ? clear : Colors.white)
        : d.tile.withValues(alpha: 0.85);
    final to = selected
        ? (big ? clear : Colors.white.withValues(alpha: 0.9))
        : d.tile;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      width: big && selected ? 48 : 32,
      height: big && selected ? 48 : 32,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [from, to],
        ),
      ),
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: selected && !big ? c.accent : Colors.white),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        builder: (_, color, _) =>
            Icon(d.icon, size: big ? 20 : 15, color: color),
      ),
    );
  }
}

/// The app's own icon (the one in the Dock), at the sidebar's size. The icon has its margin around the tile, so it is drawn larger
/// than the box and cropped by it.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) =>
      SizedBox(
        width: 36,
        height: 36,
        child: Transform.scale(
          scale: 1024 / 824,
          child: Image.asset(
            'assets/app_icon.png',
            width: 36,
            height: 36,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            semanticLabel: 'Split Route',
          ),
        ),
      );
}
