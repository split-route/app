import 'dart:async';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../more/tool_page.dart';
import 'usage_card.dart';

/// From More or Home: a phone has no Statistics in its bottom bar.
void openStatistics(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.statistics, const StatisticsPage());

class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});
  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  /// What was on screen before a range's data finished loading: shown meanwhile, so the numbers and charts change once, not through zero.
  List<StatBucket> _last = const [];

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final range = ref.watch(statsRangeProvider);
    // Not behind the details or the page with the whole list, which stand still.
    if (ModalRoute.isCurrentOf(context) ?? true) ref.watch(statsLiveProvider(range == StatsRange.today));
    final unit = ref.pref(K.speedUnit) == 'bytes' ? SpeedUnit.bytes : SpeedUnit.bits;
    final loading = !ref.watch(statsRowsProvider(range)).hasValue;
    final fresh = ref.watch(statsProvider(range));
    final data = loading ? _last : fresh;
    if (!loading) _last = fresh;
    final on = ref.pref(K.statistics);
    final hasData = data.any((b) => b.down + b.up > 0);

    int sum(int Function(StatBucket) f) => data.fold(0, (a, b) => a + f(b));
    final proxyDown = sum((b) => b.proxyDown), directDown = sum((b) => b.directDown);
    final proxyUp = sum((b) => b.proxyUp), directUp = sum((b) => b.directUp);
    final peakDown = data.fold<int>(0, (a, b) => math.max(a, b.peakDown));
    final peakUp = data.fold<int>(0, (a, b) => math.max(a, b.peakUp));

    return SprPageScaffold(
      title: l.statistics,
      leading: context.isCompact ? const ToolBack() : null,
      actions: SprRoundButton(icon: LucideIcons.ellipsis, tooltip: l.statsOptions, onPressed: () => showStatisticsOptions(context, ref)),
      children: [
        // Slides down from above, with what is under it, and back.
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium,
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, a) => SizeTransition(sizeFactor: a, alignment: Alignment.bottomCenter, child: FadeTransition(opacity: a, child: child)),
          child: on ? const SizedBox(width: double.infinity) : const Padding(padding: EdgeInsets.only(bottom: 16), child: _Stopped()),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SprSegmentTabs<StatsRange>(
              options: StatsRange.values,
              selected: range,
              expand: context.isCompact,
              label: (r) => statsRangeLabel(l, r),
              onChanged: (r) => ref.setPref(K.statsRange, r.name),
            ),
          ),
        ),
        LayoutBuilder(builder: (context, box) {
          // Side by side the cards are narrow and the wave runs under their text: it is much fainter there.
          final row = box.maxWidth >= kCardRowMin;
          final cards = [
            _TotalCard(title: l.totalDownload, icon: LucideIcons.arrowDown, tone: c.success, total: proxyDown + directDown, proxy: proxyDown, direct: directDown, shape: 0, quiet: row),
            _TotalCard(title: l.totalUpload, icon: LucideIcons.arrowUp, tone: c.warning, total: proxyUp + directUp, proxy: proxyUp, direct: directUp, shape: 1, quiet: row),
            _PeakCard(down: peakDown.toDouble(), up: peakUp.toDouble(), unit: unit, shape: 2, quiet: row),
          ];
          if (!row) {
            return Column(children: [for (final w in cards) Padding(padding: const EdgeInsets.only(bottom: 12), child: w)]);
          }
          return IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var i = 0; i < cards.length; i++) ...[if (i > 0) const SizedBox(width: 12), Expanded(child: cards[i])],
            ]),
          );
        }),
        const SizedBox(height: 16),
        UsageCard(range: range),
        if (loading && !hasData)
          const SizedBox(height: 280)
        else if (!hasData)
          SprPanel(child: Padding(padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 16), child: Center(child: Text(l.nothingRecorded, textAlign: TextAlign.center, style: AppText.body.copyWith(color: c.inkSecondary)))))
        else ...[
          _ChartCard(title: l.trafficChart, legend: [(l.viaServer, c.success), (l.viaDirect, c.accent)], child: _Rise(builder: (grow) => _TrafficChart(data: data, range: range, grow: grow))),
          const SizedBox(height: 16),
          _ChartCard(title: l.speedChart, hint: l.speedChartHint, legend: [(l.download, c.accent), (l.upload, c.violet)], child: _Rise(builder: (grow) => _SpeedChart(data: data, range: range, unit: unit, grow: grow))),
        ],
      ],
    );
  }
}

