import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../responsive.dart';

/// Makes what is drawn small large enough for a finger: its box is at least 44 by 44 in the touch density, with the child as it is drawn
/// in the middle (or at [alignment]). Goes inside the widget that takes the tap. The box takes the room, so neighbors never overlap.
class SprHitArea extends SingleChildRenderObjectWidget {
  const SprHitArea({super.key, this.alignment = AlignmentDirectional.center, required Widget super.child});
  final AlignmentGeometry alignment;

  double _least(BuildContext context) => context.isTouch ? context.controls.hit : 0;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHitArea(_least(context), alignment, Directionality.of(context));

  @override
  // ignore: library_private_types_in_public_api
  void updateRenderObject(BuildContext context, _RenderHitArea renderObject) => renderObject
    ..least = _least(context)
    ..alignment = alignment
    ..textDirection = Directionality.of(context);
}

class _RenderHitArea extends RenderAligningShiftedBox {
  _RenderHitArea(this._least, AlignmentGeometry alignment, TextDirection textDirection) : super(alignment: alignment, textDirection: textDirection);

  double _least;
  set least(double v) {
    if (v == _least) return;
    _least = v;
    markNeedsLayout();
  }

  Size _around(Size child, BoxConstraints box) => box.constrain(Size(math.max(child.width, _least), math.max(child.height, _least)));

  @override
  double computeMinIntrinsicWidth(double height) => math.max(_least, super.computeMinIntrinsicWidth(height));
  @override
  double computeMaxIntrinsicWidth(double height) => math.max(_least, super.computeMaxIntrinsicWidth(height));
  @override
  double computeMinIntrinsicHeight(double width) => math.max(_least, super.computeMinIntrinsicHeight(width));
  @override
  double computeMaxIntrinsicHeight(double width) => math.max(_least, super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) => _around(child!.getDryLayout(constraints), constraints);

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    size = _around(child!.size, constraints);
    alignChild();
  }
}
