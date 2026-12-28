import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../link/daemon_link.dart' show lineTestApiRev;
import '../../models/models.dart' show Phase, Server;
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../../state/speed_test.dart';
import 'history.dart';
import 'speed_widgets.dart';
import 'tool_page.dart';

/// Whether the installed service can run the speed and leak tests; true until it says what it is.
final lineTestsProvider = Provider<bool>((ref) => (ref.watch(syncProvider.select((s) => s.status?.apiRev)) ?? lineTestApiRev) >= lineTestApiRev);

void openSpeedTest(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.speedTest, const SpeedPage());

const _move = Duration(milliseconds: 520);

/// Start alone in the middle until a test starts. Then the dial takes its place and makes room for the numbers and the connection they are of: beside it, or
/// under it on a phone.
class SpeedPage extends ConsumerStatefulWidget {
  const SpeedPage({super.key});

  @override
  ConsumerState<SpeedPage> createState() => _SpeedPageState();
}

class _SpeedPageState extends ConsumerState<SpeedPage> {
  /// The earlier one chosen from the history, until a test starts or it is deleted.
  SpeedRun? _old;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final now = ref.watch(speedTestProvider);
    final old = !now.running && ref.watch(speedHistoryProvider).contains(_old) ? _old : null;
    final s = old == null ? now : SpeedTestState(run: old);
    final able = ref.watch(lineTestsProvider);
    final run = s.run;
    final still = MediaQuery.disableAnimationsOf(context);
    final notes = [
      if (!able) (l.toolOldService, c.warning),
    ];

    return SprPageScaffold(
      title: l.toolSpeedTest,
      leading: const ToolBack(),
      actions: HistoryButton<SpeedRun>(
        history: speedHistoryProvider,
        enabled: !s.running,
        onPick: (r) => setState(() => _old = r),
        row: (context, r) => _HistoryRow(r),
      ),
      centerVertically: true,
      children: [
        LayoutBuilder(
          builder: (context, box) => TweenAnimationBuilder<double>(
            tween: Tween(end: run == null ? 0 : 1),
            duration: still ? Duration.zero : _move,
            curve: Curves.easeInOutCubic,
            builder: (context, t, _) => _layout(box.maxWidth, t, s, able ? _start : null),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSize(
          duration: still ? Duration.zero : Motion.medium,
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              for (final (text, color) in notes)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(text, textAlign: TextAlign.center, style: context.t.label.copyWith(color: color)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _start() {
    setState(() => _old = null);
    ref.read(speedTestProvider.notifier).start();
  }

  /// [t] of the way from Start alone to the dial with everything.
  Widget _layout(double width, double t, SpeedTestState s, VoidCallback? start) {
    const gap = 24.0;
    final wide = width >= kCardRowMin;
    final alone = math.min(width, wide ? 400.0 : 350.0), beside = math.min(wide ? width * .42 : width, wide ? 380.0 : 300.0);
    final dial = _Dial(state: s, size: alone + (beside - alone) * t, open: t, onStart: start);
    if (t == 0) return Center(child: dial);
    Widget opening(Widget child) => Opacity(opacity: Curves.easeIn.transform(t), child: child);
    if (!wide) {
      return Column(
        children: [
          dial,
          ClipRect(child: Align(alignment: Alignment.topCenter, heightFactor: t, child: opening(Padding(padding: const EdgeInsets.only(top: 20), child: _Details(run: s.run))))),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: Center(child: dial)),
        ClipRect(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: t,
            heightFactor: t,
            child: SizedBox(
              width: width - beside,
              child: opening(Padding(padding: const EdgeInsetsDirectional.only(start: gap), child: _Details(run: s.run))),
            ),
          ),
        ),
      ],
    );
  }
}

/// The dial around the number of the moment; in its opening the way to stop or test again, and under it the server and when it was
/// tested. The first time there is only Start in its place, and the server.
class _Dial extends ConsumerWidget {
  const _Dial({required this.state, required this.size, required this.open, required this.onStart});
  final SpeedTestState state;
  final double size;

  /// From 0, nothing tested yet, to 1.
  final double open;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final bytes = ref.pref(K.speedUnit) == 'bytes';
    final run = state.run;
    final done = !state.running && run != null;
    final up = run?.phase == SpeedPhase.upload, ping = run?.phase == SpeedPhase.ping;
    final off = ref.watch(connectionProvider.select((c) => c.phase)) == Phase.off;
    final now = ref.watch(autoPooledProvider) ? '' : ref.watch(effectiveServerIdProvider);

    final still = MediaQuery.disableAnimationsOf(context);
    final reading = Column(
      key: const ValueKey('reading'),
      mainAxisSize: MainAxisSize.min,
      children: [
        PacedRoller(
          ping ? run!.ping.round().toString() : testSpeed(up ? run!.up : run?.down ?? 0, bytes: bytes),
          style: dialNumber(size, c.ink),
          group: run?.phase,
        ),
        SprFadeText(ping ? 'ms' : (bytes ? 'MB/s' : 'Mbps'), style: context.t.body.copyWith(color: c.inkSecondary)),
        const SizedBox(height: 4),
        SprFadeText(ping ? l.speedPing : (up ? l.speedUp : l.speedDown), style: context.t.bodyStrong.copyWith(color: ping ? c.ink : (up ? c.dataUp : c.dataDown))),
      ],
    );
    final button = AnimatedSwitcher(
      duration: still ? Duration.zero : Motion.medium,
      child: run == null
          ? const SizedBox.shrink()
          : state.running
          ? SprButton(l.speedStop, key: const ValueKey('stop'), icon: LucideIcons.square, kind: SprButtonKind.plain, onPressed: ref.read(speedTestProvider.notifier).stop)
          : SprButton(l.speedAgain, key: const ValueKey('again'), icon: LucideIcons.rotateCw, kind: SprButtonKind.plain, onPressed: onStart),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size * .84 + 40 * open,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                child: SpeedDial(
                  size: size,
                  shown: open,
                  down: perSecond(run?.down ?? 0, bytes: bytes),
                  up: perSecond(run?.up ?? 0, bytes: bytes),
                  child: AnimatedSwitcher(
                    duration: still ? Duration.zero : Motion.medium,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: .85, end: 1.0).animate(a), child: child)),
                    child: run == null ? _StartButton(label: l.speedStart, size: size * .6, onPressed: onStart) : SizedBox(width: size * .56, child: FittedBox(fit: BoxFit.scaleDown, child: reading)),
                  ),
                ),
              ),
              Positioned(left: 0, right: 0, bottom: 0, child: Center(child: button)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: size,
          child: TestedWith(
            tunnel: done ? run.tunnel : now,
            direct: done ? run.direct : off,
            at: run?.at ?? 0,
            status: done ? null : (state.running ? l.speedTesting : l.speedNever),
            under: true,
          ),
        ),
      ],
    );
  }
}

