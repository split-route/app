import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';

class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});
  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  bool _cleared = false;

  /// What was on screen before a range's data finished loading: shown meanwhile, so the numbers and charts change once, not through zero.
  List<StatBucket> _last = const [];

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final range = StatsRange.values.firstWhere((r) => r.name == ref.pref(K.statsRange), orElse: () => StatsRange.today);
    final unit = ref.pref(K.speedUnit) == 'bytes' ? SpeedUnit.bytes : SpeedUnit.bits;
    final loading = !ref.watch(statsRowsProvider(range)).hasValue;
    final fresh = _cleared ? const <StatBucket>[] : ref.watch(statsProvider(range));
    final data = loading ? _last : fresh;
    if (!loading) _last = fresh;
    final hasData = data.any((b) => b.down + b.up > 0);

    int sum(int Function(StatBucket) f) => data.fold(0, (a, b) => a + f(b));
    final proxyDown = sum((b) => b.proxyDown), directDown = sum((b) => b.directDown);
    final proxyUp = sum((b) => b.proxyUp), directUp = sum((b) => b.directUp);
    final peakDown = data.fold<int>(0, (a, b) => math.max(a, b.peakDown));
    final peakUp = data.fold<int>(0, (a, b) => math.max(a, b.peakUp));

    String rangeLabel(StatsRange r) => switch (r) { StatsRange.today => l.rangeToday, StatsRange.week => l.rangeWeek, StatsRange.month => l.rangeMonth, StatsRange.threeMonths => l.range3Months };
    return SprPageScaffold(
      title: l.statistics,
      actions: SprRoundButton(
        icon: LucideIcons.broom,
        tooltip: l.deleteStats,
        onPressed: () async {
          final r = await showConfirm(context, title: l.deleteStats, message: l.deleteStatsMsg, confirmLabel: l.delete, destructive: true);
          if (r.ok) {
            await ref.read(trafficLogProvider.notifier).reset();
            if (mounted) setState(() => _cleared = false);
          }
        },
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SprSegmentTabs<StatsRange>(
              options: StatsRange.values,
              selected: range,
              expand: context.isCompact,
              label: rangeLabel,
              onChanged: (r) {
                setState(() => _cleared = false);
                ref.setPref(K.statsRange, r.name);
              },
            ),
          ),
        ),
        LayoutBuilder(builder: (context, box) {
          // Side by side the cards are narrow and the wave runs under their text: it is much fainter there.
          final row = box.maxWidth >= 640;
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
        if (loading && !hasData)
          const SizedBox(height: 280)
        else if (!hasData)
          SprPanel(child: Padding(padding: const EdgeInsets.symmetric(vertical: 56), child: Center(child: Text(l.nothingRecorded, style: AppText.body.copyWith(color: c.inkSecondary)))))
        else ...[
          _ChartCard(title: l.trafficChart, legend: [(l.viaServer, c.success), (l.viaDirect, c.accent)], child: _Rise(builder: (grow) => _TrafficChart(data: data, range: range, grow: grow))),
          const SizedBox(height: 16),
          _ChartCard(title: l.speedChart, hint: l.speedChartHint, legend: [(l.download, c.accent), (l.upload, c.violet)], child: _Rise(builder: (grow) => _SpeedChart(data: data, range: range, unit: unit, grow: grow))),
        ],
      ],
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
        Row(children: [SprIconTile(icon: icon, tone: tone), const SizedBox(width: 10), Text(title, style: AppText.bodyStrong.copyWith(color: c.inkSecondary))]),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          TextRoller(p[0], style: fontStyle(28, 600, c.ink, -0.8)),
          const SizedBox(width: 6),
          TextRoller(p[1], style: AppText.body.copyWith(color: c.inkSecondary)),
        ]),
        const SizedBox(height: 14),
        _SplitValues(l.viaServer, bytesText(proxy), l.viaDirect, bytesText(direct)),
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
        Row(children: [SprIconTile(icon: LucideIcons.gauge, tone: c.accent), const SizedBox(width: 10), Text(l.peakSpeed, style: AppText.bodyStrong.copyWith(color: c.inkSecondary))]),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          TextRoller(d.value, style: fontStyle(28, 600, c.ink, -0.8)),
          const SizedBox(width: 6),
          TextRoller(d.unit, style: AppText.body.copyWith(color: c.inkSecondary)),
        ]),
        const SizedBox(height: 14),
        _SplitValues(l.download, speedText(down, unit), l.upload, speedText(up, unit)),
      ]),
    );
  }
}