/// Says that nothing is recorded now, above what was, and turns it on.
class _Stopped extends ConsumerWidget {
  const _Stopped();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    return SprPanel(
      radius: Radii.card,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
      child: Row(children: [
        SprIconTile(icon: LucideIcons.circlePause, tone: c.warning),
        const SizedBox(width: 12),
        Expanded(child: Text(l.statsOff, style: AppText.bodyStrong.copyWith(color: c.ink))),
        const SizedBox(width: 12),
        SprButton(l.statsTurnOn, onPressed: () => unawaited(ref.read(trafficLogProvider.notifier).setRecording(K.statistics, true))),
      ]),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.title, required this.icon, required this.tone, required this.total, required this.proxy, required this.direct, required this.shape, required this.quiet});
  final int shape;
  final bool quiet;
  final String title;
  final IconData icon;
  final Color tone;
  final int total, proxy, direct;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final p = bytesText(total).split(' ');
    return _StatCard(
      tone: tone,
      shape: shape,
      quiet: quiet,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [SprIconTile(icon: icon, tone: tone), const SizedBox(width: 10), Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(color: c.inkSecondary)))]),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          TextRoller(p[0], style: fontStyle(28, 600, c.ink, -0.8)),
          const SizedBox(width: 6),
          TextRoller(p[1], style: AppText.body.copyWith(color: c.inkSecondary)),
        ]),
        const SizedBox(height: 14),
        _SplitValues(l.viaServer, bytesText(proxy), l.viaDirect, bytesText(direct), tight: quiet),
      ]),
    );
  }
}

class _PeakCard extends StatelessWidget {
  const _PeakCard({required this.down, required this.up, required this.unit, required this.shape, required this.quiet});
  final int shape;
  final bool quiet;
  final double down, up;
  final SpeedUnit unit;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final d = speedParts(down, unit);
    return _StatCard(
      tone: c.accent,
      shape: shape,
      quiet: quiet,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [SprIconTile(icon: LucideIcons.gauge, tone: c.accent), const SizedBox(width: 10), Flexible(child: Text(l.peakSpeed, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(color: c.inkSecondary)))]),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          TextRoller(d.value, style: fontStyle(28, 600, c.ink, -0.8)),
          const SizedBox(width: 6),
          TextRoller(d.unit, style: AppText.body.copyWith(color: c.inkSecondary)),
        ]),
        const SizedBox(height: 14),
        _SplitValues(l.download, speedText(down, unit), l.upload, speedText(up, unit), tight: quiet),
      ]),
    );
  }
}

/// Two values side by side, each a small label over its value, with a thin divider between them.
class _SplitValues extends StatelessWidget {
  const _SplitValues(this.labelA, this.valueA, this.labelB, this.valueB, {required this.tight});
  final String labelA, valueA, labelB, valueB;

  /// In a narrow card: smaller, and closer together.
  final bool tight;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget cell(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppText.secondary.copyWith(color: c.inkSecondary)),
          const SizedBox(height: 2),
          Text(value, textDirection: TextDirection.ltr, style: tight ? fontStyle(12, 600, c.ink) : AppText.bodyStrong.copyWith(color: c.ink)),
        ]);
    final values = IntrinsicHeight(
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        cell(labelA, valueA),
        Padding(padding: EdgeInsets.symmetric(horizontal: tight ? 10 : 18), child: VerticalDivider(width: 1, thickness: 1, color: c.hairline)),
        cell(labelB, valueB),
      ]),
    );
    // Two long speeds in the narrowest card get a little smaller.
    return tight ? FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: values) : values;
  }
}