/// The two speeds as cards, the rest as text, and the connection.
class _Details extends ConsumerWidget {
  const _Details({required this.run});
  final SpeedRun? run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final (speeds, rest) = SpeedFigure.of(l, c, run, bytes: ref.pref(K.speedUnit) == 'bytes', speeds: context.t.display, rest: context.t.heading);
    final phase = run?.phase;
    Widget card(Widget figure, double ping, Color tone, bool now) => SprPanel(
      radius: Radii.card,
      padding: const EdgeInsets.all(Space.l),
      // The one being measured.
      borderColor: now ? tone : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [figure, const SizedBox(height: 8), BusyPing(ping, done: phase == SpeedPhase.done)],
      ),
    );
    const icons = [LucideIcons.timer, LucideIcons.activity, LucideIcons.packageX];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EvenRow([card(speeds[0], run?.downPing ?? 0, c.dataDown, phase == SpeedPhase.download), card(speeds[1], run?.upPing ?? 0, c.dataUp, phase == SpeedPhase.upload)], gap: 12),
        const SizedBox(height: 16),
        EvenRow([
          for (final (i, figure) in rest.indexed)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icons[i], size: IconSize.m, color: c.inkSecondary),
                const SizedBox(width: 8),
                Flexible(child: figure),
              ],
            ),
        ], gap: 8),
        const SizedBox(height: 16),
        _Connection(run: run),
      ],
    );
  }
}

