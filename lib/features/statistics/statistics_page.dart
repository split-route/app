import 'dart:async';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show listEquals, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/grid.dart';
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

    // Nothing measured yet is a blank bar, not a zero.
    final waiting = loading && !hasData;
    return SprPageScaffold(
      title: l.statistics,
      maxWidth: kDashboardMax,
      leading: context.isCompact ? const ToolBack() : null,
      actions: SprRoundButton(icon: LucideIcons.ellipsis, tooltip: l.statsOptions, onPressed: () => showStatisticsOptions(context, ref)),
      children: [
        // Slides down from above, with what is under it, and back.
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, a) => SizeTransition(sizeFactor: a, alignment: Alignment.bottomCenter, child: FadeTransition(opacity: a, child: child)),
          child: on
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: Space.l),
                  child: SprAlert(l.statsOff, icon: LucideIcons.circlePause, actions: [(l.statsTurnOn, () => unawaited(ref.read(trafficLogProvider.notifier).setRecording(K.statistics, true)))]),
                ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: Space.l),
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
          // Half a phone has no room for "Total" too, and the range is right above.
          final narrow = box.maxWidth < kCardRowMin;
          final gap = SprGrid.gutterOf(box.maxWidth);
          final chart = box.maxWidth >= kWideContent ? 6 : 12;
          ({String value, String unit})? size(int bytes) {
            if (waiting) return null;
            final p = bytesText(bytes).split(' ');
            return (value: p[0], unit: p[1]);
          }

          String? text(String v) => waiting ? null : v;
          final peak = speedParts(peakDown.toDouble(), unit);
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SprGrid(children: [
              SprSpan(
                wide: 4,
                narrow: 2,
                child: _StatCard(
                  title: narrow ? l.download : l.totalDownload,
                  icon: LucideIcons.arrowDown,
                  tone: c.dataDown,
                  value: size(proxyDown + directDown),
                  lines: [([for (final b in data) b.down], c.dataDown)],
                  figures: [(l.viaServer, text(bytesText(proxyDown))), (l.viaDirect, text(bytesText(directDown)))],
                ),
              ),
              SprSpan(
                wide: 4,
                narrow: 2,
                child: _StatCard(
                  title: narrow ? l.upload : l.totalUpload,
                  icon: LucideIcons.arrowUp,
                  tone: c.dataUp,
                  value: size(proxyUp + directUp),
                  lines: [([for (final b in data) b.up], c.dataUp)],
                  figures: [(l.viaServer, text(bytesText(proxyUp))), (l.viaDirect, text(bytesText(directUp)))],
                ),
              ),
              SprSpan(
                wide: 4,
                child: _StatCard(
                  title: l.peakSpeed,
                  icon: LucideIcons.gauge,
                  tone: c.inkSecondary,
                  value: waiting ? null : peak,
                  lines: [([for (final b in data) b.peakUp], c.dataUp), ([for (final b in data) b.peakDown], c.dataDown)],
                  figures: [(l.download, text(speedText(peakDown.toDouble(), unit))), (l.upload, text(speedText(peakUp.toDouble(), unit)))],
                ),
              ),
            ]),
            UsageCard(range: range, gap: gap),
            SizedBox(height: gap),
            if (waiting)
              const SizedBox(height: 280)
            else if (!hasData)
              SprCard(child: SprEmptyState(icon: LucideIcons.chartNoAxesColumn, title: l.statistics, message: l.nothingRecorded))
            else
              SprGrid(children: [
                SprSpan(
                  wide: chart,
                  child: _ChartCard(title: l.trafficChart, legend: [(l.viaServer, c.routeProxy), (l.viaDirect, c.routeDirect)], child: _Rise(builder: (grow) => _TrafficChart(data: data, range: range, grow: grow))),
                ),
                SprSpan(
                  wide: chart,
                  child: _ChartCard(title: l.speedChart, hint: l.speedChartHint, legend: [(l.download, c.dataDown), (l.upload, c.dataUp)], child: _Rise(builder: (grow) => _SpeedChart(data: data, range: range, unit: unit, grow: grow))),
                ),
              ]),
          ]);
        }),
      ],
    );
  }
}

