import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart' show WindowManager;

/// The strip along the window's top that drags the window and, on a double click, does the title bar's action.
/// It lies over the page, so a press on a button, a field or anything else that takes a click is left to that widget: it neither
/// drags nor maximizes.
class WindowDragZone extends StatefulWidget {
  const WindowDragZone({super.key});

  /// Whether something under [at] takes a click or text (a button, a switch, a field, a menu): such a press is not the window's.
  @visibleForTesting
  static bool interactiveAt(BuildContext context, Offset at) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, at, View.of(context).viewId);
    for (final entry in result.path) {
      final t = entry.target;
      if (t is RenderEditable) return true;
      if (t is RenderSemanticsGestureHandler && (t.onTap != null || t.onLongPress != null)) return true;
      if (t is RenderMouseRegion && t.cursor == SystemMouseCursors.click) return true;
    }
    return false;
  }

  @override
  State<WindowDragZone> createState() => _WindowDragZoneState();
}

class _WindowDragZoneState extends State<WindowDragZone> {
  bool _blocked = false, _dragging = false;
  Offset _down = Offset.zero;
  DateTime _lastDown = DateTime.fromMillisecondsSinceEpoch(0);
  Offset _lastAt = Offset.zero;

  // Raw pointer events, not a gesture detector: a double-tap recognizer here would take part in the arena over a text field and
  // win the double click (a word selection) from it.
  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) {
          _dragging = false;
          _down = e.position;
          _blocked = WindowDragZone.interactiveAt(context, e.position);
          if (_blocked || e.buttons != kPrimaryButton) return;
          final now = DateTime.now();
          // The system's own title bar action (maximize, restore or minimize, whichever the person set in System Settings).
          if (now.difference(_lastDown) < const Duration(milliseconds: 400) && (e.position - _lastAt).distance < 8) {
            _lastDown = DateTime.fromMillisecondsSinceEpoch(0);
            WindowManager.instance.getCurrent()?.performTitleBarDoubleClick();
          } else {
            _lastDown = now;
            _lastAt = e.position;
          }
        },
        onPointerMove: (e) {
          if (_blocked || _dragging || e.buttons != kPrimaryButton || (e.position - _down).distance < 4) return;
          _dragging = true;
          WindowManager.instance.getCurrent()?.startDragging();
        },
        child: const SizedBox.expand(),
      );
}