/// A statistics card. On a phone its right part carries a fixed, decorative wave in the card's color (not data), running to the card's
/// right and bottom edges: it fills the space the way the line charts of the reference design do.
class _StatCard extends StatelessWidget {
  const _StatCard({required this.tone, required this.shape, required this.quiet, required this.child});
  final bool quiet;
  final Color tone;
  final int shape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The Panel clips to its rounded corners, so a wave with no padding around it follows them. It sits quietly in the background: a
    // lot fainter still, and with no dot, when the three cards are side by side (quiet).
    final strength = quiet ? 0.1 : 0.4;
    return SprPanel(
      radius: Radii.card,
      child: Stack(children: [
        Positioned.fill(
          child: IgnorePointer(
            child: LayoutBuilder(
              builder: (context, box) => Align(
                alignment: AlignmentDirectional.centerEnd,
                // A wide card keeps the wave a fixed width at its end instead of stretching it across.
                child: SizedBox(width: math.min(box.maxWidth * 0.58, 340), height: box.maxHeight, child: CustomPaint(painter: _WavePainter(tone, shape, context.isRtl, strength, dot: !quiet))),
              ),
            ),
          ),
        ),
        Padding(padding: quiet ? const EdgeInsets.fromLTRB(12, 16, 12, 16) : const EdgeInsets.all(16), child: child),
      ]),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter(this.color, this.shape, this.rtl, this.strength, {required this.dot});
  final bool dot;
  final double strength;
  final Color color;
  final int shape;
  final bool rtl;

  // Height above the bottom (0..1) at even steps from the left: a rise, a dip, then a higher rise that ends near the edge.
  static const _shapes = [
    [0.18, 0.34, 0.58, 0.4, 0.44, 0.82, 0.7],
    [0.22, 0.3, 0.5, 0.56, 0.38, 0.62, 0.78],
    [0.16, 0.42, 0.62, 0.36, 0.5, 0.84, 0.72],
  ];

  // Where along the width the dot sits (a fraction), per shape: on the line, near its end but not at it.
  static const _dots = [
    [0.88],
    [0.82],
    [0.92],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final color = this.color.withValues(alpha: this.color.a * strength);
    final ys = _shapes[shape % _shapes.length];
    double x(double t) => (rtl ? 1 - t : t) * size.width;
    final pts = [for (var i = 0; i < ys.length; i++) Offset(x(i / (ys.length - 1)), size.height - ys[i] * size.height * 0.85)];
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i], b = pts[i + 1], mid = (a.dx + b.dx) / 2;
      line.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    final fill = Path.from(line)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();
    final box = Offset.zero & size;
    // Fades in from the side that meets the text, so there is no hard edge there.
    final from = rtl ? Alignment.centerRight : Alignment.centerLeft, to = rtl ? Alignment.centerLeft : Alignment.centerRight;
    canvas.saveLayer(box, Paint());
    canvas.drawPath(fill, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.02)]).createShader(box));
    canvas.drawRect(box, Paint()..blendMode = BlendMode.dstIn..shader = LinearGradient(begin: from, end: to, colors: const [Color(0x00000000), Color(0xFF000000)], stops: const [0, 0.4]).createShader(box));
    canvas.restore();
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(begin: from, end: to, colors: [color.withValues(alpha: 0), color], stops: const [0, 0.35]).createShader(box),
    );
    if (!dot) return;
    final metric = line.computeMetrics().first;
    for (final f in _dots[shape % _dots.length]) {
      // The point of the line at that share of the width.
      Offset at = pts.first;
      for (var d = 0.0; d <= metric.length; d += 1) {
        final p = metric.getTangentForOffset(d)!.position;
        at = p;
        if (((p.dx / size.width) - (rtl ? 1 - f : f)).abs() < 0.004) break;
      }
      canvas.drawCircle(at, 7, Paint()..color = color.withValues(alpha: 0.25));
      canvas.drawCircle(at, 3.4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color || old.shape != shape || old.rtl != rtl || old.strength != strength || old.dot != dot;
}

/// Builds its chart with `grow` 0 on the first frame and 1 on the next, so the chart's own implicit animation draws it rising when it
/// first appears. Later data changes animate from what is shown.
class _Rise extends StatefulWidget {
  const _Rise({required this.builder});
  final Widget Function(double grow) builder;
  @override
  State<_Rise> createState() => _RiseState();
}

class _RiseState extends State<_Rise> {
  double _grow = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _grow = 1);
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(_grow);
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, this.hint, required this.legend, required this.child});
  final String title;
  final String? hint;
  final List<(String, Color)> legend;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprPanel(
      radius: Radii.card,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, runSpacing: 4, children: [
              Text(title, style: AppText.heading.copyWith(color: c.ink)),
              if (hint != null) Text(hint!, style: AppText.secondary.copyWith(color: c.inkSecondary)),
            ]),
          ),
          const SizedBox(width: 12),
          Wrap(spacing: 12, runSpacing: 4, children: [
            for (final e in legend)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: e.$2, shape: BoxShape.circle)),
                const SizedBox(width: 4),
                Text(e.$1, style: AppText.secondary.copyWith(color: c.inkSecondary)),
              ]),
          ]),
        ]),
        const SizedBox(height: 16),
        SizedBox(height: 210, child: child),
      ]),
    );
  }
}

