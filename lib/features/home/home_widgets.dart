import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/flag_icon.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';

/// The speed readouts roll quickly: they change every poll, and each frame of a roll redraws the whole window.
const _speedRoll = TextRollerOptions(motion: CurveMotion(time: Motion.medium));

/// The ring around the connected button: once around, and how often it is drawn.
const _pulseTime = Duration(milliseconds: 2200);
const _pulseStep = Duration(milliseconds: 66);

/// The round switch of the connection: a pulse while connected and a spinner while connecting.
class PowerButton extends StatefulWidget {
  const PowerButton({super.key, required this.phase, required this.onPressed, this.size = 88});
  final Phase phase;
  final VoidCallback? onPressed;
  final double size;

  @override
  State<PowerButton> createState() => _PowerButtonState();
}

class _PowerButtonState extends State<PowerButton> {
  /// The ring's phase, 0 to 1 every 2.2 s, stepped at about 15 frames a second: each step is a frame of the whole window, and a ring
  /// this slow doesn't need more.
  final _pulse = ValueNotifier<double>(0);
  final _clock = Stopwatch();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(PowerButton old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final motion = !(WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations);
    if (widget.phase == Phase.on && motion) {
      if (_timer == null) {
        _clock.start();
        _timer = Timer.periodic(_pulseStep, (_) => _pulse.value = (_clock.elapsedMilliseconds % _pulseTime.inMilliseconds) / _pulseTime.inMilliseconds);
      }
    } else {
      _timer?.cancel();
      _timer = null;
      _clock.reset();
      _clock.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final p = widget.phase;
    final s = widget.size;
    final fill = switch (p) {
      Phase.on => c.success,
      Phase.connecting => c.accent.tint,
      _ => c.control,
    };
    final icon = switch (p) {
      Phase.on => c.onSuccess,
      Phase.connecting => c.accent,
      _ => c.inkSecondary,
    };
    final border = switch (p) {
      Phase.on => Colors.transparent,
      Phase.connecting => c.accent.outlineTone,
      _ => c.hairline,
    };
    return SizedBox(
      width: s + 28,
      height: s + 28,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (p == Phase.on)
            IgnorePointer(
              child: RepaintBoundary(
                child: ValueListenableBuilder<double>(
                  valueListenable: _pulse,
                  builder: (_, value, _) {
                    final t = Curves.easeOut.transform(value);
                    return Container(
                      width: s * (1 + 0.32 * t),
                      height: s * (1 + 0.32 * t),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Color.lerp(c.success.outlineTone, c.success.clear, t)!, width: 2),
                      ),
                    );
                  },
                ),
              ),
            ),
          if (p == Phase.connecting)
            IgnorePointer(
              child: SizedBox(
                width: s + 8,
                height: s + 8,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: c.accent, strokeCap: StrokeCap.round),
              ),
            ),
          SprPressable(
            onTap: widget.onPressed,
            semanticLabel: p == Phase.off || p == Phase.failed ? AppL10n.of(context).connect : AppL10n.of(context).disconnect,
            // The ring stands off the button: on its own green it would be hard to see.
            builder: (context, hover, pressed, focused) => focusRing(
              context,
              focused,
              Padding(
                padding: const EdgeInsets.all(Space.xs),
                child: AnimatedScale(
                  scale: pressed ? 0.96 : 1,
                  duration: Motion.fast,
                  child: AnimatedContainer(
                    duration: Motion.medium,
                    curve: Curves.easeOutCubic,
                    width: s,
                    height: s,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hover ? Color.alphaBlend(c.hover, fill) : fill,
                      border: Border.all(color: border),
                    ),
                    child: Icon(LucideIcons.power, size: s * 0.34, color: icon),
                  ),
                ),
              ),
              radius: Radii.full,
            ),
          ),
        ],
      ),
    );
  }
}

/// HH:MM:SS since the connection came up, or left until [until], ticking each second.
class SessionClock extends StatefulWidget {
  const SessionClock({super.key, required this.since, this.until});
  final DateTime? since, until;

  @override
  State<SessionClock> createState() => _SessionClockState();
}

class _SessionClockState extends State<SessionClock> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final (since, until) = (widget.since, widget.until);
    return Text(until != null ? countdown(until.difference(now)) : uptime(since == null ? Duration.zero : now.difference(since)), style: context.t.bodyStrong.tabular.copyWith(color: context.c.ink));
  }
}

