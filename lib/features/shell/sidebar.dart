
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import 'destination_meta.dart';

const double kSidebarWidth = 256;
const double kRailWidth = 90;
const double _itemHeight = 48;

/// Around the panel; its corner is concentric with the window's: 32 (MainFlutterWindow.cornerRadius) less this.
const double _margin = 10;

/// Of an item on the rail, and of the line between its two groups. A phone on its side has less room: down to what a finger needs.
const double _railItemHeight = 60, _railLeast = 44, _railSquare = 48;
const double _railGap = 28, _railGapLeast = 9;

class Sidebar extends ConsumerWidget {
  const Sidebar({super.key, this.rail = false});

  final bool rail;

  double _offset(Destination d, double height, double gap) {
    final i = mainPages.indexOf(navOf(d));
    if (i >= 0) return i * height;

    return mainPages.length * height + gap + settingsPages.indexOf(navOf(d)) * height;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final nav = ref.watch(navProvider);

    return LayoutBuilder(builder: (context, box) {
    // On the rail the room above is for the window's buttons on macOS, and otherwise only air.
    final (above, below) = rail ? (isMacOS ? 40.0 : 0.0, 0.0) : (isMacOS ? Space.xxxl : Space.l, Space.xl);
    // The rail's items share the height there is.
    final room = box.maxHeight - 2 * _margin - 2 - above - 2 * Space.xs;
    final gap = !rail ? 46.0 : (room < (mainPages.length + settingsPages.length) * _railSquare + _railGap ? _railGapLeast : _railGap);
    final height = rail ? ((room - gap) / (mainPages.length + settingsPages.length)).floorToDouble().clamp(_railLeast, _railItemHeight) : _itemHeight;
    final square = rail ? height.clamp(_railLeast, _railSquare) : 0.0;
    final side = rail ? (kRailWidth - 2 * Space.m - square) / 2 : 0.0, edge = rail ? (height - square) / 2 : Space.hair;
    final radius = rail ? Radii.card : Radii.panel;

    void open(Destination d) {
      if (nav.page == d) {
        ref.read(scrollTopProvider.notifier).request();
      } else {
        ref.read(navProvider.notifier).go(d);
      }
    }

    Widget item(Destination d) {
      final selected = navOf(nav.page) == d;

      return SizedBox(
        height: height,
        child: SprPressable(
          onTap: () => open(d),
          semanticLabel: d.title(l),
          tooltip: rail ? d.title(l) : null,
          builder: (context, hover, pressed, focused) => Padding(
            padding: EdgeInsets.symmetric(vertical: edge, horizontal: side),
            child: focusRing(
              context,
              focused,
              Container(
                decoration: BoxDecoration(
                  color: !selected && hover ? c.hover : Colors.transparent,
                  borderRadius: BorderRadius.circular(radius),
                ),
                padding: EdgeInsets.symmetric(horizontal: rail ? 0 : Space.s),
                child: Row(
                  mainAxisAlignment: rail
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    _Tile(d, selected: selected, big: rail),
                    if (!rail) ...[
                      const SizedBox(width: Space.m),
                      Expanded(
                        child: AnimatedDefaultTextStyle(
                          duration: Motion.fast,
                          curve: Curves.easeOutCubic,
                          style:
                              (selected
                                      ? context.t.bodyStrong
                                      : context.t.body)
                                  .copyWith(
                                    color: selected
                                        ? c.ink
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
              radius: radius,
            ),
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: Motion.fast,
      curve: Curves.easeOutCubic,
      width: rail ? kRailWidth : kSidebarWidth,
      clipBehavior: Clip.hardEdge,
      margin: const EdgeInsetsDirectional.fromSTEB(_margin, _margin, 0, _margin),
      decoration: BoxDecoration(
        color: c.sidebar,
        borderRadius: BorderRadius.circular(Radii.hero),
        border: Border.all(color: c.hairline),
        boxShadow: Shadows.bar,
      ),
      child: Column(
        crossAxisAlignment: rail
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          SizedBox(height: above),
          if (!rail)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, Space.l, 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _Logo(),
                  const SizedBox(width: Space.m),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.appName, style: context.t.heading.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(l.appTagline, style: context.t.caption.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: below),

          // Navigation: centered when it fits, scrollable when it doesn't.
          Flexible(
            flex: 100,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: rail ? constraints.maxHeight : 0,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        mainAxisAlignment: rail
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: rail ? Space.xs : Space.m, horizontal: Space.m),
                            child: SizedBox(
                              width: (rail ? kRailWidth : kSidebarWidth) - 2 * Space.m,
                              child: Stack(
                                children: [
                                  AnimatedPositionedDirectional(
                                    duration: Motion.fast,
                                    curve: Curves.easeOutCubic,
                                    start: side,
                                    end: side,
                                    top: _offset(nav.page, height, gap) + edge,
                                    height: height - 2 * edge,
                                    child: _SelectionIndicator(radius: radius),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (final d in mainPages) item(d),
                                      SizedBox(
                                        height: gap,
                                        child: rail
                                            ? Center(
                                                child: Container(
                                                  width: 24,
                                                  height: 1,
                                                  color: c.hairline,
                                                ),
                                              )
                                            : Align(
                                                alignment: AlignmentDirectional
                                                    .bottomStart,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsetsDirectional.only(
                                                        start: Space.m,
                                                        bottom: Space.s,
                                                      ),
                                                  child: Text(
                                                    l.settingsGroup,
                                                    style: context.t.label
                                                        .copyWith(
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
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
    });
  }
}

/// A page's icon: secondary ink, the accent when its page is open. No tile behind it, so the selection alone marks the page.
class _Tile extends StatelessWidget {
  const _Tile(this.d, {required this.selected, this.big = false});

  final Destination d;
  final bool selected;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      width: 32,
      height: 32,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: selected ? c.accent : c.inkSecondary),
        duration: Motion.fast,
        curve: Curves.easeOutCubic,
        builder: (_, color, _) => Icon(d.icon, size: big ? IconSize.l : IconSize.m, color: color),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => SizedBox(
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

/// The open page: one surface step above the sidebar with a hairline, no color of its own.
class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.c;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.control,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.hairline),
      ),
    );
  }
}
