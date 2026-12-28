import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../../core/format.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/flag_icon.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';

/// The speed readouts roll quickly: they change every poll, and each frame of a roll redraws the whole window.
const _speedRoll = TextRollerOptions(motion: CurveMotion(time: Duration(milliseconds: 250)));

/// True while the connection is not up: every icon on Home is grey then.
class HomeIdle extends InheritedWidget {
  const HomeIdle({super.key, required this.idle, required super.child});
  final bool idle;
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<HomeIdle>()?.idle ?? false;
  @override
  bool updateShouldNotify(HomeIdle old) => idle != old.idle;
}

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
        _timer = Timer.periodic(const Duration(milliseconds: 66), (_) => _pulse.value = (_clock.elapsedMilliseconds % 2200) / 2200);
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
      Phase.connecting => c.accent.withValues(alpha: 0.15),
      _ => c.control,
    };
    final icon = switch (p) {
      Phase.on => c.onSuccess,
      Phase.connecting => c.accent,
      _ => c.inkSecondary,
    };
    final border = switch (p) {
      Phase.on => Colors.transparent,
      Phase.connecting => c.accent.withValues(alpha: 0.35),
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
                        border: Border.all(color: c.success.withValues(alpha: 0.5 * (1 - t)), width: 2),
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
            builder: (context, hover, pressed, focused) => AnimatedScale(
              scale: pressed ? 0.96 : 1,
              duration: Motion.fast,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                width: s,
                height: s,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hover ? Color.alphaBlend(c.hover, fill) : fill,
                  border: Border.all(color: focused ? c.accent : border, width: focused ? 2 : 1),
                ),
                child: Icon(LucideIcons.power, size: s * 0.34, color: icon),
              ),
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
    return Text(until != null ? countdown(until.difference(now)) : uptime(since == null ? Duration.zero : now.difference(since)), style: AppText.mono(16, 600).copyWith(color: context.c.ink));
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
    final idle = HomeIdle.of(context);
    final tone = idle ? c.inkSecondary : this.tone;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: icon != null
                ? Icon(icon, size: 16, color: tone)
                : skeleton
                ? Container(
                    width: 30,
                    height: 24,
                    decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(6)),
                  )
                : badge != null
                ? Center(child: SprFlagIcon(badge!, size: 24, network: network))
                : Container(
                    width: 30,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: tone.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                    child: Text('—', style: TextStyle(fontSize: 12, color: c.inkSecondary)),
                  ),
          ),
          const SizedBox(width: 14),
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
                    style: AppText.secondary.copyWith(color: c.inkSecondary),
                    maxLines: 1,
                  ),
                ),
                const SizedBox(height: 2),
                SizedBox(
                  height: 20,
                  child: skeleton
                      ? Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            width: 110,
                            height: 12,
                            decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(4)),
                          ),
                        )
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: flags.isNotEmpty ? _flagged(context, c) : mono ? _address(c) : _name(context, c),
                        ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }

  // As high as the line of text, so nothing is scaled down.
  static const _flag = 20.0, _step = 15.0;
  static const _maxFlags = 3;

  Widget _flagged(BuildContext context, AppColors c) {
    final hidden = flags.length - _maxFlags;
    final marks = [
      for (final f in flags.take(_maxFlags)) SprFlagIcon(f, size: _flag),
      if (hidden > 0) _hiddenFlags(hidden, c),
    ];
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SprRollText(value, style: fontStyle(14, 600, c.ink)),
          const SizedBox(width: 12),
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

  Widget _hiddenFlags(int count, AppColors c) => Container(
    width: _flag,
    height: _flag,
    padding: const EdgeInsets.all(3),
    alignment: Alignment.center,
    decoration: BoxDecoration(color: c.control, shape: BoxShape.circle),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text('+$count', textDirection: TextDirection.ltr, style: fontStyle(10, 600, c.ink)),
    ),
  );

  Widget _address(AppColors c) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SprRollText(value, style: AppText.mono(14, 600).copyWith(color: c.ink)),
        if (more > 0) ...[
          const SizedBox(width: 8),
          Text('+$more', textDirection: TextDirection.ltr, style: fontStyle(14, 600, c.inkSecondary)),
        ],
      ],
    ),
  );

  /// Rolls to another name. One that does not fit ends in an ellipsis, which rolling text can't have.
  Widget _name(BuildContext context, AppColors c) => LayoutBuilder(
    builder: (context, box) {
      final style = fontStyle(14, 600, c.ink);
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

/// A warning (or an [error]) across the bottom of the power card.
class HomeAlert extends StatelessWidget {
  const HomeAlert(this.text, {super.key, this.error = false, required this.icon, this.actions = const []});
  final String text;
  final bool error;
  final IconData icon;
  final List<(String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tone = error ? c.danger : c.warning;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(Radii.panel),
          border: Border.all(color: tone.withValues(alpha: 0.3)),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            // Two buttons beside the text leave it no room on a phone.
            final below = box.maxWidth < 420 && actions.isNotEmpty;
            // Beside the text they are low enough for the box to be as high as one without buttons.
            final buttons = [for (final (label, onTap) in actions) SprButton(label, height: below ? null : 32, onPressed: onTap)];
            final message = Row(
              children: [
                Icon(icon, size: 18, color: tone),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(text, style: AppText.body.copyWith(color: c.ink)),
                  ),
                ),
                if (!below) for (final b in buttons) Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: b),
              ],
            );
            if (!below) return message;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                message,
                const SizedBox(height: 4),
                Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: buttons),
                const SizedBox(height: 6),
              ],
            );
          },
        ),
      ),
    );
  }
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
    final tone = download ? c.success : c.warning;
    // The meter is scaled to the session's peak and never under 2 Mbps / 500 Kbps.
    final floor = download ? 250000.0 : 62500.0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: c.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SprIconTile(icon: download ? LucideIcons.arrowDown : LucideIcons.arrowUp, tone: live ? tone : c.inkSecondary, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(download ? l.download : l.upload, style: AppText.bodyStrong.copyWith(color: c.ink)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 42,
            child: live
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: TextRoller(parts.value, style: fontStyle(34, 600, c.ink, -1), options: _speedRoll),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextRoller(parts.unit, style: fontStyle(14, 600, tone), options: _speedRoll),
                    ],
                  )
                // Not connected: a blank bar, not "0 bps" (that would be a measurement).
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _Skeleton(width: 76, height: 26, radius: 8, color: c.control),
                  ),
          ),
          const SizedBox(height: 10),
          _LevelMeter(fraction: live ? speed / math.max(peak, floor) : 0, tone: tone, off: c.control),
          const SizedBox(height: 10),
          Divider(height: 1, thickness: 1, color: c.hairline),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _Stat(l.session, live ? bytesText(session) : null)),
              Expanded(child: _Stat(l.peak, live && peak > 0 ? speedText(peak, unit) : null)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.width, required this.height, required this.radius, required this.color});
  final double width, height, radius;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
  );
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
        height: 22,
        child: RepaintBoundary(
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: tone),
            duration: const Duration(milliseconds: 300),
            builder: (_, color, _) => TweenAnimationBuilder<double>(
              tween: Tween(end: fraction.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 300),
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
  static const _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = (size.width - _gap * (_count - 1)) / _count;
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      // A bar is lit as far as the level has reached it.
      paint.color = Color.lerp(off, tone, (level * _count - i).clamp(0.0, 1.0))!;
      final h = 8 + i * 0.5;
      canvas.drawRRect(RRect.fromLTRBR(i * (w + _gap), size.height - h, i * (w + _gap) + w, size.height, const Radius.circular(2)), paint);
    }
  }

  @override
  bool shouldRepaint(_MeterPainter old) => old.level != level || old.tone != tone || old.off != off;
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;

  /// Null: nothing to show yet, a blank bar.
  final String? value;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: fontStyle(12, 400, c.inkSecondary)),
        const SizedBox(height: 4),
        SizedBox(
          height: 18,
          child: value == null
              ? Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _Skeleton(width: 44, height: 12, radius: 4, color: c.control),
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: SprRollText(value!, style: fontStyle(14, 600, c.ink), options: _speedRoll),
                ),
        ),
      ],
    );
  }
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
          : SprChip('$ms ms', key: const ValueKey('ms'), tone: latencyTone(context.c, ms)),
    );
  }
}