/// Two values side by side, each a small label over its value, with a thin divider between them.
class _SplitValues extends StatelessWidget {
  const _SplitValues(this.labelA, this.valueA, this.labelB, this.valueB);
  final String labelA, valueA, labelB, valueB;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget cell(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppText.secondary.copyWith(color: c.inkSecondary)),
          const SizedBox(height: 2),
          Text(value, style: AppText.bodyStrong.copyWith(color: c.ink)),
        ]);
    return IntrinsicHeight(
      child: Row(children: [
        cell(labelA, valueA),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: VerticalDivider(width: 1, thickness: 1, color: c.hairline)),
        cell(labelB, valueB),
      ]),
    );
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
        Padding(padding: const EdgeInsets.all(16), child: child),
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
              Text(title, style: AppText.bodyStrong.copyWith(color: c.ink)),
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

FlTitlesData _titles(BuildContext context, List<StatBucket> data, StatsRange range, {String Function(double)? yAxis}) {
  String yLabel(double v) => yAxis == null ? bytesText(v) : yAxis(v);
  final c = context.c;
  final locale = Localizations.localeOf(context).toString();
  final every = math.max(1, (data.length / 6).ceil());
  return FlTitlesData(
    leftTitles: const AxisTitles(),
    topTitles: const AxisTitles(),
    rightTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 56,
        getTitlesWidget: (v, meta) => v == meta.max ? const SizedBox.shrink() : Padding(padding: const EdgeInsets.only(left: 6), child: Text(yLabel(v), style: AppText.caption.copyWith(color: c.inkSecondary))),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 24,
        interval: 1,
        getTitlesWidget: (v, meta) {
          final i = v.toInt();
          if (i < 0 || i >= data.length || i % every != 0) return const SizedBox.shrink();
          return Padding(padding: const EdgeInsets.only(top: 8), child: Text(_slotLabel(data[i], range, locale), style: AppText.caption.copyWith(color: c.inkSecondary)));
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
    final maxY = data.fold<double>(1, (a, b) => math.max(a, (b.down + b.up).toDouble())) * 1.1;
    final s = fontStyle(12, 400, c.ground, null, 1.5);
    final bold = fontStyle(12, 600, c.ground, null, 1.5);
    return _FadingTip(
      slots: data.length,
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
      chart: (touched) => BarChart(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (_) => FlLine(color: c.hairline.withValues(alpha: 0.6), strokeWidth: 1, dashArray: [3, 4]),
            getDrawingVerticalLine: (_) => FlLine(color: c.hairline.withValues(alpha: 0.4), strokeWidth: 1, dashArray: [3, 4]),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(context, data, range),
          barTouchData: BarTouchData(
            // The tooltip is _FadingTip's: the chart draws none, and says what the pointer is over.
            touchTooltipData: BarTouchTooltipData(getTooltipItem: (_, _, _, _) => null),
            touchCallback: (e, r) => touched(e, r?.spot?.touchedBarGroupIndex),
          ),
          barGroups: [
            for (var i = 0; i < data.length; i++)
              () {
                // One column per slot: what went through a server and what went straight out, the bigger from the bottom.
                final proxy = (data[i].proxyDown + data[i].proxyUp).toDouble(), direct = (data[i].directDown + data[i].directUp).toDouble();
                final proxyFirst = proxy >= direct;
                final first = proxyFirst ? proxy : direct, firstColor = proxyFirst ? c.success : c.accent;
                final secondColor = proxyFirst ? c.accent : c.success;
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: (proxy + direct) * grow,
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

/// Average (dots) on peak (line), per direction, on a square-root scale because peaks are far above averages.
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
    final maxY = data.fold<double>(1, (a, b) => math.max(a, math.max(sq(b.peakDown), sq(b.peakUp)))) * 1.1;

    LineChartBarData peak(List<double> ys, Color color) => LineChartBarData(
      spots: [for (var i = 0; i < ys.length; i++) FlSpot(i.toDouble(), ys[i] * grow)],
      isCurved: true,
      curveSmoothness: 0.22,
      color: color,
      barWidth: 2,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
        ),
      ),
    );
    LineChartBarData avg(List<double> ys, Color color) => LineChartBarData(
      spots: [for (var i = 0; i < ys.length; i++) FlSpot(i.toDouble(), ys[i] * grow)],
      color: Colors.transparent,
      barWidth: 0,
      dotData: FlDotData(
        getDotPainter: (_, _, _, _) => FlDotCirclePainter(radius: 3, color: color, strokeWidth: 1.5, strokeColor: c.surface),
      ),
    );

    final bars = [
      peak([for (final b in data) sq(b.peakDown)], c.accent),
      peak([for (final b in data) sq(b.peakUp)], c.violet),
      avg([for (final b in data) sq(b.avgDown)], c.accent),
      avg([for (final b in data) sq(b.avgUp)], c.violet),
    ];
    final s = fontStyle(12, 400, c.ground, null, 1.5);
    final bold = fontStyle(12, 600, c.ground, null, 1.5);
    return _FadingTip(
      slots: data.length,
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
      chart: (touched) => LineChart(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        LineChartData(
          minY: 0,
          maxY: maxY,
          minX: 0,
          maxX: (data.length - 1).toDouble(),
          gridData: FlGridData(
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (_) => FlLine(color: c.hairline.withValues(alpha: 0.6), strokeWidth: 1, dashArray: [3, 4]),
            getDrawingVerticalLine: (_) => FlLine(color: c.hairline.withValues(alpha: 0.4), strokeWidth: 1, dashArray: [3, 4]),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(context, data, range, yAxis: (v) => speedText(v * v, unit)),
          lineBarsData: bars,
          lineTouchData: LineTouchData(
            touchSpotThreshold: 40,
            // The tooltip is _FadingTip's: the chart draws none (one empty item per touched line), and says what the pointer is over.
            touchTooltipData: LineTouchTooltipData(getTooltipItems: (spots) => [for (final _ in spots) null]),
            touchCallback: (e, r) => touched(e, r?.lineBarSpots?.firstOrNull?.x.toInt().clamp(0, data.length - 1)),
          ),
        ),
      ),
    );
  }
}

/// A chart's tooltip, drawn over it and faded in and out (fl_chart paints its own at once, with no way to animate it). [chart] gets the
/// callback its touch data reports to: the event, and the slot under the pointer (null: none). The tooltip sits above the pointer,
/// kept inside the chart, and keeps its last text while it fades out.
class _FadingTip extends StatefulWidget {
  const _FadingTip({required this.slots, required this.chart, required this.tip});

  /// How many slots the chart has now: the last one touched is kept for the fade, and another range can have fewer.
  final int slots;
  final Widget Function(void Function(FlTouchEvent event, int? slot) touched) chart;
  final TextSpan Function(int slot) tip;

  @override
  State<_FadingTip> createState() => _FadingTipState();
}

class _FadingTipState extends State<_FadingTip> {
  int? _slot;
  Offset _at = Offset.zero;
  bool _shown = false;

  void _touched(FlTouchEvent e, int? slot) {
    final show = e.isInterestedForInteractions && slot != null;
    if (show == _shown && slot == (_slot ?? slot) && e.localPosition == _at) return;
    setState(() {
      _shown = show;
      if (show) _slot = slot;
      if (e.localPosition case final at?) _at = at;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final slot = _slot;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.chart(_touched),
        if (slot != null && slot < widget.slots)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _shown ? 1 : 0,
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                child: CustomSingleChildLayout(
                  delegate: _TipLayout(_at),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: c.ink.withValues(alpha: 0.94), borderRadius: BorderRadius.circular(10)),
                      child: Text.rich(widget.tip(slot), textAlign: TextAlign.start),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Puts the tooltip above [at], centered on it, inside the chart; under it when there is no room above.
class _TipLayout extends SingleChildLayoutDelegate {
  const _TipLayout(this.at);
  final Offset at;
  static const _margin = 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (at.dx - child.width / 2).clamp(0.0, math.max(0.0, size.width - child.width)).toDouble();
    final above = at.dy - _margin - child.height;
    final y = above >= 0 ? above : math.min(at.dy + _margin, math.max(0.0, size.height - child.height));
    return Offset(x, y);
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
