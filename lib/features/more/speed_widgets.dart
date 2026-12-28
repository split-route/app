import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/flag_icon.dart';
import '../../domain/describe.dart' show flagOf;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/services.dart';
import '../../state/speed_test.dart';
import '../../wire/splitroute/v1/supervisor.pb.dart' as pb;
import '../home/home_page.dart' show exitIpProvider;
import '../routing/routing_page.dart' show countryName;

/// A speed as a test shows it: megabits (or megabytes) per second whatever its size, with more decimals the smaller it is.
String testSpeed(double bytesPerSecond, {required bool bytes}) {
  final v = perSecond(bytesPerSecond, bytes: bytes);
  return v.toStringAsFixed(v >= 100 ? 0 : (v >= 10 ? 1 : 2));
}

double perSecond(double bytesPerSecond, {required bool bytes}) => bytesPerSecond * (bytes ? 1 : 8) / 1e6;

/// A number that rolls to its new value, at most twice a second: a test sends five a second, and digits that never rest can't be read.
/// The last value always comes. Another [group] (a new phase) is another number: it is shown at once.
class PacedRoller extends StatefulWidget {
  const PacedRoller(this.text, {super.key, required this.style, this.group});
  final String text;
  final TextStyle style;
  final Object? group;

  @override
  State<PacedRoller> createState() => _PacedRollerState();
}

class _PacedRollerState extends State<PacedRoller> {
  static const _pace = Duration(milliseconds: 500);
  static const _roll = TextRollerOptions(motion: CurveMotion(time: Motion.slow));
  late String _shown = widget.text;
  Timer? _rest;

  @override
  void didUpdateWidget(PacedRoller old) {
    super.didUpdateWidget(old);
    if (widget.group != old.group) _rest?.cancel();
    if (widget.text != _shown && !(_rest?.isActive ?? false)) _show();
  }

  void _show() {
    _shown = widget.text;
    _rest = Timer(_pace, () {
      if (widget.text != _shown) setState(_show);
    });
  }

  @override
  void dispose() {
    _rest?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SprRollText(_shown, style: widget.style, options: _roll);
}

/// How a test went: the download and the upload as two smooth lines over each other, both from their own start, on one scale. They run
/// out at [fade], a share of the width, where something is written. With nothing measured there is nothing to draw.
class SpeedTrace extends StatelessWidget {
  const SpeedTrace({super.key, required this.run, required this.fade});
  final SpeedRun? run;
  final double fade;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox.expand(
          child: CustomPaint(painter: _TracePainter(run?.downs ?? const [], run?.ups ?? const [], c.dataDown, c.dataUp, fade: fade, rtl: context.isRtl)),
        ),
      ),
    );
  }
}

/// [all] without its jitter: each moment is the average of those around it, twice over.
List<double> smooth(List<double> all) {
  List<double> pass(List<double> v) => [
    for (var i = 0; i < v.length; i++)
      () {
        // As many on both sides, so the ends stay where they are.
        final r = math.min(3, math.min(i, v.length - 1 - i));
        return v.sublist(i - r, i + r + 1).reduce((a, b) => a + b) / (2 * r + 1);
      }(),
  ];
  return pass(pass(all));
}

class _TracePainter extends CustomPainter {
  _TracePainter(this.downs, this.ups, this.downTone, this.upTone, {required this.fade, required this.rtl});
  final List<double> downs, ups;
  final Color downTone, upTone;
  final double fade;
  final bool rtl;

  /// How many moments a phase has: ten seconds, five a second. One that runs fills the width from the start.
  static const _phase = 49;