String _slotLabel(StatBucket b, StatsRange r, String locale) => switch (r) {
      StatsRange.today => DateFormat.Hm(locale).format(b.start),
      StatsRange.threeMonths => DateFormat.MMMd(locale).format(b.start),
      _ => DateFormat.MMMd(locale).format(b.start),
    };

String _tipRange(StatBucket b, StatsRange r, String locale) => r == StatsRange.today
    ? '${DateFormat.MMMd(locale).format(b.start)}, ${DateFormat.Hm(locale).format(b.start)} - ${DateFormat.Hm(locale).format(b.end)}'
    : DateFormat.yMMMd(locale).format(b.start);

/// The y axis, right of the plot: a label every [step], in a column as wide as the widest, so the plot gets the rest.
class _YAxis {
  _YAxis(BuildContext context, {required double top, required this.step, required this.label}) : style = AppText.caption.copyWith(color: context.c.inkSecondary) {
    final text = TextPainter(textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context), maxLines: 1);
    for (var i = 0; i <= (top / step).round(); i++) {
      text
        ..text = TextSpan(text: label(i * step), style: DefaultTextStyle.of(context).style.merge(style))
        ..layout();
      width = math.max(width, gap + text.width.ceilToDouble());
    }
    text.dispose();
  }

  static const gap = 6.0;
  final double step;
  final String Function(double value) label;
  final TextStyle style;
  double width = 0;
}

/// The room for the time labels, under the plot.
const _xAxisHeight = 24.0;

FlTitlesData _titles(BuildContext context, List<StatBucket> data, StatsRange range, _YAxis y) {
  final c = context.c;
  final locale = Localizations.localeOf(context).toString();
  final every = math.max(1, (data.length / 6).ceil());
  return FlTitlesData(
    leftTitles: const AxisTitles(),
    topTitles: const AxisTitles(),
    rightTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: y.width,
        interval: y.step,
        getTitlesWidget: (v, _) => Padding(
          padding: const EdgeInsets.only(left: _YAxis.gap),
          child: Text(y.label(v), maxLines: 1, softWrap: false, style: y.style),
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: _xAxisHeight,
        interval: 1,
        getTitlesWidget: (v, meta) {
          final i = v.toInt();
          if (i < 0 || i >= data.length || i % every != 0) return const SizedBox.shrink();
          return SideTitleWidget(
            meta: meta,
            // The first one starts at the plot's edge instead of sticking out of it.
            fitInside: SideTitleFitInsideData.fromTitleMeta(meta, distanceFromEdge: 0),
            child: Text(_slotLabel(data[i], range, locale), style: AppText.caption.copyWith(color: c.inkSecondary)),
          );
        },
      ),
    ),
  );
}

