import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'basics.dart';

/// One button a swipe shows: a round colored icon over its name.
class SprSwipeAction {
  const SprSwipeAction(this.icon, this.label, this.color, this.onTap);
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
}

/// A list row that, on a phone, slides toward its start under a swipe and shows [actions] at its end. One row is open at a time; a
/// tap on the open row closes it. Wider screens get the row as it is: a pointer has the row's own menu (see `SprContextMenu`).
class SprSwipeActions extends StatefulWidget {
  const SprSwipeActions({super.key, required this.actions, required this.child});
  final List<SprSwipeAction> actions;
  final Widget child;

  @override
  State<SprSwipeActions> createState() => _SprSwipeActionsState();
}

class _SprSwipeActionsState extends State<SprSwipeActions> with SingleTickerProviderStateMixin {
  /// The row that is open, closed when another opens.
  static _SprSwipeActionsState? _open;
  static const _slot = 56.0;

  /// How far the row is open: 0 closed, 1 every action shown.
  late final _ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));

  double get _width => widget.actions.length * _slot + 8;

  /// While the row is open, a touch anywhere else closes it and does nothing more (a tap on another server would select it).
  OverlayEntry? _shield;

  void _close() {
    _unshield();
    _ctl.animateTo(0, curve: Curves.easeOutCubic);
  }

  void _unshield() {
    _shield?.remove();
    _shield = null;
  }

  /// Covers the screen around the row, which keeps its buttons.
  void _shieldAround() {
    if (_shield != null || !mounted) return;
    final overlay = Overlay.of(context);
    final box = context.findRenderObject()! as RenderBox;
    final r = box.localToGlobal(Offset.zero, ancestor: overlay.context.findRenderObject()) & box.size;
    final touch = Listener(behavior: HitTestBehavior.opaque, onPointerDown: (_) => _close(), child: const SizedBox.expand());
    _shield = OverlayEntry(
      builder: (_) => Stack(children: [
        Positioned(left: 0, right: 0, top: 0, height: r.top, child: touch),
        Positioned(left: 0, right: 0, top: r.bottom, bottom: 0, child: touch),
        Positioned(left: 0, width: r.left, top: r.top, height: r.height, child: touch),
        Positioned(left: r.right, right: 0, top: r.top, height: r.height, child: touch),
      ]),
    );
    overlay.insert(_shield!);
  }

  @override
  void dispose() {
    if (_open == this) _open = null;
    _unshield();
    _ctl.dispose();
    super.dispose();
  }

  void _start(DragStartDetails _) {
    if (_open != this) _open?._close();
    _open = this;
  }

  /// A drag toward the row's start (left, or right in a right-to-left language) opens it.
  double _toStart(double dx) => context.isRtl ? dx : -dx;

  void _update(DragUpdateDetails d) => _ctl.value += _toStart(d.primaryDelta ?? 0) / _width;

  void _end(DragEndDetails d) {
    final v = _toStart(d.primaryVelocity ?? 0);
    final open = v > 300 || (v > -300 && _ctl.value > 0.5);
    if (!open) return _close();
    _ctl.animateTo(1, curve: Curves.easeOutCubic);
    _shieldAround();
  }

  @override
  Widget build(BuildContext context) {
    if (!context.isCompact) return widget.child;
    final swipe = widget.actions.isNotEmpty;
    final rtl = context.isRtl;
    return AnimatedBuilder(
      animation: _ctl,
      child: widget.child,
      builder: (context, child) {
        final shown = _ctl.value * _width;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: swipe ? _start : null,
          onHorizontalDragUpdate: swipe ? _update : null,
          onHorizontalDragEnd: swipe ? _end : null,
          onTap: shown > 0 ? _close : null,
          child: Stack(children: [
            // An open row takes no taps of its own: a tap closes it.
            Transform.translate(offset: Offset(rtl ? shown : -shown, 0), child: IgnorePointer(ignoring: shown > 0, child: child)),
            if (shown > 0)
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: shown,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: AlignmentDirectional.centerStart,
                    minWidth: _width,
                    maxWidth: _width,
                    child: Row(children: [
                      for (final a in widget.actions)
                        _Button(action: a, width: _slot, onTap: () {
                          _close();
                          a.onTap();
                        }),
                    ]),
                  ),
                ),
              ),
          ]),
        );
      },
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({required this.action, required this.width, required this.onTap});
  final SprSwipeAction action;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprPressable(
      onTap: onTap,
      semanticLabel: action.label,
      builder: (_, _, pressed, _) => SizedBox(
        width: width,
        // Small enough to leave the row some room above and below.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedOpacity(
              duration: Motion.fast,
              opacity: pressed ? 0.7 : 1,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: action.color, shape: BoxShape.circle),
                child: Icon(action.icon, size: 13, color: Colors.white),
              ),
            ),
            const SizedBox(height: 3),
            // Two lines at most: a two-word label ("Latency test") wraps in its slot instead of shrinking the icon with it.
            SizedBox(
              width: width - 4,
              child: Text(action.label, style: AppText.caption.copyWith(fontSize: 10, height: 1.15, color: c.inkSecondary), maxLines: 2, textAlign: TextAlign.center),
            ),
          ]),
        ),
      ),
    );
  }
}