  @override
  void paint(Canvas canvas, Size size) {
    final (down, up) = (smooth(downs), smooth(ups));
    final top = [...down, ...up].fold(0.0, math.max);
    if (top <= 0) return;
    final box = Offset.zero & size;
    // The fade covers more than the box: a line's own width, and a box that ends within a pixel, reach past it.
    final all = box.inflate(4);
    canvas.saveLayer(all, Paint());
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    // The smaller one last: under the other's area it would be hard to see.
    final both = [(down, downTone), (up, upTone)]..sort((a, b) => b.$1.fold(0.0, math.max).compareTo(a.$1.fold(0.0, math.max)));
    for (final (line, color) in both) {
      _draw(canvas, size, line, top, color);
    }
    canvas
      ..drawRect(
        all,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = LinearGradient(colors: const [Color(0xFF000000), Color(0x00000000)], stops: [fade - .3, fade + .04]).createShader(box),
      )
      ..restore();
  }

  void _draw(Canvas canvas, Size size, List<double> all, double top, Color color) {
    if (all.length < 2) return;
    final step = size.width / math.max(_phase - 1, all.length - 1);
    Offset at(int i) => Offset(step * i, size.height - 1 - (size.height - 4) * all[i] / top);
    // Through the middles, bending at the points: no corner anywhere.
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < all.length - 1; i++) {
      final p = at(i), mid = (p + at(i + 1)) / 2;
      path.quadraticBezierTo(p.dx, p.dy, mid.dx, mid.dy);
    }
    final last = at(all.length - 1);
    path.lineTo(last.dx, last.dy);
    final area = Path.from(path)
      ..lineTo(last.dx, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(area, Paint()..color = color.tint)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_TracePainter old) => old.downs != downs || old.ups != ups || old.downTone != downTone || old.upTone != upTone || old.fade != fade || old.rtl != rtl;
}

/// The place of a text that is not known yet, as large as [like] would be, so nothing moves when it comes; [wide] fills the width it has.
class SpeedSkeleton extends StatelessWidget {
  const SpeedSkeleton(this.style, this.like, {super.key, this.wide = false});
  final TextStyle style;
  final String like;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final size = style.fontSize!;
    return ExcludeSemantics(
      child: Stack(
        children: [
          SizedBox(width: wide ? double.infinity : null, child: Text(like, maxLines: 1, style: style.copyWith(color: Colors.transparent))),
          Positioned.fill(
            top: size * .15,
            bottom: size * .15,
            child: DecoratedBox(
              decoration: BoxDecoration(color: context.c.control, borderRadius: BorderRadius.circular(Radii.control)),
            ),
          ),
        ],
      ),
    );
  }
}

/// One number of a test under its name: an empty box until it is known, "Failed" if the test ended without it.
class SpeedFigure extends StatelessWidget {
  const SpeedFigure(this.label, this.value, this.unit, {super.key, this.tone, this.style, this.failure, this.wide = false});
  final String label, unit;
  final String? value;

  /// The color of its line in the trace.
  final Color? tone;

  /// Of the number; a page's title is the size of most.
  final TextStyle? style;

  /// Why the test ended without this number, told when it is tapped.
  final String? failure;

  /// The empty box is as wide as the figure's column, not as a number.
  final bool wide;