/// A total of the range: the number, how it went over the range, and what it is made of. With no [value] it is not there yet.
class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.icon, required this.tone, required this.value, required this.lines, required this.figures});
  final String title;
  final IconData icon;
  final Color tone;
  final ({String value, String unit})? value;

  /// One value for each slot of the range, and the color of what it measures.
  final List<(List<int>, Color)> lines;
  final List<(String, String?)> figures;

  @override
  Widget build(BuildContext context) => SprCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SprCardHeader(title, icon: icon, tone: tone, quiet: true),
          const SizedBox(height: Space.m),
          SprMetric(value?.value, value?.unit ?? '', role: MetricRole.total),
          const SizedBox(height: Space.s),
          // Its room stays when there is nothing to draw.
          SizedBox(height: Space.xxl, width: double.infinity, child: ExcludeSemantics(child: RepaintBoundary(child: CustomPaint(painter: _Sparkline(lines))))),
          const SizedBox(height: Space.m),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.s,
            children: [for (final (label, value) in figures) Expanded(child: SprFigure(label, value))],
          ),
        ]),
      );
}

/// A smooth line through all of [points], which are evenly apart. Between two of them it stays between their heights, so that it shows no
/// peak and no dip that was not measured.
@visibleForTesting
Path smoothLine(List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  double rise(int i) => points[i + 1].dy - points[i].dy;
  // How steep it is at a point: level at a peak or a dip, else the harmonic mean of the rises on its two sides.
  double slope(int i) {
    if (i == 0) return rise(0);
    if (i == points.length - 1) return rise(i - 1);
    final a = rise(i - 1), b = rise(i);
    return a * b <= 0 ? 0 : 2 * a * b / (a + b);
  }

  for (var i = 0; i < points.length - 1; i++) {
    final a = points[i], b = points[i + 1], third = (b.dx - a.dx) / 3;
    path.cubicTo(a.dx + third, a.dy + slope(i) / 3, b.dx - third, b.dy - slope(i + 1) / 3, b.dx, b.dy);
  }
  return path;
}

/// How the numbers of a range went, each line on the scale of the highest value of them all. Time runs left to right in every language, as in the charts under it.
class _Sparkline extends CustomPainter {
  const _Sparkline(this.lines);
  final List<(List<int>, Color)> lines;
  static const _stroke = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final top = lines.fold(0, (a, line) => line.$1.fold(a, math.max));
    if (top == 0) return;
    final room = size.height - _stroke;
    for (final (values, color) in lines) {
      if (values.length < 2) continue;
      final path = smoothLine([for (final (i, v) in values.indexed) Offset(size.width * i / (values.length - 1), _stroke / 2 + room * (1 - v / top))]);
      final under = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas
        ..drawPath(under, Paint()..color = color.tintSubtle)
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = _stroke
            ..strokeJoin = StrokeJoin.round
            ..color = color,
        );
    }
  }

  @override
  bool shouldRepaint(_Sparkline old) {
    if (old.lines.length != lines.length) return true;
    for (final (i, (values, color)) in lines.indexed) {
      if (old.lines[i].$2 != color || !listEquals(old.lines[i].$1, values)) return true;
    }
    return false;
  }
}

