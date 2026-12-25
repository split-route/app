import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart' show isDesktop;
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/window_drag_zone.dart';

enum WaitStage { running, done, failed }

/// The whole window while something has to finish first: traffic running through the app's mark and splitting, what is going on in a
/// few words, and the [steps] it takes when they are known.
class WaitPage extends StatelessWidget {
  const WaitPage({super.key, required this.stage, required this.title, required this.body, this.steps = const [], this.step = 0, this.actions = const []});
  final WaitStage stage;
  final String title, body;
  final List<String> steps;

  /// The one under way; `steps.length` when all are done.
  final int step;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final still = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: c.ground,
      body: Stack(children: [
        SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WaitMark(stage: stage),
                  const SizedBox(height: Space.xl),
                  Semantics(liveRegion: true, child: _Fading(title, style: AppText.title.copyWith(color: c.ink))),
                  const SizedBox(height: Space.s),
                  _Fading(body, style: AppText.body.copyWith(color: c.inkSecondary, height: 1.5)),
                  AnimatedSize(
                    duration: still ? Duration.zero : kMed,
                    curve: Curves.easeOut,
                    child: actions.isNotEmpty
                        ? Padding(
                            padding: const EdgeInsets.only(top: Space.xl),
                            child: Wrap(alignment: WrapAlignment.center, spacing: Space.s, runSpacing: Space.s, children: actions),
                          )
                        : (steps.isEmpty ? const SizedBox(width: double.infinity) : Padding(padding: const EdgeInsets.only(top: Space.xxl), child: _Steps(steps, step))),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
        if (isDesktop) const PositionedDirectional(top: 0, start: 0, end: 0, height: 40, child: SprWindowDragZone()),
      ]),
    );
  }
}

/// A centered text that fades into the next one.
class _Fading extends StatelessWidget {
  const _Fading(this.text, {required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 300),
    child: SizedBox(key: ValueKey(text), width: double.infinity, child: Text(text, textAlign: TextAlign.center, style: style)),
  );
}

