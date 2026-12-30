import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../control/server.dart' show controlSupported;
import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/grid.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/leak.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/diagnosis.dart';
import '../../state/leak_test.dart';
import '../../state/prefs.dart';
import '../../state/security.dart';
import '../../state/speed_test.dart';
import '../../state/statistics.dart';
import '../../state/threats.dart';
import '../connections/connections_page.dart' show openConnections;
import '../routing/rule_dialogs.dart' show showRouteTest;
import '../statistics/statistics_page.dart' show openStatistics;
import 'check_page.dart';
import 'control_page.dart';
import 'diagnosis_widgets.dart';
import 'leak_widgets.dart';
import 'speed_page.dart';
import 'speed_widgets.dart';
import 'threats_page.dart';
import 'warp_page.dart';

/// The websites that test the browser itself, which only it can show.
const _sites = [
  ('Speedtest', 'https://www.speedtest.net'),
  ('BrowserLeaks DNS', 'https://browserleaks.com/dns'),
  ('BrowserLeaks WebRTC', 'https://browserleaks.com/webrtc'),
  ('BrowserLeaks IP', 'https://browserleaks.com/ip'),
  ('Test IPv6', 'https://test-ipv6.com'),
];

/// The connection's tools, a card each: the two tests with their last result, then the others with a glimpse of what they
/// say. A phone, which has no button for Statistics, also has today's traffic. The live connections are only named: they say which sites
/// were visited, so they are not asked for until their page is open.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    Widget state(bool on, String text, {Color? tone}) => SprPill.status(text, tone: tone ?? (on ? c.success : c.inkSecondary));
    final position = ref.pref(K.warp), control = ref.pref(K.control), threats = ref.watch(threatsBlockedProvider);
    return SprPageScaffold(
      title: l.more,
      maxWidth: kDashboardMax,
      children: [
        SprGrid(
          children: [
            if (context.isCompact) const SprSpan(child: _Today()),
            const SprSpan(wide: 6, child: _Speed()),
            const SprSpan(wide: 6, child: _Check()),
            SprSpan(
              wide: 6,
              narrow: 2,
              child: _Tile(icon: LucideIcons.cloud, tone: AppColors.warp, title: 'WARP', hint: l.moreWarpHint, glimpse: state(position.isNotEmpty, warpPositionName(l, position)), onTap: () => openWarp(context, ref)),
            ),
            SprSpan(
              wide: 6,
              narrow: 2,
              child: _Tile(icon: LucideIcons.activity, tone: c.dataDown, title: l.connections, hint: l.moreLiveHint, onTap: () => openConnections(context, ref)),
            ),
            SprSpan(
              wide: 6,
              narrow: 2,
              child: _Tile(icon: LucideIcons.shieldAlert, tone: c.tagIndigo, title: l.threatsTitle, hint: l.moreThreatsHint, glimpse: state(threats, threats ? l.on : l.off), onTap: () => openThreats(context, ref)),
            ),
            SprSpan(
              wide: 6,
              narrow: 2,
              child: _Tile(icon: LucideIcons.route, tone: c.tagPink, title: l.moreRouteTitle, hint: l.moreRouteHint, onTap: () => showRouteTest(context)),
            ),
            if (controlSupported)
              SprSpan(
                wide: 6,
                child: _Tile(icon: LucideIcons.bot, tone: c.dataUp, title: l.controlTitle, hint: l.moreControlHint, glimpse: state(control, control ? l.on : l.off), onTap: () => openControl(context, ref)),
              ),
            SprSpan(
              wide: controlSupported ? 6 : 12,
              child: _Tile(icon: LucideIcons.globe, tone: c.dataDown, title: l.moreInBrowser, hint: l.moreBrowserHint, onTap: () => showAppDialog<void>(context, (_) => const _InBrowser())),
            ),
          ],
        ),
      ],
    );
  }
}

/// A tool: its icon, its name, a few words, and at the top [glimpse], the state it is in.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.tone, required this.title, required this.hint, required this.onTap, this.glimpse});
  final IconData icon;

  /// Of the icon, to find the tool by; its state is in [glimpse].
  final Color tone;
  final String title, hint;
  final Widget? glimpse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprCard(
      onTap: onTap,
      label: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SprIconTile(icon: icon, tone: tone, size: TileSize.card),
              const SizedBox(width: Space.s),
              Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: glimpse)),
            ],
          ),
          const SizedBox(height: Space.m),
          Row(
            children: [
              Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.t.heading.copyWith(color: c.ink))),
              const SizedBox(width: Space.xs),
              const SprChevron(),
            ],
          ),
          const SizedBox(height: Space.hair),
          Text(hint, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.t.label.copyWith(color: c.inkSecondary)),
        ],
      ),
    );
  }
}

