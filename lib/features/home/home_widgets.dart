import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/basics.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';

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

class _PowerButtonState extends State<PowerButton> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));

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
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final p = widget.phase;
    final s = widget.size;
    final fill = switch (p) { Phase.on => c.success, Phase.connecting => c.accent.withValues(alpha: 0.15), _ => c.control };
    final icon = switch (p) { Phase.on => c.onSuccess, Phase.connecting => c.accent, _ => c.inkSecondary };
    final border = switch (p) { Phase.on => Colors.transparent, Phase.connecting => c.accent.withValues(alpha: 0.35), _ => c.hairline };
    return SizedBox(
      width: s + 28,
      height: s + 28,
      child: Stack(alignment: Alignment.center, children: [
        if (p == Phase.on)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (_, _) {
                final t = Curves.easeOut.transform(_pulse.value);
                return Container(
                  width: s * (1 + 0.32 * t),
                  height: s * (1 + 0.32 * t),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.success.withValues(alpha: 0.5 * (1 - t)), width: 2)),
                );
              },
            ),
          ),
        if (p == Phase.connecting)
          IgnorePointer(child: SizedBox(width: s + 8, height: s + 8, child: CircularProgressIndicator(strokeWidth: 2.5, color: c.accent, strokeCap: StrokeCap.round))),
        Pressable(
          onTap: widget.onPressed,
          semanticLabel: p == Phase.off || p == Phase.failed ? AppL10n.of(context).connect : AppL10n.of(context).disconnect,
          builder: (context, hover, pressed, focused) => AnimatedScale(
            scale: pressed ? 0.94 : (hover ? 1.03 : 1),
            duration: kFast,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              width: s,
              height: s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill,
                border: Border.all(color: focused ? c.accent : border, width: focused ? 2 : 1),
                boxShadow: [BoxShadow(color: c.success.withValues(alpha: p == Phase.on ? 0.28 : 0), blurRadius: 15, offset: const Offset(0, 10))],
              ),
              child: Icon(LucideIcons.power, size: s * 0.34, color: icon),
            ),
          ),
        ),
      ]),
    );
  }
}

/// HH:MM:SS since the connection came up, ticking each second.
class SessionClock extends StatefulWidget {
  const SessionClock({super.key, required this.since});
  final DateTime? since;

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
    final d = widget.since == null ? Duration.zero : DateTime.now().difference(widget.since!);
    return Text(uptime(d), style: Type.mono(16, 600).copyWith(color: context.c.ink));
  }
}

/// A row of the server box: a badge, a label over a value, and what trails.
class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value, this.mono = false, this.badge, this.icon, required this.tone, this.skeleton = false, this.trailing});
  final String label;
  final String value;
  final bool mono;
  final String? badge;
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
      child: Row(children: [
        SizedBox(
          width: 30,
          child: icon != null
              ? Icon(icon, size: 16, color: tone)
              : skeleton
                  ? Container(width: 30, height: 24, decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(6)))
                  : Container(
                      width: 30,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: tone.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                      child: Text(badge ?? '—', style: TextStyle(fontSize: badge == null ? 12 : 15, color: c.inkSecondary)),
                    ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            AnimatedSwitcher(duration: kFast, child: Text(label, key: ValueKey(label), style: Type.secondary.copyWith(color: c.inkSecondary), maxLines: 1)),
            const SizedBox(height: 2),
            SizedBox(
              height: 20,
              child: skeleton
                  ? Align(alignment: AlignmentDirectional.centerStart, child: Container(width: 110, height: 12, decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(4))))
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (mono ? Type.mono(14, 600) : inter(14, 600)).copyWith(color: c.ink)),
                    ),
            ),
          ]),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ]),
    );
  }
}

/// A switch card: the whole card is the button; the state is a chip under the title.
class StatusTile extends StatelessWidget {
  const StatusTile({super.key, required this.title, required this.icon, required this.tone, required this.value, required this.onChanged, this.idle = false, this.pending = false, this.enabled = true, this.tooltip});
  final String title;
  final IconData icon;
  final Color tone;
  final bool value;
  final VoidCallback? onChanged;
  final bool idle;
  final bool pending;
  final bool enabled;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final lit = value && !idle;
    final chip = lit ? l.chipOn : (idle ? l.chipIdle : l.chipOff);
    final card = Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Pressable(
        onTap: enabled && !pending ? onChanged : null,
        semanticLabel: title,
        tooltip: tooltip,
        builder: (context, hover, pressed, focused) => focusRing(
          context,
          focused,
          AnimatedContainer(
            duration: kFast,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Color.alphaBlend(hover && enabled ? c.hover : Colors.transparent, c.surface),
              borderRadius: BorderRadius.circular(Radii.card),
              border: Border.all(color: lit ? tone.withValues(alpha: 0.35) : c.hairline),
            ),
            child: Row(children: [
              IconTile(icon: icon, tone: lit ? tone : c.inkSecondary, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(title, style: Type.bodyStrong.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 5),
                  pending
                      ? SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.8, color: c.inkSecondary))
                      : AnimatedSwitcher(duration: kFast, child: Chip2(chip, key: ValueKey(chip), tone: lit ? c.success : c.inkSecondary)),
                ]),
              ),
            ]),
          ),
          radius: Radii.card,
        ),
      ),
    );
    return card;
  }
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
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: c.hairline)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          IconTile(icon: download ? LucideIcons.arrowDown : LucideIcons.arrowUp, tone: live ? tone : c.inkSecondary, size: 28),
          const SizedBox(width: 10),
          Expanded(child: Text(download ? l.download : l.upload, style: Type.bodyStrong.copyWith(color: c.ink))),
          Text(live ? l.speedLive : l.speedIdle, style: inter(12, 600, live ? tone : c.inkSecondary, 0.7)),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          height: 42,
          child: live
              ? Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(parts.value, maxLines: 1, style: inter(34, 700, c.ink, -1).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(parts.unit, style: inter(14, 600, tone)),
                ])
              // Not connected: a blank bar, not "0 bps" (that would be a measurement).
              : Align(alignment: AlignmentDirectional.centerStart, child: _Skeleton(width: 76, height: 26, radius: 8, color: c.control)),
        ),
        const SizedBox(height: 10),
        _LevelMeter(fraction: live ? speed / math.max(peak, floor) : 0, tone: tone, off: c.control),
        const SizedBox(height: 10),
        Divider(height: 1, thickness: 1, color: c.hairline),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _Stat(l.session, live ? bytesText(session) : null)),
          Expanded(child: _Stat(l.peak, live && peak > 0 ? speedText(peak, unit) : null)),
        ]),
      ]),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.width, required this.height, required this.radius, required this.color});
  final double width, height, radius;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(width: width, height: height, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)));
}