/// The steps side by side, joined by a line that fills as they are done.
class _Steps extends StatelessWidget {
  const _Steps(this.steps, this.step);
  final List<String> steps;
  final int step;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final still = MediaQuery.disableAnimationsOf(context);
    const size = 24.0;
    Widget line(bool drawn, bool full) => Expanded(
      child: drawn
          ? TweenAnimationBuilder<double>(
              tween: Tween(end: full ? 1 : 0),
              duration: still ? Duration.zero : const Duration(milliseconds: 450),
              curve: Curves.easeInOut,
              builder: (context, t, _) => LinearProgressIndicator(value: t, minHeight: 2, color: c.accent, backgroundColor: c.control),
            )
          : const SizedBox.shrink(),
    );
    Widget mark(int i) => SizedBox.square(
      dimension: size,
      child: AnimatedSwitcher(
        duration: still ? Duration.zero : kMed,
        transitionBuilder: (child, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: child)),
        child: i < step
            ? Container(
                key: const ValueKey('done'),
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Icon(LucideIcons.check, size: 14, color: Colors.white),
              )
            : i == step
            ? Padding(key: const ValueKey('now'), padding: const EdgeInsets.all(2), child: CircularProgressIndicator(strokeWidth: 2.4, color: c.accent, backgroundColor: c.control, value: still ? .3 : null))
            : Center(
                key: const ValueKey('later'),
                child: Container(width: 10, height: 10, decoration: BoxDecoration(color: c.control, shape: BoxShape.circle)),
              ),
      ),
    );
    return Row(
      children: [
        for (final (i, name) in steps.indexed)
          Expanded(
            child: Column(
              children: [
                Row(children: [line(i > 0, i <= step), const SizedBox(width: 6), mark(i), const SizedBox(width: 6), line(i < steps.length - 1, i < step)]),
                const SizedBox(height: Space.s),
                AnimatedDefaultTextStyle(
                  duration: still ? Duration.zero : kMed,
                  style: AppText.secondary.copyWith(color: i <= step ? c.ink : c.inkSecondary),
                  child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The app's icon with a route into it that leaves it as three. Light runs along them while something is going on; a check or a warning
/// takes its place after. Still when the system asks for reduced motion.
class WaitMark extends StatefulWidget {
  const WaitMark({super.key, required this.stage});
  final WaitStage stage;

  @override
  State<WaitMark> createState() => _WaitMarkState();
}

class _WaitMarkState extends State<WaitMark> with SingleTickerProviderStateMixin {
  late final _run = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  void _follow() {
    final moves = widget.stage == WaitStage.running && !MediaQuery.disableAnimationsOf(context);
    if (moves == _run.isAnimating) return;
    moves ? _run.repeat() : _run.stop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(WaitMark old) {
    super.didUpdateWidget(old);
    _follow();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final still = MediaQuery.disableAnimationsOf(context);
    final (icon, tone) = widget.stage == WaitStage.failed ? (LucideIcons.triangleAlert, c.danger) : (LucideIcons.check, c.success);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: 360,
          height: 200,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: widget.stage == WaitStage.running ? 0 : 1),
            duration: still ? Duration.zero : const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            builder: (context, over, child) => CustomPaint(
              painter: _RoutesPainter(_run, over: over, idle: c.control, end: widget.stage == WaitStage.failed ? c.control : tone, tones: [c.accent, c.accent, c.violet, c.success]),
              child: child,
            ),
            child: Center(
              child: SizedBox.square(
                dimension: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _run,
                      // Swells a little as the light reaches it.
                      builder: (_, child) => Transform.scale(scale: 1 + .035 * _swell(_run.value), child: child),
                      child: Image.asset('assets/app_icon.png', width: 104, height: 104, filterQuality: FilterQuality.medium),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: AnimatedScale(
                        scale: widget.stage == WaitStage.running ? 0 : 1,
                        duration: still ? Duration.zero : const Duration(milliseconds: 420),
                        curve: Curves.easeOutBack,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(color: tone, shape: BoxShape.circle, border: Border.all(color: c.ground, width: 3)),
                          child: Icon(icon, size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two waves a turn, each at the icon a third of its way in.
double _swell(double t) {
  final wave = (t * 2) % 1;
  final near = 1 - ((wave - _RoutesPainter.arrives) / .16).abs();
  return near <= 0 ? 0 : Curves.easeInOut.transform(near);
}

class _RoutesPainter extends CustomPainter {
  _RoutesPainter(this.run, {required this.over, required this.idle, required this.end, required this.tones}) : super(repaint: run);
  final Animation<double> run;

  /// From 0, running, to 1.
  final double over;
  final Color idle, end;

  /// Of the route in, then of the three out.
  final List<Color> tones;

  /// The part of a wave at which it is at the icon.
  static const arrives = .42;

  /// One in, three out.
  static List<PathMetric> _paths(Size size) => [
    Path()
      ..moveTo(0, size.height / 2)
      ..lineTo(size.width / 2, size.height / 2),
    for (final dy in const [-72.0, 0.0, 72.0])
      Path()
        ..moveTo(size.width / 2, size.height / 2)
        ..cubicTo(size.width * .74, size.height / 2, size.width * .72, size.height / 2 + dy, size.width, size.height / 2 + dy),
  ].map((p) => p.computeMetrics().first).toList();

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.saveLayer(box, Paint());
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2
      ..color = Color.lerp(idle, end, over)!;
    final routes = _paths(size);
    for (final m in routes) {
      canvas.drawPath(m.extractPath(0, m.length), line);
    }
    if (over < 1) {
      for (final offset in const [0.0, .5]) {
        final wave = ((run.value + offset) * 2) % 1;
        for (final (i, m) in routes.indexed) {
          // The three leave one after the other.
          final from = i == 0 ? 0.0 : arrives + (i - 1) * .05, long = i == 0 ? arrives : .46;
          final at = (wave - from) / long;
          if (at <= 0 || at >= 1) continue;
          final head = m.length * Curves.easeInOut.transform(at), tail = math.max(0.0, head - 46);
          final light = m.extractPath(tail, head);
          final strength = math.sin(at * math.pi) * (1 - over);
          canvas
            ..drawPath(
              light,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeCap = StrokeCap.round
                ..strokeWidth = 7
                ..color = tones[i].withValues(alpha: .45 * strength)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
            )
            ..drawPath(
              light,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeCap = StrokeCap.round
                ..strokeWidth = 3
                ..color = tones[i].withValues(alpha: strength),
            );
        }
      }
    }
    // The routes come from nowhere and go on.
    canvas
      ..drawRect(
        box,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = const LinearGradient(colors: [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)], stops: [0, .28, .72, 1]).createShader(box),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_RoutesPainter old) => old.over != over || old.idle != idle || old.end != end;
}