/// The websites that test the browser itself.
class _InBrowser extends StatelessWidget {
  const _InBrowser();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return SprDialog(
      title: l.moreInBrowser,
      width: 440,
      actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (name, url) in _sites) _Site(name, url),
          const SizedBox(height: 6),
          Text(l.toolsNote, style: context.t.label.copyWith(color: context.c.inkSecondary, height: 1.45)),
        ],
      ),
    );
  }
}

/// A title that opens its page, and at its other end when its reading was taken.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.at, this.status});
  final String title;
  final int? at;

  /// Said while there is no [at].
  final String? status;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final name = Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.heading.copyWith(color: c.ink));
    final head = Row(children: [Flexible(child: name), const SizedBox(width: Space.xs), const SprChevron()]);
    final end = switch ((at, status)) {
      (final at?, _) => TestAge(at),
      (_, final status?) => Text(status, style: context.t.label.copyWith(color: c.inkSecondary)),
      _ => null,
    };
    if (end == null) return head;
    if (context.isCompact && context.isLargeText) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [head, end]);
    return Row(children: [Expanded(child: head), const SizedBox(width: Space.m), end]);
  }
}

/// What went through since midnight, and in which hours.
class _Today extends ConsumerWidget {
  const _Today();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    if (ModalRoute.isCurrentOf(context) ?? true) ref.watch(statsLiveProvider(true));
    final data = ref.watch(statsProvider(StatsRange.today));
    final unit = ref.pref(K.speedUnit) == 'bytes' ? SpeedUnit.bytes : SpeedUnit.bits;
    SpeedFigure figure(String label, String text, [Color? tone]) {
      final p = text.split(' ');
      return SpeedFigure(label, p[0], p[1], tone: tone);
    }

    final figures = EvenRow([
      figure(l.download, bytesText(data.fold(0, (a, b) => a + b.down)), c.dataDown),
      figure(l.upload, bytesText(data.fold(0, (a, b) => a + b.up)), c.dataUp),
      figure(l.peakSpeed, speedText(data.fold(0, (a, b) => math.max(a, b.peakDown)).toDouble(), unit)),
    ]);
    final hours = ExcludeSemantics(child: CustomPaint(painter: _HoursPainter([for (final b in data) (b.down.toDouble(), b.up.toDouble())], c)));
    return SprCard(
      onTap: () => openStatistics(context, ref),
      label: l.todayUsage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(l.todayUsage),
          const SizedBox(height: 12),
          if (!ref.pref(K.statistics))
            Text(l.statsOff, style: context.t.label.copyWith(color: c.inkSecondary))
          else
            LayoutBuilder(
              builder: (context, box) => box.maxWidth < 440
                  ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [figures, const SizedBox(height: 14), SizedBox(height: 36, child: hours)])
                  : Row(children: [Expanded(flex: 3, child: figures), const SizedBox(width: 20), Expanded(flex: 2, child: SizedBox(height: 46, child: hours))]),
            ),
        ],
      ),
    );
  }
}

/// A bar an hour, the upload on the download. Time goes left to right in every language, as in Statistics.
class _HoursPainter extends CustomPainter {
  _HoursPainter(this.hours, this.c);
  final List<(double, double)> hours;
  final AppColors c;

