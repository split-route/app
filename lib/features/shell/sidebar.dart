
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

const double _railItemHeight = 60;
const double _railSquare = 48;

class Sidebar extends ConsumerWidget {
  const Sidebar({super.key, this.rail = false});

  final bool rail;

  double get _sectionHeight => rail ? 28 : 46;

  double get _h => rail ? _railItemHeight : _itemHeight;

  double _offset(Destination d) {
    final i = mainPages.indexOf(navOf(d));
    if (i >= 0) return i * _h;

    return mainPages.length * _h +
        _sectionHeight +
        settingsPages.indexOf(navOf(d)) * _h;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final nav = ref.watch(navProvider);

    final topInset = isMacOS && !rail ? 48.0 : 16.0;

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
        height: _h,
        child: SprPressable(
          onTap: () => open(d),
          semanticLabel: d.title(l),
          tooltip: rail ? d.title(l) : null,
          builder: (context, hover, pressed, focused) => Padding(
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
              radius: rail ? 16 : 12,
            ),
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: rail ? kRailWidth : kSidebarWidth,
      clipBehavior: Clip.hardEdge,
      margin: const EdgeInsetsDirectional.fromSTEB(10, 10, 0, 10),
      decoration: BoxDecoration(
        color: c.sidebar,
        borderRadius: BorderRadius.circular(22), // concentric with the window: its 32 radius minus this 10 margin (MainFlutterWindow.cornerRadius)
        border: Border.all(color: c.hairline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: rail
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              rail ? 0 : 20,
              topInset,
              rail ? 0 : 16,
              24,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!rail) ...[
                  const _Logo(),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.appName,
                          style: AppText.heading.copyWith(color: c.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          l.appTagline,
                          style: AppText.caption.copyWith(
                            color: c.inkSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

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
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                            child: SizedBox(
                              width: rail
                                  ? kRailWidth - 24
                                  : kSidebarWidth - 24,
                              child: Stack(
                                children: [
                                  AnimatedPositionedDirectional(
                                    duration: const Duration(milliseconds: 160),
                                    curve: Curves.easeOutCubic,
                                    start: rail
                                        ? (kRailWidth - 24 - _railSquare) / 2
                                        : 0,
                                    end: rail
                                        ? (kRailWidth - 24 - _railSquare) / 2
                                        : 0,
                                    top:
                                        _offset(nav.page) +
                                        (rail
                                            ? (_railItemHeight - _railSquare) /
                                                  2
                                            : 2),
                                    height: rail ? _railSquare : _h - 4,
                                    child: _SelectionIndicator(radius: rail ? 16 : 12),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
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
                                                alignment: AlignmentDirectional
                                                    .bottomStart,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsetsDirectional.only(
                                                        start: 12,
                                                        bottom: 8,
                                                      ),
                                                  child: Text(
                                                    l.settingsGroup,
                                                    style: AppText.secondary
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
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        builder: (_, color, _) => Icon(d.icon, size: big ? 20 : 18, color: color),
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