class _TrafficChart extends StatelessWidget {
  const _TrafficChart({required this.data, required this.range, required this.grow});
  final List<StatBucket> data;
  final StatsRange range;
  final double grow;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final locale = Localizations.localeOf(context).toString();
    final l = AppL10n.of(context);
    final peak = data.fold<double>(1, (a, b) => math.max(a, (b.down + b.up).toDouble()));
    final step = axisStep(peak / 4);
    final maxY = (peak / step).ceil() * step;
    final axis = _YAxis(context, top: maxY, step: step, label: (v) => axisText(bytesText(v)));
    final s = fontStyle(12, 400, c.ground, null, 1.5);
    final bold = fontStyle(12, 600, c.ground, null, 1.5);
    return _FadingTip(
      slots: data.length,
      axisWidth: axis.width,
      tip: (i) {
        final b = data[i];
        return TextSpan(
          text: '${_tipRange(b, range, locale)}\n',
          style: bold,
          children: [
            _tipGap,
            ..._tipLine('${l.download}: ${bytesText(b.down)}', s, bold),
            ..._tipLine('${l.upload}: ${bytesText(b.up)}', s, bold),
            _tipGap,
            ..._tipLine('${l.viaServer}: ↓${bytesText(b.proxyDown)} / ↑${bytesText(b.proxyUp)}', s, bold, soft: true),
            ..._tipLine('${l.viaDirect}: ↓${bytesText(b.directDown)} / ↑${bytesText(b.directUp)}', s, bold, soft: true, last: true),
          ],
        );
      },
      // The bars are spread evenly, each in the middle of its share of the width.
      slotX: (i, width) => width * (i + 0.5) / data.length,
      slotAt: (x, width) => (x / width * data.length).floor(),
      chart: (touched, focus) => BarChart(
        duration: focus.motion(context),
        curve: Curves.easeOutCubic,
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            horizontalInterval: step,
            getDrawingHorizontalLine: (_) => FlLine(color: c.hairline.withValues(alpha: 0.6), strokeWidth: 1, dashArray: [3, 4]),
            getDrawingVerticalLine: (_) => FlLine(color: c.hairline.withValues(alpha: 0.4), strokeWidth: 1, dashArray: [3, 4]),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(context, data, range, axis),
          barTouchData: BarTouchData(
            // The tooltip is _FadingTip's: the chart draws none.
            touchTooltipData: BarTouchTooltipData(getTooltipItem: (_, _, _, _) => null),
            touchCallback: (e, _) => touched(e),
          ),
          barGroups: [
            for (var i = 0; i < data.length; i++)
              () {
                // One column per slot: what went through a server and what went straight out, the bigger from the bottom.
                final proxy = (data[i].proxyDown + data[i].proxyUp).toDouble(), direct = (data[i].directDown + data[i].directUp).toDouble();
                final proxyFirst = proxy >= direct;
                final first = proxyFirst ? proxy : direct;
                final alpha = focus.alpha(i);
                final firstColor = (proxyFirst ? c.success : c.accent).withValues(alpha: alpha);
                final secondColor = (proxyFirst ? c.accent : c.success).withValues(alpha: alpha);
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: (proxy + direct) * grow,
                      color: Colors.transparent, // the stack's colors are the bar's: fl_chart's default would show through a dimmed one
                      width: data.length > 20 ? 7 : 12,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                      rodStackItems: [
                        BarChartRodStackItem(0, first * grow, firstColor),
                        BarChartRodStackItem(first * grow, (proxy + direct) * grow, secondColor),
                      ],
                    ),
                  ],
                );
              }(),
          ],
        ),
      ),
    );
  }
}