/// A row of the server box: a badge, a label over a value, and what trails.
class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value, this.mono = false, this.badge, this.network = '', this.icon, required this.tone, this.skeleton = false, this.trailing, this.more = 0, this.flags = const []});
  final String label;
  final String value;

  /// An address: smaller when it does not fit, where a name is cut.
  final bool mono;

  /// How many others there are, written after the value.
  final int more;

  /// Drawn after the value, each over the one before it: the first [_maxFlags], then a circle with how many others there are.
  final List<String> flags;
  final String? badge;

  /// The key of the network the address belongs to: its mark is drawn at the flag's corner.
  final String network;
  final IconData? icon;
  final Color tone;
  final bool skeleton;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    final strong = t.bodyStrong.copyWith(color: c.ink);
    return Container(
      constraints: BoxConstraints(minHeight: context.controls.row),
      padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s),
      child: Row(
        children: [
          SizedBox(
            width: TileSize.row,
            child: icon != null
                ? Icon(icon, size: IconSize.m, color: tone)
                : skeleton
                ? const SprSkeleton(width: TileSize.row, height: IconSize.xl)
                : badge != null
                ? Center(child: SprFlagIcon(badge!, size: IconSize.xl, network: network))
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: Space.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // A plain cross-fade, the words aligned at the start so they don't shift while one replaces the other.
                AnimatedSwitcher(
                  duration: Motion.fast,
                  layoutBuilder: (current, previous) => Stack(alignment: AlignmentDirectional.centerStart, children: [...previous, ?current]),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    style: t.label.copyWith(color: c.inkSecondary),
                    maxLines: 1,
                  ),
                ),
                SizedBox(
                  height: strong.fontSize! * strong.height! + strong.growth(context),
                  child: skeleton
                      ? const Align(alignment: AlignmentDirectional.centerStart, child: SprSkeleton(width: 110))
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: flags.isNotEmpty ? _flagged(context, strong) : mono ? _address(context, strong) : _name(context, strong),
                        ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: Space.s), trailing!],
        ],
      ),
    );
  }

  // As high as the line of text, so nothing is scaled down.
  static const _flag = 20.0, _step = 15.0;
  static const _maxFlags = 3;

  Widget _flagged(BuildContext context, TextStyle style) {
    final hidden = flags.length - _maxFlags;
    final marks = [
      for (final f in flags.take(_maxFlags)) SprFlagIcon(f, size: _flag),
      if (hidden > 0) _hiddenFlags(hidden, context),
    ];
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SprRollText(value, style: style),
          const SizedBox(width: Space.m),
          SizedBox(
            width: _flag + _step * (marks.length - 1),
            height: _flag,
            child: Stack(
              children: [
                for (final (i, mark) in marks.indexed)
                  PositionedDirectional(
                    start: _step * i,
                    child: i == marks.length - 1
                        ? mark
                        : ClipPath(clipper: _UnderNext(Directionality.of(context) == TextDirection.rtl ? -_step : _step), child: mark),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hiddenFlags(int count, BuildContext context) => Container(
    width: _flag,
    height: _flag,
    padding: const EdgeInsets.all(Space.hair),
    alignment: Alignment.center,
    decoration: BoxDecoration(color: context.c.control, shape: BoxShape.circle),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text('+$count', textDirection: TextDirection.ltr, style: context.t.caption.copyWith(color: context.c.ink)),
    ),
  );

  Widget _address(BuildContext context, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SprRollText(value, style: style.tabular),
        if (more > 0) ...[
          const SizedBox(width: Space.s),
          Text('+$more', textDirection: TextDirection.ltr, style: style.copyWith(color: context.c.inkSecondary)),
        ],
      ],
    ),
  );

  /// Rolls to another name. One that does not fit ends in an ellipsis, which rolling text can't have.
  Widget _name(BuildContext context, TextStyle style) => LayoutBuilder(
    builder: (context, box) {
      final text = TextPainter(
        text: TextSpan(text: value, style: DefaultTextStyle.of(context).style.merge(style)),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final fits = text.width <= box.maxWidth;
      text.dispose();
      return FittedBox(
        fit: BoxFit.scaleDown, // for the height, with larger system text
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth),
          child: fits ? SprRollText(value, style: style) : SprFadeText(value, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      );
    },
  );
}

/// Cuts out of a round flag the place of the next one, [step] to its right, and a gap around it: empty, so that it is right on any
/// background.
class _UnderNext extends CustomClipper<Path> {
  const _UnderNext(this.step);
  final double step;
  static const _gap = 2.0;

  @override
  Path getClip(Size size) => Path.combine(
    PathOperation.difference,
    Path()..addRect(Offset.zero & size),
    Path()..addOval((Offset(step, 0) & size).inflate(_gap)),
  );

  @override
  bool shouldReclip(_UnderNext old) => old.step != step;
}

/// Download or upload: the speed now, a 28-bar level meter, and the session's bytes and peak.
class SpeedCard extends ConsumerWidget {
  const SpeedCard({super.key, required this.download, required this.live});
  final bool download;
  final bool live;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final t = ref.watch(trafficProvider);
    final unit = ref.pref(K.speedUnit) == 'bytes' ? SpeedUnit.bytes : SpeedUnit.bits;
    final history = download ? t.downHistory : t.upHistory;
    // The average of the last 3 s, like the macOS app: a figure that jumps every second can't be read.
    final recent = history.length <= 3 ? history : history.sublist(history.length - 3);
    final speed = recent.isEmpty ? 0.0 : recent.reduce((a, b) => a + b) / recent.length;
    final peak = download ? t.peakDown : t.peakUp;
    final session = download ? t.sessionDown : t.sessionUp;
    final parts = speedParts(speed, unit);
    final tone = download ? c.dataDown : c.dataUp;
    // The meter is scaled to the session's peak and never under 2 Mbps / 500 Kbps.
    final floor = download ? 250000.0 : 62500.0;
    return SprCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SprCardHeader(download ? l.download : l.upload, icon: download ? LucideIcons.arrowDown : LucideIcons.arrowUp, tone: tone, quiet: true),
          const SizedBox(height: Space.m),
          // Not connected: a blank bar, not "0 bps" (that would be a measurement).
          SprMetric(live ? parts.value : null, parts.unit, options: _speedRoll),
          const SizedBox(height: Space.s),
          _LevelMeter(fraction: live ? speed / math.max(peak, floor) : 0, tone: tone, off: c.control),
          const SizedBox(height: Space.m),
          Row(
            spacing: Space.s,
            children: [
              Expanded(child: SprFigure(l.session, live ? bytesText(session) : null, options: _speedRoll)),
              Expanded(child: SprFigure(l.peak, live && peak > 0 ? speedText(peak, unit) : null, options: _speedRoll)),
            ],
          ),
        ],
      ),
    );
  }
}