  @override
  void paint(Canvas canvas, Size size) {
    if (hours.isEmpty) return;
    final top = hours.fold(0.0, (a, h) => math.max(a, h.$1 + h.$2));
    final step = size.width / hours.length, width = math.min(step - 2, 8.0);
    for (final (i, (down, up)) in hours.indexed) {
      final x = step * i + (step - width) / 2;
      // An hour with nothing keeps a mark, so the day reads as a whole.
      final all = top == 0 ? 0.0 : (down + up) / top;
      final height = math.max(3.0, size.height * all);
      final bar = RRect.fromRectAndRadius(Rect.fromLTWH(x, size.height - height, width, height), Radius.circular(width / 3));
      if (down + up == 0) {
        canvas.drawRRect(bar, Paint()..color = c.hairline);
        continue;
      }
      canvas
        ..save()
        ..clipRRect(bar)
        ..drawRRect(bar, Paint()..color = c.dataDown)
        ..drawRect(Rect.fromLTWH(x, size.height - height, width, height * up / (down + up)), Paint()..color = c.dataUp)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_HoursPainter old) => old.c != c || !listEquals(old.hours, hours);
}

/// The last test's speeds, its lines behind them; the one that runs, while it does. The rest is on its page.
class _Speed extends ConsumerWidget {
  const _Speed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final s = ref.watch(speedTestProvider);
    final run = s.run;
    final (speeds, _) = SpeedFigure.of(l, context.c, run, bytes: ref.pref(K.speedUnit) == 'bytes', speeds: context.t.display, wide: true);
    return SprCard(
      onTap: () => openSpeedTest(context, ref),
      label: l.toolSpeedTest,
      padding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.passthrough, // as tall as the card beside it
        children: [
          Positioned.fill(top: 48, child: SpeedTrace(run: run, fade: .35)),
          Padding(
            padding: const EdgeInsets.all(Space.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // the speeds are at the bottom
              children: [
                _Heading(l.toolSpeedTest, at: run == null || s.running ? null : run.at, status: s.running ? l.leakRunning : l.speedNever),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  // Beside the lines, and in the same place before there are any.
                  child: FractionallySizedBox(widthFactor: .68, child: EvenRow(speeds, gap: 10)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How the connection, the leak test and the settings were when last looked at, a line each.
class _Check extends ConsumerWidget {
  const _Check();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final d = ref.watch(diagnosisProvider), s = ref.watch(leakProvider);
    final open = ref.watch(securityProvider).where((r) => r.isOpen && !r.check.advice).length;
    if (s.done) ref.watch(minuteProvider); // its age
    const never = LucideIcons.circleMinus;
    final (leakIcon, leakTone) = leakMark(c, s.verdict);
    final lines = <(IconData, Color, String, String)>[
      if (d.running)
        (LucideIcons.circle, c.accent, l.connection, l.leakRunning)
      else if (d.done)
        switch (stepMark(l, c, Check(CheckStep.connection, d.finding?.mark ?? CheckMark.ok))) { final m => (m.$1, m.$2, l.connection, m.$3) }
      else
        (never, c.inkSecondary, l.connection, l.whySkipped),
      if (s.running)
        (LucideIcons.circle, c.accent, l.leakTest, l.leakRunning)
      else if (s.done)
        (leakIcon, leakTone, l.leakTest, switch (s.verdict) { LeakVerdict.safe => agoText(l, s.at), LeakVerdict.leak => l.whyProblem, _ => l.whyLook })
      else
        (never, c.inkSecondary, l.leakTest, l.whySkipped),
      open == 0 ? (LucideIcons.circleCheck, c.success, l.settingsGroup, l.whyOk) : (LucideIcons.triangleAlert, c.warning, l.settingsGroup, l.secCount(open)),
    ];
    return SprCard(
      onTap: () => openCheck(context, ref),
      label: [l.checkTitle, for (final (_, _, name, word) in lines) '$name: $word'].join(l.listComma),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(l.checkTitle),
          const SizedBox(height: Space.hair),
          Text(l.checkHint, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.t.label.copyWith(color: c.inkSecondary)),
          const SizedBox(height: Space.m),
          for (final (i, (icon, tone, name, word)) in lines.indexed) ...[
            if (i > 0) const SizedBox(height: Space.s),
            Row(
              children: [
                Icon(icon, size: IconSize.m, color: tone),
                const SizedBox(width: Space.s),
                Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.body.copyWith(color: c.ink))),
                const SizedBox(width: Space.s),
                Expanded(child: Text(word, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end, style: context.t.label.copyWith(color: tone == c.success ? c.inkSecondary : tone))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Site extends StatelessWidget {
  const _Site(this.name, this.url);
  final String name, url;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprPressable(
      onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      semanticLabel: name,
      builder: (context, hover, pressed, focused) => focusRing(
        context,
        focused,
        SizedBox(
          height: context.controls.medium,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name, maxLines: 1, style: context.t.bodyStrong.copyWith(color: hover ? c.ink : c.accentText)),
              const SizedBox(width: Space.tight),
              Icon(LucideIcons.externalLink, size: IconSize.s, color: c.inkSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