  /// Download and upload, then ping, jitter and packet loss, in the given styles.
  static (List<Widget>, List<Widget>) of(AppL10n l, AppColors c, SpeedRun? r, {required bool bytes, TextStyle? speeds, TextStyle? rest, bool wide = false}) {
    final unit = bytes ? 'MB/s' : 'Mbps';
    final pinged = r != null && r.ping > 0;
    return (
      [
        SpeedFigure(l.speedDown, r == null || r.down == 0 ? null : testSpeed(r.down, bytes: bytes), unit, tone: c.dataDown, style: speeds, wide: wide),
        SpeedFigure(l.speedUp, r == null || r.up == 0 ? null : testSpeed(r.up, bytes: bytes), unit, tone: c.dataUp, style: speeds, wide: wide),
      ],
      [
        SpeedFigure(l.speedPing, pinged ? msText(r.ping) : null, 'ms', style: rest),
        SpeedFigure(l.speedJitter, pinged ? msText(r.jitter) : null, 'ms', style: rest),
        SpeedFigure(l.speedLoss, r?.loss?.toStringAsFixed(r.loss! % 1 == 0 ? 0 : 1), '%', style: rest, failure: r != null && r.phase == SpeedPhase.done && r.loss == null ? l.speedNoLoss : null),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = (this.style ?? context.t.title).copyWith(color: c.ink);
    final figure = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (tone != null) ...[Container(width: 8, height: 8, decoration: BoxDecoration(color: tone, shape: BoxShape.circle)), const SizedBox(width: Space.tight)],
              Text('', style: context.t.label), // the line keeps its height when a long label shrinks
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: context.t.label.copyWith(color: c.inkSecondary)))),
            ],
          ),
          const SizedBox(height: 2),
          AnimatedSwitcher(
            duration: Motion.medium,
            // The empty text keeps the line's height when a number shrinks to fit.
            layoutBuilder: (current, previous) => Stack(alignment: AlignmentDirectional.centerStart, children: [Text('', style: style), ...previous, ?current]),
            child: value == null && failure == null && wide
                ? SpeedSkeleton(style, '00.0', wide: true)
                : FittedBox(
              key: ValueKey(failure != null ? 'failed' : value == null ? 'none' : 'value'),
              fit: BoxFit.scaleDown,
              child: failure != null
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(AppL10n.of(context).testFailed, style: style.copyWith(color: c.warning)),
                        const SizedBox(width: 2),
                        Icon(context.isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight, size: MediaQuery.textScalerOf(context).scale(style.fontSize!), color: c.inkSecondary),
                      ],
                    )
                  : value == null
                  ? SpeedSkeleton(style, '00.0')
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      textDirection: TextDirection.ltr,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        PacedRoller(value!, style: style),
                        const SizedBox(width: 4),
                        Text(unit, style: context.t.label.copyWith(color: c.inkSecondary)),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
    final why = failure;
    if (why == null) return figure;
    return SprPressable(
      onTap: () => showAppDialog<void>(
        context,
        (ctx) => SprDialog(
          title: label,
          actions: [SprButton(AppL10n.of(ctx).close, kind: SprButtonKind.solid, onPressed: () => Navigator.pop(ctx))],
          child: Text(why, style: context.t.body.copyWith(color: c.inkSecondary, height: 1.45)),
        ),
      ),
      ring: Radii.row, builder: (_, _, _, _) => figure,
    );
  }
}

/// [children] in a line, each as wide as the others; or the last half as wide again, for a longer name.
class EvenRow extends StatelessWidget {
  const EvenRow(this.children, {super.key, this.gap = 16, this.longLast = false});
  final List<Widget> children;
  final double gap;
  final bool longLast;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, w) in children.indexed) ...[if (i > 0) SizedBox(width: gap), Expanded(flex: longLast && i == children.length - 1 ? 3 : 2, child: w)],
    ],
  );
}

typedef Address = ({String ip, String country, String provider});

Address? addressOf(pb.ExitIpResponse? r) => r == null ? null : (ip: r.ip, country: r.country, provider: r.provider);

/// Where the traffic leaves now: the server's address, or the person's own while the VPN is off. Null when no one address says it.
final addressProvider = FutureProvider.autoDispose<Address?>((ref) async {
  final phase = ref.watch(connectionProvider.select((c) => c.phase));
  if (phase == Phase.on) return ref.watch(exitIpProvider.future);
  if (phase != Phase.off) return null;
  try {
    final r = await ref.read(apiProvider).directIp();
    return (ip: r.ip, country: r.country, provider: r.provider);
  } catch (_) {
    return null;
  }
});

/// A line of [DetailCard]. No [value] yet: its place is kept. With a [tone], something is wrong with it (or right).
class Detail {
  const Detail(this.icon, this.label, this.value, {this.mark, this.tone, this.networks = false});
  final IconData icon;
  final String label;
  final String? value;
  final Widget? mark;
  final Color? tone;

  /// Each line names a network: the known ones have their mark.
  final bool networks;

