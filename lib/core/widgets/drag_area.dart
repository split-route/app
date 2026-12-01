import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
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

  /// Whether the areas tell the macOS window where they are. On only on macOS; a test turns it on to follow what is reported.
  static bool reportToWindow = Platform.isMacOS;

  @override
  State<DragArea> createState() => _DragAreaState();
}

class _DragAreaState extends State<DragArea> {
  static const _channel = MethodChannel('splitroute/native');
  static int _next = 0;
  final _id = _next++;
  Rect? _sent;

  @override
  void initState() {
    super.initState();
    if (DragArea.reportToWindow) _watch();
  }

  /// Reads the area's rectangle after every frame and sends it when it has moved. Not only after a build: a page slides in while it
  /// is built, so its first rectangle is where the slide started, and nothing rebuilds it when the slide ends.
  void _watch() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _report();
      _watch();
    });
  }

  void _report() {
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
    if (DragArea.reportToWindow) unawaited(_channel.invokeMethod<void>('window.dragRegion', {'id': _id, 'remove': true}).catchError((_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!DragArea._desktop) return widget.child;
    if (!DragArea.reportToWindow) return DragToMoveArea(child: ColoredBox(color: const Color(0x00000000), child: widget.child));
    return widget.child;
  }
}

/// Turns window dragging off while something modal is open (a dialog, a dropdown). The window starts a drag from a press before
/// Flutter sees it, so without this a press on the top strip would drag the window instead of dismissing the menu under it.
abstract final class DragGate {
  static const _channel = MethodChannel('splitroute/native');
  static int _blockers = 0;

  static void block() => _set(_blockers + 1);
  static void unblock() => _set(_blockers > 0 ? _blockers - 1 : 0);

  static void _set(int n) {
    final was = _blockers == 0;
    _blockers = n;
    if (DragArea.reportToWindow && was != (_blockers == 0)) {
      unawaited(_channel.invokeMethod<void>('window.dragEnabled', _blockers == 0).catchError((_) {}));
    }
  }

  @visibleForTesting
  static int get blockers => _blockers;
}

/// Counts the dialogs and menus (routes that cover the page) for [DragGate].
class DragGateObserver extends NavigatorObserver {
  final _open = <Route<dynamic>>{};

  void _add(Route<dynamic> r) {
    if (r is PopupRoute && _open.add(r)) DragGate.block();
  }

  void _remove(Route<dynamic> r) {
    if (_open.remove(r)) DragGate.unblock();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _add(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) _remove(oldRoute);
    if (newRoute != null) _add(newRoute);
  }
}