/// A color as far there as [share] says, while a chart moves its emphasis.
Color _part(Color color, double share) => Color.lerp(color.clear, color, share)!;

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
    final t = context.t;
    return SprCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: Space.m, runSpacing: Space.xs, children: [
              Text(title, style: t.heading.copyWith(color: c.ink)),
              if (hint != null) Text(hint!, style: t.label.copyWith(color: c.inkSecondary)),
            ]),
          ),
          const SizedBox(width: Space.m),
          Wrap(spacing: Space.m, runSpacing: Space.xs, children: [
            for (final (name, color) in legend)
              Row(mainAxisSize: MainAxisSize.min, spacing: Space.xs, children: [
                Container(width: Space.s, height: Space.s, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                Text(name, style: t.label.copyWith(color: c.inkSecondary)),
              ]),
          ]),
        ]),
        const SizedBox(height: Space.l),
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
  _YAxis(BuildContext context, {required double top, required this.step, required this.label}) : style = context.t.caption.copyWith(color: context.c.inkSecondary) {
    final text = TextPainter(textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context), maxLines: 1);
    for (var i = 0; i <= (top / step).round(); i++) {
      text
        ..text = TextSpan(text: label(i * step), style: DefaultTextStyle.of(context).style.merge(style))
        ..layout();
      width = math.max(width, gap + text.width.ceilToDouble());
    }
    text.dispose();
  }

  static const gap = Space.tight;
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
  // A finger's type is larger, and its screen narrower.
  final every = math.max(1, (data.length / (context.isTouch ? 5 : 6)).ceil());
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
          child: Text(y.label(v), textDirection: TextDirection.ltr, maxLines: 1, softWrap: false, style: y.style),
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
            child: Text(_slotLabel(data[i], range, locale), style: context.t.caption.copyWith(color: c.inkSecondary)),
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
    return _FadingTip(
      slots: data.length,
      axisWidth: axis.width,
      tip: (i) {
        final b = data[i];
        return (
          _tipRange(b, range, locale),
          [
            ['${l.download}: ${bytesText(b.down)}', '${l.upload}: ${bytesText(b.up)}'],
            [
              '${l.viaServer}: ↓${bytesText(b.proxyDown)} / ↑${bytesText(b.proxyUp)}',
              '${l.viaDirect}: ↓${bytesText(b.directDown)} / ↑${bytesText(b.directUp)}',
            ],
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
            getDrawingHorizontalLine: (_) => FlLine(color: c.hairline, strokeWidth: 1, dashArray: [3, 4]),
            getDrawingVerticalLine: (_) => FlLine(color: c.hairline.clear, strokeWidth: 1, dashArray: [3, 4]),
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
                final firstColor = _part(proxyFirst ? c.routeProxy : c.routeDirect, alpha);
                final secondColor = _part(proxyFirst ? c.routeDirect : c.routeProxy, alpha);
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: (proxy + direct) * grow,
                      color: Colors.transparent, // the stack's colors are the bar's: fl_chart's default would show through a dimmed one
                      width: data.length > 20 ? 7 : 12,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(Space.hair)),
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
      final dim = _part(color, focus.alpha(-1));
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
        belowBarData: BarAreaData(show: true, color: _part(color.tintSubtle, focus.alpha(-1))),
      );
    }

    LineChartBarData dots(List<double> ys, Color color, _Focus focus) => LineChartBarData(
      spots: [for (var i = 0; i < ys.length; i++) FlSpot(i.toDouble(), ys[i] * grow)],
      color: Colors.transparent,
      barWidth: 0,
      dotData: FlDotData(
        getDotPainter: (spot, _, _, _) {
          final i = spot.x.round();
          return FlDotCirclePainter(radius: 3 + 1.5 * focus.on(i), color: _part(color, focus.alpha(i)), strokeWidth: 1.5, strokeColor: c.surface);
        },
      ),
    );

    return _FadingTip(
      slots: data.length,
      axisWidth: axis.width,
      slotX: (i, width) => data.length < 2 ? 0 : width * i / (data.length - 1),
      slotAt: (x, width) => (x / width * (data.length - 1)).round(),
      tip: (i) {
        final b = data[i];
        return (
          _tipRange(b, range, locale),
          [
            ['${l.download}: ${l.tipAvg(speedText(b.avgDown, unit))}', l.tipPeak(speedText(b.peakDown.toDouble(), unit))],
            ['${l.upload}: ${l.tipAvg(speedText(b.avgUp, unit))}', l.tipPeak(speedText(b.peakUp.toDouble(), unit))],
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
            getDrawingHorizontalLine: (_) => FlLine(color: c.hairline, strokeWidth: 1, dashArray: [3, 4]),
            getDrawingVerticalLine: (_) => FlLine(color: c.hairline.clear, strokeWidth: 1, dashArray: [3, 4]),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(context, data, range, axis),
          lineBarsData: [
            line([for (final b in data) sq(b.avgDown)], c.dataDown, focus),
            line([for (final b in data) sq(b.avgUp)], c.dataUp, focus),
            dots([for (final b in data) sq(b.peakDown)], c.dataDown, focus),
            dots([for (final b in data) sq(b.peakUp)], c.dataUp, focus),
          ],
          // The marks and the tooltip are _FadingTip's and [_Focus]'s: the chart only says where the pointer is.
          lineTouchData: LineTouchData(handleBuiltInTouches: false, touchCallback: (e, _) => touched(e)),
        ),
      ),
    );
  }
}