  /// The server ([direct]: none, no server and not direct: a pool of them) and the address the traffic leaves from; null while it is
  /// looked up. [gone]: the server was deleted since.
  static List<Detail> connection(AppL10n l, {required Server? server, required bool direct, required Address? address, required bool loading, bool gone = false}) {
    String? of(String Function(Address) f) {
      if (loading) return null;
      final v = address == null ? '' : f(address);
      return v.isEmpty ? '–' : v;
    }

    final country = address?.country ?? '';
    return [
      Detail(LucideIcons.server, l.homeServer, direct ? l.speedNoVpn : server?.name ?? (gone ? '–' : l.autoName), mark: server == null ? null : SprFlagIcon(server.flag, size: 16, cdn: server.cdn)),
      if (server != null) Detail(LucideIcons.shield, l.fProtocol, server.protocol),
      Detail(LucideIcons.globe, l.leakAddress, of((a) => a.ip)),
      Detail(LucideIcons.building2, l.speedProvider, of((a) => networkName(a.provider)), networks: true),
      Detail(LucideIcons.mapPin, l.country, of((a) => a.country.isEmpty ? '' : countryName(l, a.country)), mark: loading || country.isEmpty ? null : SprFlagIcon(flagOf(country), size: 16)),
    ];
  }
}

/// Two cards side by side with one height, or one under the other where it is narrow.
class CardPair extends StatelessWidget {
  const CardPair(this.first, this.second, {super.key});
  final Widget first;
  final Widget? second;

  @override
  Widget build(BuildContext context) => second == null
      ? first
      : LayoutBuilder(
          builder: (context, box) => box.maxWidth < kCardRowMin
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.m, children: [first, second!])
              : IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.m, children: [Expanded(child: first), Expanded(child: second!)]),
                ),
        );
}

/// Facts under a title, in a card of their own.
class DetailCard extends StatelessWidget {
  const DetailCard({super.key, required this.title, required this.rows});
  final String title;
  final List<Detail> rows;

  @override
  Widget build(BuildContext context) => SprPanel(
    radius: Radii.card,
    padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.s),
    child: DetailRows(title: title, titleStyle: context.t.heading.copyWith(color: context.c.ink), rows: rows),
  );
}