/// Average (line) under peak (dots), per direction, on a square-root scale because peaks are far above averages.
class _SpeedChart extends StatelessWidget {
  const _SpeedChart({required this.data, required this.range, required this.unit, required this.grow});
  final List<StatBucket> data;
  final StatsRange range;
  final SpeedUnit unit;
  final double grow;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final locale = Localizations.localeOf(context).toString();
    final l = AppL10n.of(context);
    double sq(num v) => math.sqrt(v.toDouble());
    // The lines are evenly spaced on the square-root scale: at 1, 4, 9, 16 and 25 times a round speed, in the unit shown.
    final perByte = unit == SpeedUnit.bits ? 8 : 1;
    final peak = data.fold<double>(1, (a, b) => math.max(a, math.max(b.peakDown, b.peakUp).toDouble())) * perByte;
    final base = axisStep(peak / 25);
    final step = sq(base / perByte);
    final maxY = sq(peak / base).ceil() * step;
    // Rounded: squaring a root can land just under a unit's edge ("1000 Kbps").
    final axis = _YAxis(context, top: maxY, step: step, label: (v) => axisText(speedText((v * v * perByte).roundToDouble() / perByte, unit)));

    // Under the pointer the average gets a dot, and the line fades away from it on both sides.
    LineChartBarData line(List<double> ys, Color color, _Focus focus) {
      final dim = color.withValues(alpha: focus.alpha(-1));
      final last = math.max(1, data.length - 1), at = focus.slot / last, reach = math.max(1 / last, 0.06);
      return LineChartBarData(
        spots: [for (var i = 0; i < ys.length; i++) FlSpot(i.toDouble(), ys[i] * grow)],
        isCurved: true,
        curveSmoothness: 0.22,
        // Keeps the curve from dipping below zero between idle slots.
        preventCurveOverShooting: true,
        gradient: LinearGradient(colors: [dim, color, dim], stops: [for (final x in [at - reach, at, at + reach]) x.clamp(0.0, 1.0)]),
        barWidth: 2,
        dotData: FlDotData(
          checkToShowDot: (spot, _) => focus.on(spot.x.round()) > 0,
          getDotPainter: (spot, _, _, _) {
            final on = focus.on(spot.x.round());
            return FlDotCirclePainter(radius: 4.5 * on, color: color, strokeWidth: 1.5 * on, strokeColor: c.surface);
          },
        ),
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.22 * focus.alpha(-1)), color.withValues(alpha: 0)],
          ),
        ),
      );
    }

    LineChartBarData dots(List<double> ys, Color color, _Focus focus) => LineChartBarData(
      spots: [for (var i = 0; i < ys.length; i++) FlSpot(i.toDouble(), ys[i] * grow)],
      color: Colors.transparent,
      barWidth: 0,
      dotData: FlDotData(
        getDotPainter: (spot, _, _, _) {
          final i = spot.x.round();
          return FlDotCirclePainter(radius: 3 + 1.5 * focus.on(i), color: color.withValues(alpha: focus.alpha(i)), strokeWidth: 1.5, strokeColor: c.surface);
        },
      ),
    );

    final s = fontStyle(12, 400, c.ground, null, 1.5);
    final bold = fontStyle(12, 600, c.ground, null, 1.5);
    return _FadingTip(
      slots: data.length,
      axisWidth: axis.width,
      slotX: (i, width) => data.length < 2 ? 0 : width * i / (data.length - 1),
      slotAt: (x, width) => (x / width * (data.length - 1)).round(),
      tip: (i) {
        final b = data[i];
        return TextSpan(
          text: '${_tipRange(b, range, locale)}\n',
          style: bold,
          children: [
            _tipGap,
            ..._tipLine('${l.download}: ${l.tipAvg(speedText(b.avgDown, unit))}', s, bold),
            ..._tipLine(l.tipPeak(speedText(b.peakDown.toDouble(), unit)), s, bold),
            _tipGap,
            ..._tipLine('${l.upload}: ${l.tipAvg(speedText(b.avgUp, unit))}', s, bold),
            ..._tipLine(l.tipPeak(speedText(b.peakUp.toDouble(), unit)), s, bold, last: true),
          ],
        );
      },
      chart: (touched, focus) => LineChart(
        duration: focus.motion(context),
        curve: Curves.easeOutCubic,
        LineChartData(
          minY: 0,
          maxY: maxY,
          minX: 0,
          maxX: (data.length - 1).toDouble(),
          gridData: FlGridData(
            horizontalInterval: step,
            getDrawingHorizontalLine: (_) => FlLine(color: c.hairline.withValues(alpha: 0.6), strokeWidth: 1, dashArray: [3, 4]),
            getDrawingVerticalLine: (_) => FlLine(color: c.hairline.withValues(alpha: 0.4), strokeWidth: 1, dashArray: [3, 4]),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(context, data, range, axis),
          lineBarsData: [
            line([for (final b in data) sq(b.avgDown)], c.accent, focus),
            line([for (final b in data) sq(b.avgUp)], c.violet, focus),
            dots([for (final b in data) sq(b.peakDown)], c.accent, focus),
            dots([for (final b in data) sq(b.peakUp)], c.violet, focus),
          ],
          // The marks and the tooltip are _FadingTip's and [_Focus]'s: the chart only says where the pointer is.
          lineTouchData: LineTouchData(handleBuiltInTouches: false, touchCallback: (e, _) => touched(e)),
        ),
      ),
    );
  }
}