/// 24 rising bars, lit up to the speed's share of the session's peak (not a chart: no history).
class _LevelMeter extends StatelessWidget {
  const _LevelMeter({required this.fraction, required this.tone, required this.off});
  final double fraction;
  final Color tone, off;

  @override
  Widget build(BuildContext context) {
    // One painter and two tweens, not an animated widget per bar: the level fills bars smoothly, the color fades between grey and tone.
    return ExcludeSemantics(
      child: SizedBox(
        height: IconSize.l,
        child: RepaintBoundary(
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: tone),
            duration: Motion.medium,
            builder: (_, color, _) => TweenAnimationBuilder<double>(
              tween: Tween(end: fraction.clamp(0.0, 1.0)),
              duration: Motion.medium,
              curve: Curves.easeOut,
              builder: (_, level, _) => CustomPaint(painter: _MeterPainter(level, color ?? tone, off), size: Size.infinite),
            ),
          ),
        ),
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  _MeterPainter(this.level, this.tone, this.off);
  final double level;
  final Color tone, off;
  static const _count = 24;
  static const _gap = Space.hair;

  @override
  void paint(Canvas canvas, Size size) {
    final w = (size.width - _gap * (_count - 1)) / _count;
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      // A bar is lit as far as the level has reached it.
      paint.color = Color.lerp(off, tone, (level * _count - i).clamp(0.0, 1.0))!;
      final h = 8 + i * 0.5;
      canvas.drawRRect(RRect.fromLTRBR(i * (w + _gap), size.height - h, i * (w + _gap) + w, size.height, const Radius.circular(Space.hair)), paint);
    }
  }

  @override
  bool shouldRepaint(_MeterPainter old) => old.level != level || old.tone != tone || old.off != off;
}

/// The tone of a ping: green up to 300 ms, amber up to a second, red beyond.
Color latencyTone(AppColors c, int ms) => ms < 300 ? c.success : (ms < 1000 ? c.warning : c.danger);

/// The ping of the server carrying the traffic, from the service's own measurement; nothing until there is one.
class LatencyBadge extends ConsumerWidget {
  const LatencyBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ms = ref.watch(latencyProvider.select((s) => s.result?.pingMs ?? 0));
    // Fades in when the first result lands, and out when it goes.
    return AnimatedSwitcher(
      duration: Motion.medium,
      child: ms <= 0
          ? const SizedBox.shrink(key: ValueKey('none'))
          : SprPill('$ms ms', key: const ValueKey('ms'), tone: latencyTone(context.c, ms)),
    );
  }
}

/// A card that only opens something: an icon, a name, and what it is set to.
class NavTile extends StatelessWidget {
  const NavTile({super.key, required this.title, required this.icon, required this.tone, required this.note, required this.onTap});
  final String title, note;
  final IconData icon;

  /// Of the icon: which one is chosen, or that it is on.
  final Color tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    return SprCard(
      onTap: onTap,
      label: '$title, $note',
      padding: const EdgeInsets.all(Space.m),
      child: Row(
        children: [
          SprIconTile(icon: icon, tone: tone),
          const SizedBox(width: Space.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: t.bodyStrong.copyWith(color: c.ink), maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(note, style: t.label.copyWith(color: c.inkSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SprChevron(size: IconSize.s),
        ],
      ),
    );
  }
}