/// Facts under a title, each with its icon and name.
class DetailRows extends StatelessWidget {
  const DetailRows({super.key, required this.title, required this.titleStyle, required this.rows});
  final String title;
  final TextStyle titleStyle;
  final List<Detail> rows;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium,
    curve: Curves.easeOut,
    alignment: Alignment.topCenter,
    child: SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: titleStyle),
          const SizedBox(height: Space.tight),
          for (final d in rows) _row(context, d),
        ],
      ),
    ),
  );

  Widget _row(BuildContext context, Detail d) {
    final c = context.c;
    // A line's height with a value, a mark or a placeholder in it: the card doesn't move when one takes the other's place.
    final line = math.max(18.0, MediaQuery.textScalerOf(context).scale(context.t.label.fontSize!) * context.t.label.height!);
    final value = d.value;
    final rolls = value != null && _amount.hasMatch(value);
    final style = (d.tone == null ? context.t.label : context.t.labelStrong).copyWith(color: d.tone ?? c.ink);
    return Padding(
      key: ValueKey(d.label),
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: line,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: d.tone ?? c.inkSecondary),
              duration: Motion.medium,
              builder: (context, tone, _) => Icon(d.icon, size: IconSize.s, color: tone),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(height: line, child: Center(child: Text(d.label, style: context.t.label.copyWith(color: c.inkSecondary)))),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              constraints: BoxConstraints(minHeight: line),
              alignment: AlignmentDirectional.centerEnd,
              child: AnimatedSwitcher(
                duration: Motion.medium,
                layoutBuilder: (current, previous) => Stack(alignment: AlignmentDirectional.centerEnd, children: [...previous, ?current]),
                child: value == null
                    ? SpeedSkeleton(context.t.label, '000.000.000')
                    : Row(
                        // An amount that grows rolls, another text fades.
                        key: ValueKey(rolls ? '' : value),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (d.mark case final m?) ...[m, const SizedBox(width: 6)],
                          Flexible(
                            child: rolls
                                ? Directionality(textDirection: TextDirection.ltr, child: PacedRoller(value, style: style))
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    spacing: 6,
                                    children: [
                                      for (final line in value.split('\n'))
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (d.networks && networkKey(line).isNotEmpty) ...[SprNetworkMark(networkKey(line), size: 16), const SizedBox(width: 6)],
                                            Flexible(child: Text(line, maxLines: 2, textAlign: TextAlign.end, overflow: TextOverflow.ellipsis, style: style)),
                                          ],
                                        ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static final _amount = RegExp(r'^[\d.]+ [KMGT]?B$');
}

/// Ticks once a minute while something shows how long ago a thing was.
final minuteProvider = StreamProvider.autoDispose<int>((ref) => Stream.periodic(const Duration(minutes: 1), (i) => i));

/// How long ago, or how long until a time to come, and from a day on the date and time; the year only when it is a year or more.
String agoText(AppL10n l, int at) {
  final d = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(at));
  if (d.isNegative) {
    // To the nearest: what is due in six hours isn't "in 5 hours" a moment later.
    final minutes = (-d.inSeconds / 60).round(), hours = (-d.inSeconds / 3600).round();
    if (minutes < 1) return l.soon;
    if (minutes < 60) return l.inMinutes(minutes);
    if (-d.inHours < 24) return l.inHours(hours);
  } else if (d.inMinutes < 1) {
    return l.latencyJustNow;
  }
  if (!d.isNegative && d.inHours < 1) return l.minutesAgo(d.inMinutes);
  if (!d.isNegative && d.inDays < 1) return l.hoursAgo(d.inHours);
  return DateFormat(d.inDays.abs() < 365 ? 'd MMMM HH:mm' : 'd MMM y HH:mm', l.localeName).format(DateTime.fromMillisecondsSinceEpoch(at));
}

String msText(double v) => v < 10 ? v.toStringAsFixed(1) : v.round().toString();

/// The ping while the line is busy, under the speed that keeps it so.
class BusyPing extends StatelessWidget {
  const BusyPing(this.ping, {super.key, required this.done});
  final double ping;

  /// Of a finished test: what isn't known then won't be.
  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final quiet = context.t.label.copyWith(color: c.inkSecondary), style = context.t.labelStrong.copyWith(color: c.ink);
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(child: Text(AppL10n.of(context).speedBusyPing, maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet)),
          const SizedBox(width: 6),
          AnimatedSwitcher(
            duration: Motion.medium,
            layoutBuilder: (current, previous) => Stack(alignment: AlignmentDirectional.centerEnd, children: [...previous, ?current]),
            child: ping == 0 && !done
                ? SpeedSkeleton(style, '000 ms')
                : Row(
                    key: const ValueKey('value'),
                    mainAxisSize: MainAxisSize.min,
                    textDirection: TextDirection.ltr,
                    children: [
                      PacedRoller(ping == 0 ? '–' : msText(ping), style: style),
                      if (ping > 0) ...[const SizedBox(width: 3), Text('ms', style: quiet)],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// How long ago a test was, kept up to date.
class TestAge extends ConsumerWidget {
  const TestAge(this.at, {super.key});
  final int at;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(minuteProvider);
    return SprFadeText(agoText(AppL10n.of(context), at), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.label.copyWith(color: context.c.inkSecondary));
  }
}

/// Which server a test went through, by its icon and name, and how long ago it was.
class TestedWith extends ConsumerWidget {
  const TestedWith({super.key, required this.tunnel, this.direct = false, required this.at, this.status, this.under = false});

  /// Empty for a pool of servers.
  final String tunnel;

  /// The VPN was off.
  final bool direct;
  final int at;

  /// In place of the time.
  final String? status;

  /// The time under the name, not beside it.
  final bool under;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    ref.watch(minuteProvider);
    final server = ref.watch(serversProvider.select((s) => s.servers.where((x) => x.id == tunnel).firstOrNull));
    Widget icon(IconData i) => Icon(i, size: IconSize.s, color: c.inkSecondary);
    // A server deleted since has neither: the time is left.
    final (Widget? mark, String name) = direct
        ? (icon(LucideIcons.globe), l.speedNoVpn)
        : tunnel.isEmpty
        ? (icon(LucideIcons.sparkles), l.autoName)
        : (server == null ? null : SprFlagIcon(server.flag, size: 16, cdn: server.cdn), server?.name ?? '');
    final named = [
      if (mark != null) ...[mark, const SizedBox(width: 6)],
      if (name.isNotEmpty) Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: (under ? context.t.bodyStrong : context.t.label).copyWith(color: c.ink))),
    ];
    final time = SprFadeText(status ?? agoText(l, at), maxLines: 1, style: context.t.label.copyWith(color: c.inkSecondary));
    return under
        ? Column(mainAxisSize: MainAxisSize.min, children: [Row(mainAxisSize: MainAxisSize.min, children: named), const SizedBox(height: 3), time])
        : Row(mainAxisSize: MainAxisSize.min, children: [...named, if (name.isNotEmpty) const SizedBox(width: 10), time]);
  }
}

/// The dial's marks, evenly spaced: most lines are in its first half, and a gigabit one still fits.
const _marks = [0.0, 1.0, 5.0, 10.0, 50.0, 100.0, 250.0, 500.0, 1000.0];

/// Where [v] is on the dial, 0 to 1.
double dialPosition(double v) {
  for (var i = 1; i < _marks.length; i++) {
    if (v < _marks[i]) return (i - 1 + (v - _marks[i - 1]) / (_marks[i] - _marks[i - 1])) / (_marks.length - 1);
  }
  return 1;
}

/// Two arcs on one scale: the download outside, the upload inside.
class SpeedDial extends StatelessWidget {
  const SpeedDial({super.key, required this.down, required this.up, required this.size, required this.shown, required this.child});

  /// In the unit shown.
  final double down, up;
  final double size;

  /// How much of it shows, 0 to 1.
  final double shown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: Offset(dialPosition(down), dialPosition(up))),
        duration: still ? Duration.zero : Motion.medium,
        curve: Curves.easeOut,
        builder: (context, v, child) => RepaintBoundary(child: CustomPaint(painter: _DialPainter(v.dx, v.dy, shown, c, context.t.labelStrong), child: child)),
        child: Center(child: child),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.down, this.up, this.shown, this.c, this.mark);
  final double down, up, shown;
  final AppColors c;
  final TextStyle mark;
  static const _from = math.pi * .75, _sweep = math.pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.width / 2 - 8, inner = outer - 18;
    void arc(double r, double width, double to, Color color) => canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      _from,
      _sweep * to,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
    if (shown == 0) return;
    Color seen(Color color) => Color.lerp(color.clear, color, shown)!;
    final track = seen(c.control);
    arc(outer, 14, 1, track);
    arc(inner, 6, 1, track);
    if (down > 0) arc(outer, 14, down, seen(c.dataDown));
    if (up > 0) arc(inner, 6, up, seen(c.dataUp));
    for (var i = 0; i < _marks.length; i++) {
      final part = i / (_marks.length - 1), angle = _from + _sweep * part;
      final text = TextPainter(
        text: TextSpan(text: _marks[i].round().toString(), style: mark.copyWith(color: seen(math.max(down, up) >= part && math.max(down, up) > 0 ? c.ink : c.inkSecondary))),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, center + Offset(math.cos(angle), math.sin(angle)) * (inner - size.width * .075) - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.down != down || old.up != up || old.shown != shown || old.c != c || old.mark != mark;
}