/// How long a chart takes to move to new values: at once when the system asks for less motion.
Duration chartMotion(BuildContext context) => MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 450);

/// What a chart draws stronger: the slot under the pointer. Both parts move smoothly, so from one slot to the next the emphasis passes
/// over what is between them.
class _Focus {
  const _Focus(this.slot, this.strength);

  /// Where it is now: a whole number at rest, between two slots on its way.
  final double slot;

  /// 0 with no pointer over the chart, 1 with one.
  final double strength;

  /// How much slot [i] stands out, 0 to 1.
  double on(int i) => strength * math.max(0, 1 - (slot - i).abs());

  /// The opacity of slot [i]: what is not looked at steps back (-1: of what belongs to no slot).
  double alpha(int i) => 1 - 0.55 * (strength - on(i));

  /// The chart's own animation is for new values; while the emphasis moves it would only trail behind.
  Duration motion(BuildContext context) => strength > 0 ? Duration.zero : chartMotion(context);
}

/// What a chart shows of the slot under the pointer, wherever in the slot's share of the plot it is: a dashed line behind the chart and
/// a tooltip over it, which fade in and out and glide from slot to slot (fl_chart paints its own at once, with no way to animate it).
/// [chart] gets the callback for its touch events, and what to draw stronger. The tooltip keeps its last text as it fades out.
class _FadingTip extends StatefulWidget {
  const _FadingTip({required this.slots, required this.axisWidth, required this.chart, required this.tip, required this.slotX, required this.slotAt});

  /// How many slots the chart has now: the last one touched is kept for the fade, and another range can have fewer.
  final int slots;

  /// The room the y axis takes, right of the plot.
  final double axisWidth;
  final Widget Function(void Function(FlTouchEvent event) touched, _Focus focus) chart;
  final TextSpan Function(int slot) tip;

  /// Where a slot's line is across a plot of this width, and the slot a place in it belongs to (clamped to the slots there are).
  final double Function(double slot, double width) slotX;
  final int Function(double x, double width) slotAt;

  @override
  State<_FadingTip> createState() => _FadingTipState();
}

class _FadingTipState extends State<_FadingTip> {
  int? _slot;
  double _y = 0;
  bool _shown = false;

  /// Whether the line and the tooltip move to their place: not when they appear, only from one slot to another.
  bool _glide = false;