/// How long a chart takes to move to new values: at once when the system asks for less motion.
Duration chartMotion(BuildContext context) => MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.slow;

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

  /// What the tooltip says of a slot: its time, then groups of lines.
  final _Tip Function(int slot) tip;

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

  /// Whether any of it has been drawn: a pointer that arrives sends two events before a frame, and the second is no move between slots.
  bool _seen = false;

  void _touched(FlTouchEvent e, double plot) {
    final at = e.localPosition;
    final show = e.isInterestedForInteractions && at != null && widget.slots > 0;
    if (!show && !_shown) return;
    setState(() {
      _glide = _shown && _seen;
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
          child: AnimatedOpacity(opacity: _shown ? 1 : 0, duration: Motion.fast, curve: Curves.easeOut, child: child),
        ),
      );
      final still = MediaQuery.disableAnimationsOf(context);
      // The slot and the pointer's height, then how strongly the slot stands out.
      return TweenAnimationBuilder<Offset>(
        tween: Tween(end: Offset((slot ?? 0).toDouble(), _y)),
        duration: _glide && !still ? Motion.fast : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (context, now, _) => TweenAnimationBuilder<double>(
          tween: Tween(end: _shown && slot != null ? 1 : 0),
          duration: still ? Duration.zero : Motion.fast,
          curve: Curves.easeOut,
          builder: (context, strength, _) {
            _seen = strength > 0;
            final at = Offset(widget.slotX(now.dx, plot), now.dy);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Always there, so the chart keeps its place in the stack, and with it its state.
                fade(slot == null ? const SizedBox.shrink() : CustomPaint(painter: _SlotLine(at.dx, c.inkSecondary))),
                widget.chart((e) => _touched(e, plot), _Focus(now.dx, strength)),
                if (slot != null)
                  fade(
                    CustomSingleChildLayout(
                      delegate: _TipLayout(at),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 260),
                        child: _TipBox(widget.tip(slot)),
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

typedef _Tip = (String, List<List<String>>);

class _TipBox extends StatelessWidget {
  const _TipBox(this.tip);
  final _Tip tip;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = context.t.label.copyWith(color: c.ground), bold = context.t.labelStrong.copyWith(color: c.ground);
    // What comes before the first ": " is the label.
    Widget line(String text) {
      final at = text.indexOf(': ') + 2;
      return at < 2 ? Text(text, style: style) : Text.rich(TextSpan(text: text.substring(0, at), style: bold, children: [TextSpan(text: text.substring(at), style: style)]));
    }

    return Container(
      padding: const EdgeInsets.all(Space.m),
      decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(Radii.row)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.tight,
        children: [
          Text(tip.$1, style: bold),
          for (final group in tip.$2) Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.hair, children: [for (final text in group) line(text)]),
        ],
      ),
    );
  }
}
