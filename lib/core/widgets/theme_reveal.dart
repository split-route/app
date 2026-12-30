import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A change of theme revealed as a circle growing from the widget that asked for it. A picture of the app in the old theme is laid
/// over the app and a growing hole is cut in it, so the app itself never leaves its place in the tree: no page, scroll position or
/// field loses its state, as it would if the app were built a second time for the animation.
class SprThemeReveal extends StatefulWidget {
  const SprThemeReveal({super.key, required this.child});
  final Widget child;

  /// Runs [change] (the theme preference's update) behind the reveal, from the center of [from]'s widget. Without a reveal above,
  /// when animations are reduced, or when the change leaves the brightness as it is (System on a light system, from Light), it is
  /// just run.
  static Future<void> change(BuildContext from, Brightness to, Future<void> Function() change) async {
    final state = from.findAncestorStateOfType<_SprThemeRevealState>();
    final box = from.findRenderObject() as RenderBox?;
    if (state == null || box == null || !box.hasSize || MediaQuery.of(from).disableAnimations || Theme.of(from).brightness == to) {
      return change();
    }
    return state._run(box.localToGlobal(box.size.center(Offset.zero)), change);
  }

  @override
  State<SprThemeReveal> createState() => _SprThemeRevealState();
}

class _SprThemeRevealState extends State<SprThemeReveal> with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  /// The new look crosses the whole window: slower than anything in it.
  static const _grows = Duration(milliseconds: 550);
  late final _grow = AnimationController(vsync: this, duration: _grows);
  late final _curve = CurvedAnimation(parent: _grow, curve: Curves.easeInOutCubic);
  ui.Image? _old;
  Offset _center = Offset.zero;

  @override
  void dispose() {
    _old?.dispose();
    _grow.dispose();
    super.dispose();
  }

  Future<void> _run(Offset center, Future<void> Function() change) async {
    if (_old != null) return change(); // one at a time: a second tap mid-reveal just changes the theme
    final boundary = _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null || boundary.debugNeedsPaint) return change();
    final picture = await boundary.toImage(pixelRatio: MediaQuery.devicePixelRatioOf(context));
    if (!mounted) {
      picture.dispose();
      return change();
    }
    final origin = (context.findRenderObject()! as RenderBox).globalToLocal(center);
    // The last reveal left the hole fully open: closed again before the picture is laid, or the new theme shows for a frame first.
    _grow.value = 0;
    setState(() {
      _old = picture;
      _center = origin;
    });
    await change();
    await WidgetsBinding.instance.endOfFrame; // the app has its new theme under the picture
    if (!mounted) return;
    await _grow.forward();
    if (!mounted) return;
    setState(() => _old = null);
    picture.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        RepaintBoundary(key: _boundary, child: widget.child),
        if (old != null)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _curve,
                builder: (_, _) => ClipPath(
                  clipper: _Hole(_center, _curve.value),
                  child: RawImage(image: old, fit: BoxFit.fill),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Everything but a circle around [center] that reaches the farthest corner at [t] = 1.
class _Hole extends CustomClipper<Path> {
  _Hole(this.center, this.t);
  final Offset center;
  final double t;

  @override
  Path getClip(Size s) {
    final far = [Offset.zero, Offset(s.width, 0), Offset(0, s.height), Offset(s.width, s.height)].map((c) => (c - center).distance).reduce(math.max);
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & s)
      ..addOval(Rect.fromCircle(center: center, radius: far * t));
  }

  @override
  bool shouldReclip(_Hole old) => old.t != t || old.center != center;
}