/// A card that only leads to another page: an icon, a title, and a chevron (or a note while there is no page yet, [onTap] null).
class NavTile extends StatelessWidget {
  const NavTile({super.key, required this.title, required this.icon, required this.tone, this.onTap, this.note, this.noteIcon});
  final String title;
  final IconData icon;
  final Color tone;
  final VoidCallback? onTap;
  final String? note;

  /// Before the note.
  final IconData? noteIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Opacity(
      opacity: onTap == null ? 0.6 : 1,
      child: SprPressable(
        onTap: onTap,
        semanticLabel: title,
        builder: (context, hover, pressed, focused) => focusRing(
          context,
          focused,
          AnimatedContainer(
            duration: Motion.fast,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Color.alphaBlend(hover && onTap != null ? c.hover : Colors.transparent, c.surface),
              borderRadius: BorderRadius.circular(Radii.card),
              border: Border.all(color: c.hairline),
            ),
            child: Row(
              children: [
                SprIconTile(icon: icon, tone: onTap == null ? c.inkSecondary : tone, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppText.bodyStrong.copyWith(color: c.ink), maxLines: 2, overflow: TextOverflow.ellipsis),
                      if (note != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (noteIcon != null) ...[Icon(noteIcon, size: 13, color: c.inkSecondary), const SizedBox(width: 5)],
                            Flexible(child: Text(note!, style: AppText.secondary.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (onTap != null) SprChevron(size: 14, color: c.inkSecondary.withValues(alpha: 0.6)),
              ],
            ),
          ),
          radius: Radii.card,
        ),
      ),
    );
  }
}
