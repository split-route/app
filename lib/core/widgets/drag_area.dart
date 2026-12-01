import 'dart:async';
import 'dart:io';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart' show DragToMoveArea;

/// Lets a desktop window be dragged by this area. The only place that imports `window_manager`, so a mobile build
/// swaps this one file (it is a plain pass-through there).
///
/// On macOS the window starts the drag itself, on the mouse press: this area only tells it where it is (a rectangle in the window).
/// Flutter's own drag starts after the pointer has moved a little, and that often missed. Elsewhere Flutter's drag area is used.
class DragArea extends StatefulWidget {
  const DragArea({super.key, required this.child});
  final Widget child;

  static bool get _desktop => Platform.isMacOS || Platform.isWindows || Platform.isLinux;

  @override
  State<DragArea> createState() => _DragAreaState();
}

class _DragAreaState extends State<DragArea> {
  static const _channel = MethodChannel('splitroute/native');
  static int _next = 0;
  final _id = _next++;
  Rect? _sent;

  void _report() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    final at = box.localToGlobal(Offset.zero);
    final rect = at & box.size;
    if (rect == _sent) return;
    _sent = rect;
    unawaited(_channel.invokeMethod<void>('window.dragRegion', {'id': _id, 'x': rect.left, 'y': rect.top, 'w': rect.width, 'h': rect.height}).catchError((_) {}));
  }

  @override
  void dispose() {
    if (Platform.isMacOS) unawaited(_channel.invokeMethod<void>('window.dragRegion', {'id': _id, 'remove': true}).catchError((_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!DragArea._desktop) return widget.child;
    if (!Platform.isMacOS) return DragToMoveArea(child: ColoredBox(color: const Color(0x00000000), child: widget.child));
    // A resize moves the area: depending on the size rebuilds it, and the rectangle is read once the frame is laid out.
    MediaQuery.sizeOf(context);
    SchedulerBinding.instance.addPostFrameCallback((_) => _report());
    return widget.child;
  }
}