/// 24 rising bars, lit up to the speed's share of the session's peak (not a chart: no history).
class _LevelMeter extends StatelessWidget {
  const _LevelMeter({required this.fraction, required this.tone, required this.off});
  final double fraction;
  final Color tone, off;
  static const _count = 24;

  @override
  Widget build(BuildContext context) {
    final lit = (fraction.clamp(0.0, 1.0) * _count).round();
    return ExcludeSemantics(
      child: SizedBox(
        height: 22,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < _count; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                height: 8 + i * 0.5,
                decoration: BoxDecoration(color: i < lit ? tone : off, borderRadius: BorderRadius.circular(2)),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;

  /// Null: nothing to show yet, a blank bar.
  final String? value;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: inter(12, 400, c.inkSecondary)),
      const SizedBox(height: 4),
      SizedBox(
        height: 18,
        child: value == null
            ? Align(alignment: AlignmentDirectional.centerStart, child: _Skeleton(width: 44, height: 12, radius: 4, color: c.control))
            : Text(value!, style: inter(14, 600, c.ink).copyWith(fontFeatures: const [FontFeature.tabularFigures()]), maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    ]);
  }
}

/// The latency card: ping, jitter and loss of the active server over ten requests, with a gauge.
class LatencyCard extends ConsumerWidget {
  const LatencyCard({super.key, required this.connected, this.compact = false});
  final bool connected;
  final bool compact;

  ({String text, Color tone}) _band(AppL10n l, AppColors c, int ms) {
    if (ms < 150) return (text: l.latencyExcellent, tone: c.success);
    if (ms < 300) return (text: l.latencyGood, tone: c.success);
    if (ms < 1000) return (text: l.latencyFair, tone: c.warning);
    return (text: l.latencyPoor, tone: c.danger);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final st = ref.watch(latencyProvider);
    final r = connected ? st.result : null;
    final band = r == null ? null : _band(l, c, r.pingMs);
    // The gauge is the square root of a share of 1 s.
    final share = r == null ? 0.0 : math.sqrt((r.pingMs / 1000).clamp(0.0, 1.0));
    // The old app's card: the gauge carries the ping, "Connect to test" while off; jitter and loss sit in two tiles; the card is
    // no taller than the cards beside it, so nothing here may grow.
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: c.hairline)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          IconTile(icon: LucideIcons.activity, tone: connected ? c.accent : c.inkSecondary, size: 28),
          const SizedBox(width: 10),
          Text(l.latency, style: Type.bodyStrong.copyWith(color: c.ink)),
        ]),
        const SizedBox(height: 6),
        Center(
          child: SizedBox(
            width: 150,
            height: 88,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: share),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => CustomPaint(
                painter: _GaugePainter(value: v, track: c.control, color: band?.tone ?? c.inkSecondary),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 22),
                    child: r == null
                        ? Text(st.running ? l.latencyRunning : (connected ? '' : l.latencyConnectToTest), textAlign: TextAlign.center, style: Type.bodyStrong.copyWith(color: c.inkSecondary))
                        : Column(mainAxisSize: MainAxisSize.min, children: [
                            Text('${r.pingMs}', style: inter(26, 700, c.ink, -0.6).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                            Text('ms · ${band!.text}', style: Type.secondary.copyWith(color: band.tone)),
                          ]),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _tile(context, l.latencyJitter, r == null ? '—' : '${r.jitterMs} ms')),
          const SizedBox(width: 8),
          Expanded(child: _tile(context, l.latencyLoss, r == null ? '—' : '${(r.loss * 100).round()}%')),
        ]),
        const SizedBox(height: 10),
        AppButton(st.running ? '${st.progress}/10' : l.runLatencyTest, busy: st.running, onPressed: connected ? () => ref.read(latencyProvider.notifier).run() : null),
      ]),
    );
  }

  Widget _tile(BuildContext context, String label, String value) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: c.inset, borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Type.caption.copyWith(color: c.inkSecondary)),
        const SizedBox(height: 2),
        Text(value, style: Type.mono(12.5, 600).copyWith(color: c.ink)),
      ]),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.value, required this.track, required this.color});
  final double value;
  final Color track, color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.62), width: size.width - 16, height: (size.width - 16));
    const start = math.pi * 0.8, sweep = math.pi * 1.4;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, base..color = track);
    if (value > 0.001) canvas.drawArc(rect, start, sweep * value, false, base..color = color);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.color != color || old.track != track;
}
