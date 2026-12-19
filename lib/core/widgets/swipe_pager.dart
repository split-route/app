import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../responsive.dart';

/// A phone's pages side by side: the shown one follows a horizontal drag, with the next or previous of [pages] sliding in beside it
/// (built only while dragging). Let go past a third of the width, or fast, and it moves on; otherwise it springs back. Right-to-left
/// layouts mirror the order. A child that takes a horizontal drag itself (a slider, a swipeable row) wins the gesture, and a drag that
/// starts at the screen's edge is not taken at all: it is the system's back gesture (iOS's swipe back on a page pushed over another).
/// [current] outside [pages] (a page the pager does not hold) does not move.
class SprSwipePager<T> extends StatefulWidget {
  const SprSwipePager({super.key, required this.pages, required this.current, required this.onGo, required this.pageOf, required this.child, this.handedOver, this.gap = 0, this.progress});
  final List<T> pages;
  final T current;
  final ValueChanged<T> onGo;

  /// The page for one of [pages], built for the neighbor shown during a drag.
  final Widget Function(T) pageOf;

  /// The current page, as the navigation shows it.
  final Widget child;

  /// Set just before [onGo] after a swipe: the page has already slid into place under the finger, so whatever animates page changes
  /// must not slide it in a second time (it clears the flag).
  final ValueNotifier<bool>? handedOver;

  /// Room between the page and its neighbor, for content inside a page's margins (twice the margin: they slide as whole screens
  /// would). With a gap the pages are not clipped to the pager: they show in the margins, out to the screen's edges.
  final double gap;

  /// Where the drag is, in pages: the current index while still, a fraction between two while dragging (a tab bar's pill follows it).
  /// Null while not dragging.
  final ValueNotifier<double?>? progress;

  @override
  State<SprSwipePager<T>> createState() => _SprSwipePagerState<T>();
}

/// A horizontal drag that does not take a touch starting within [edge] of the screen's sides.
class _AwayFromEdge extends HorizontalDragGestureRecognizer {
  _AwayFromEdge({super.debugOwner});
  static const edge = 24.0;
  double screen = 0;

  @override
  bool isPointerAllowed(PointerEvent event) => event.position.dx >= edge && event.position.dx <= screen - edge && super.isPointerAllowed(event);
}

class _SprSwipePagerState<T> extends State<SprSwipePager<T>> with SingleTickerProviderStateMixin {
  static const _minVelocity = 350.0;
  late final AnimationController _anim = AnimationController(vsync: this);
  double _dx = 0;
  bool _active = false;

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  int get _index => widget.pages.indexOf(widget.current);

  /// The index the drag toward [sign] (+1: the page moves right) would reveal, or null at an end.
  int? _neighbor(double sign) {
    if (_index < 0) return null;
    // Dragging right shows the previous page in a left-to-right layout, the next in a right-to-left one.
    final j = _index + ((sign > 0) != context.isRtl ? -1 : 1);
    return j < 0 || j >= widget.pages.length ? null : j;
  }

  /// Moves the page, and says where it is.
  void _move(double dx, double travel) {
    setState(() => _dx = dx);
    final p = widget.progress;
    if (p == null) return;
    p.value = dx == 0 ? null : _index + (context.isRtl ? dx : -dx) / travel;
  }

  void _animateTo(double target, double width, {VoidCallback? done}) {
    final from = _dx;
    _anim
      ..stop()
      ..duration = Duration(milliseconds: (220 * ((target - from).abs() / width).clamp(0.25, 1.0)).round())
      ..reset();
    final tween = Tween(begin: from, end: target).chain(CurveTween(curve: Curves.easeOutCubic));
    void tick() => _move(tween.evaluate(_anim), width + widget.gap);
    _anim.addListener(tick);
    _anim.forward().whenComplete(() {
      _anim.removeListener(tick);
      done?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).width;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final travel = width + widget.gap;
        final sign = _dx == 0 ? 0.0 : _dx.sign;
        final j = sign == 0 ? null : _neighbor(sign);
        return RawGestureDetector(
          behavior: HitTestBehavior.translucent,
          gestures: {
            _AwayFromEdge: GestureRecognizerFactoryWithHandlers<_AwayFromEdge>(() => _AwayFromEdge(debugOwner: this), (r) {
              r
                ..screen = screen
                ..onStart = (_) {
                  _anim.stop();
                  _active = _index >= 0;
                }
                ..onUpdate = (d) {
                  if (!_active) return;
                  var next = _dx + d.delta.dx;
                  // Past either end there is nothing to show: the page only gives a little.
                  if (next != 0 && _neighbor(next.sign) == null) next = _dx + d.delta.dx * 0.25;
                  _move(next.clamp(-travel, travel), travel);
                }
                ..onEnd = (d) {
                  if (!_active) return;
                  _active = false;
                  final v = d.primaryVelocity ?? 0;
                  final target = _dx == 0 ? null : _neighbor(_dx.sign);
                  final go = target != null && (_dx.abs() > width / 3 || (v.abs() > _minVelocity && v.sign == _dx.sign));
                  if (!go) return _animateTo(0, width);
                  _animateTo(_dx.sign * travel, width, done: () {
                    if (!mounted) return;
                    widget.handedOver?.value = true;
                    _move(0, travel);
                    widget.onGo(widget.pages[target]);
                  });
                }
                ..onCancel = () {
                  if (_active) {
                    _active = false;
                    _animateTo(0, width);
                  }
                };
            }),
          },
          child: ClipRect(
            clipBehavior: widget.gap > 0 ? Clip.none : Clip.hardEdge,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Transform.translate(offset: Offset(_dx, 0), child: widget.child),
                if (j != null)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    // Whole pages (no gap) are as tall as the pager; content in a page's margins is as tall as it is.
                    bottom: widget.gap > 0 ? null : 0,
                    child: Transform.translate(
                      offset: Offset(_dx - sign * travel, 0),
                      child: KeyedSubtree(key: ValueKey('swipe-${widget.pages[j]}'), child: widget.pageOf(widget.pages[j])),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