/// The connection that was tested, or the one there is now until a test says its own; and what the test used.
class _Connection extends ConsumerWidget {
  const _Connection({required this.run});
  final SpeedRun? run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final servers = ref.watch(serversProvider.select((s) => s.servers));
    Server? named(String id) => servers.where((x) => x.id == id).firstOrNull;
    final List<Detail> rows;
    // The one that just finished has its address in a moment: until then what is there now is the same.
    if (run case final r? when r.phase == SpeedPhase.done && (r.address != null || !identical(r, ref.watch(speedTestProvider).run))) {
      final server = named(r.tunnel);
      rows = Detail.connection(l, server: server, direct: r.direct, address: addressOf(r.address), loading: false, gone: r.tunnel.isNotEmpty);
    } else {
      final off = ref.watch(connectionProvider.select((c) => c.phase)) == Phase.off;
      final server = off || ref.watch(autoPooledProvider) ? null : named(ref.watch(effectiveServerIdProvider));
      final address = ref.watch(addressProvider);
      rows = Detail.connection(l, server: server, direct: off, address: address.value, loading: address.isLoading);
    }
    final where = [networkName(run?.provider ?? ''), run?.place ?? ''].where((x) => x.isNotEmpty).join(', ');
    return DetailCard(
      title: l.connection,
      rows: [
        ...rows,
        // Both from the start, so the card doesn't grow during the test.
        Detail(LucideIcons.radioTower, l.speedServer, where.isNotEmpty ? where : (run?.phase == SpeedPhase.done ? '–' : null), mark: (run?.provider ?? '').isEmpty ? null : SprNetworkMark(run!.provider, size: 16)),
        Detail(LucideIcons.arrowDownUp, l.speedData, bytesText(run?.used ?? 0)),
      ],
    );
  }
}

class _HistoryRow extends ConsumerWidget {
  const _HistoryRow(this.run);
  final SpeedRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final bytes = ref.pref(K.speedUnit) == 'bytes';
    Widget speed(IconData icon, Color tone, double v) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: IconSize.s, color: tone),
        const SizedBox(width: 4),
        Text(testSpeed(v, bytes: bytes), style: context.t.bodyStrong.copyWith(color: c.ink)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            speed(LucideIcons.arrowDown, c.dataDown, run.down),
            const SizedBox(width: 12),
            speed(LucideIcons.arrowUp, c.dataUp, run.up),
            const SizedBox(width: 6),
            Text(bytes ? 'MB/s' : 'Mbps', style: context.t.label.copyWith(color: c.inkSecondary)),
          ],
        ),
        const SizedBox(height: 4),
        TestedWith(tunnel: run.tunnel, direct: run.direct, at: run.at),
      ],
    );
  }
}

/// A ring around Start that slowly breathes, to say where to begin.
class _StartButton extends StatefulWidget {
  const _StartButton({required this.label, required this.size, required this.onPressed});
  final String label;
  final double size;
  final VoidCallback? onPressed;

  @override
  State<_StartButton> createState() => _StartButtonState();
}

class _StartButtonState extends State<_StartButton> with SingleTickerProviderStateMixin {
  static const _breathTime = Duration(milliseconds: 1800);
  late final _breath = AnimationController(vsync: this, duration: _breathTime);
  late final _scale = Tween(begin: 1.0, end: .92).animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut));

  void _run() {
    final moves = widget.onPressed != null && !MediaQuery.disableAnimationsOf(context);
    if (moves == _breath.isAnimating) return;
    moves ? _breath.repeat(reverse: true) : _breath.value = 0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(_StartButton old) {
    super.didUpdateWidget(old);
    _run();
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final size = widget.size;
    return Opacity(
      opacity: widget.onPressed == null ? .45 : 1,
      child: SprPressable(
        onTap: widget.onPressed,
        semanticLabel: widget.label,
        builder: (context, hover, pressed, focused) => focusRing(
          context,
          focused,
          SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: ScaleTransition(
                    scale: _scale,
                    child: AnimatedContainer(
                      duration: Motion.fast,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: pressed ? c.accent.tintStrong : (hover ? c.accent.tintSubtle : c.accent.clear),
                        border: Border.all(color: c.accent, width: 2),
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.play, size: IconSize.xl, color: c.accent),
                    const SizedBox(width: Space.s),
                    Text(widget.label, style: context.t.title.copyWith(color: c.accentText)),
                  ],
                ),
              ],
            ),
          ),
          radius: size / 2,
        ),
      ),
    );
  }
}