  void _touched(FlTouchEvent e, double plot) {
    final at = e.localPosition;
    final show = e.isInterestedForInteractions && at != null && widget.slots > 0;
    if (!show && !_shown) return;
    setState(() {
      _glide = _shown;
      _shown = show;
      if (!show) return;
      _slot = widget.slotAt(at.dx, plot).clamp(0, widget.slots - 1);
      _y = at.dy;
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = context.c;
      final plot = box.maxWidth - widget.axisWidth;
      final slot = (_slot ?? widget.slots) < widget.slots ? _slot : null;
      Widget fade(Widget child) => Positioned.fill(
        child: IgnorePointer(
          child: AnimatedOpacity(opacity: _shown ? 1 : 0, duration: const Duration(milliseconds: 120), curve: Curves.easeOut, child: child),
        ),
      );
      final still = MediaQuery.disableAnimationsOf(context);
      // The slot and the pointer's height, then how strongly the slot stands out.
      return TweenAnimationBuilder<Offset>(
        tween: Tween(end: Offset((slot ?? 0).toDouble(), _y)),
        duration: _glide && !still ? const Duration(milliseconds: 140) : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (context, now, _) => TweenAnimationBuilder<double>(
          tween: Tween(end: _shown && slot != null ? 1 : 0),
          duration: still ? Duration.zero : Motion.fast,
          curve: Curves.easeOut,
          builder: (context, strength, _) {
            final at = Offset(widget.slotX(now.dx, plot), now.dy);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Always there, so the chart keeps its place in the stack, and with it its state.
                fade(slot == null ? const SizedBox.shrink() : CustomPaint(painter: _SlotLine(at.dx, c.inkSecondary.withValues(alpha: 0.6)))),
                widget.chart((e) => _touched(e, plot), _Focus(now.dx, strength)),
                if (slot != null)
                  fade(
                    CustomSingleChildLayout(
                      delegate: _TipLayout(at),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 260),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: c.ink.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(10)),
                          child: Text.rich(widget.tip(slot), textAlign: TextAlign.start),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    },
  );
}

/// The dashed line at [x], the plot's height.
class _SlotLine extends CustomPainter {
  const _SlotLine(this.x, this.color);
  final double x;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    final bottom = size.height - _xAxisHeight;
    for (var y = 0.0; y < bottom; y += 8) {
      canvas.drawLine(Offset(x, y), Offset(x, math.min(y + 4, bottom)), paint);
    }
  }

  @override
  bool shouldRepaint(_SlotLine old) => old.x != x || old.color != color;
}

/// Puts the tooltip beside the slot's line (the x of [at]), level with the pointer (its y) and inside the chart: on the right, or on the
/// left when it doesn't fit there. In a chart too narrow for either it takes the roomier side and may reach over the line.
class _TipLayout extends SingleChildLayoutDelegate {
  const _TipLayout(this.at);
  final Offset at;
  static const _margin = 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final right = at.dx + _margin, left = at.dx - _margin - child.width;
    final x = right + child.width <= size.width || (left < 0 && at.dx < size.width / 2) ? right : left;
    return Offset(
      x.clamp(0.0, math.max(0.0, size.width - child.width)).toDouble(),
      (at.dy - child.height / 2).clamp(0.0, math.max(0.0, size.height - child.height)).toDouble(),
    );
  }

  @override
  bool shouldRelayout(_TipLayout old) => old.at != at;
}

/// A short empty line between the sections of a tooltip: a line break set in a small type is a small gap.
const _tipGap = TextSpan(text: '\n', style: TextStyle(fontSize: 6, height: 1));

/// One tooltip line: what comes before the first ": " (the label) is bold, the value regular; [soft] dims the line.
List<TextSpan> _tipLine(String text, TextStyle regular, TextStyle bold, {bool soft = false, bool last = false}) {
  final fade = soft ? (Color c) => c.withValues(alpha: 0.7) : (Color c) => c;
  final r = regular.copyWith(color: fade(regular.color!)), b = bold.copyWith(color: fade(bold.color!));
  final i = text.indexOf(': ');
  final end = last ? '' : '\n';
  return i < 0 ? [TextSpan(text: '$text$end', style: r)] : [TextSpan(text: text.substring(0, i + 2), style: b), TextSpan(text: '${text.substring(i + 2)}$end', style: r)];
}
