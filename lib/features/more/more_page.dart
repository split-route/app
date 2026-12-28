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
import '../../core/widgets/page_scaffold.dart';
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
import 'control_page.dart';
import 'diagnosis_page.dart';
import 'leak_page.dart';
import 'security_page.dart';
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

/// The connection's tools, a card each in uneven rows: the two tests with their last result, then the others with a glimpse of what they
/// say. A phone, which has no button for Statistics, also has today's traffic. The live connections are only named: they say which sites
/// were visited, so they are not asked for until their page is open.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    const gap = SizedBox(height: 12);
    Widget pair(int flex, Widget a, int flexB, Widget b) => IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(flex: flex, child: a), const SizedBox(width: 12), Expanded(flex: flexB, child: b)]),
    );
    final position = ref.pref(K.warp);
    final warp = _Tile(
      icon: LucideIcons.cloud,
      tone: c.warning,
      title: 'WARP',
      hint: l.moreWarpHint,
      glimpse: _Pill(warpPositionName(l, position), position.isEmpty ? c.inkSecondary : c.success),
      onTap: () => openWarp(context, ref),
    );
    final live = _Tile(icon: LucideIcons.activity, tone: c.success, title: l.connections, hint: l.moreLiveHint, onTap: () => openConnections(context, ref));
    final why = _Tile(icon: LucideIcons.stethoscope, tone: c.accent, title: l.whyTitle, hint: l.moreWhyHint, glimpse: const _Checks(), onTap: () => openDiagnosis(context, ref));
    final site = _Tile(
      icon: LucideIcons.route,
      tone: c.violet,
      title: l.moreRouteTitle,
      hint: l.moreRouteHint,
      onTap: () => showRouteTest(context),
    );
    final browser = _Tile(
      icon: LucideIcons.globe,
      tone: c.inkSecondary,
      title: l.moreInBrowser,
      hint: l.moreBrowserHint,
      flat: true,
      onTap: () => showAppDialog<void>(context, (_) => const _InBrowser()),
    );
    final control = _Tile(
      icon: LucideIcons.bot,
      tone: c.pink,
      title: l.controlTitle,
      hint: l.moreControlHint,
      glimpse: _Pill(ref.pref(K.control) ? l.on : l.off, ref.pref(K.control) ? c.success : c.inkSecondary),
      onTap: () => openControl(context, ref),
    );
    final protected = ref.watch(threatsBlockedProvider);
    final threats = _Tile(
      icon: LucideIcons.shieldAlert,
      tone: c.danger,
      title: l.threatsTitle,
      hint: l.moreThreatsHint,
      glimpse: _Pill(protected ? l.on : l.off, protected ? c.success : c.inkSecondary),
      onTap: () => openThreats(context, ref),
    );
    final bad = ref.watch(securityProvider).where((r) => r.count > 0 && !r.check.advice).length;
    final security = _Tile(
      icon: LucideIcons.shieldCheck,
      tone: c.success,
      title: l.secTitle,
      hint: l.moreSecHint,
      glimpse: _Pill(bad == 0 ? l.secGood : l.secCount(bad), bad == 0 ? c.success : c.warning),
      onTap: () => openSecurity(context, ref),
    );
    return SprPageScaffold(
      title: l.more,
      children: [
        if (context.isCompact) ...[const _Today(), gap],
        LayoutBuilder(
          builder: (context, box) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: box.maxWidth >= kCardRowMin
                ? [pair(1, const _Speed(), 1, const _Leaks()), gap, pair(2, warp, 3, why), gap, if (controlSupported) ...[control, gap], pair(3, site, 2, live), gap, pair(1, threats, 1, security), gap, browser]
                : [const _Speed(), gap, const _Leaks(), gap, pair(1, warp, 1, live), gap, if (controlSupported) ...[control, gap], pair(1, threats, 1, security), gap, why, gap, site, gap, browser],
          ),
        ),
      ],
    );
  }
}

/// A tool: its colored icon, its name, a few words, and at the top [glimpse], what it says or can say.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.tone, required this.title, required this.hint, required this.onTap, this.glimpse, this.flat = false});
  final IconData icon;
  final Color tone;
  final String title, hint;
  final Widget? glimpse;
  final VoidCallback onTap;

  /// In one line, the icon beside the name.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: tone.withValues(alpha: .14), borderRadius: BorderRadius.circular(11)),
      child: Icon(icon, size: 19, color: tone),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Heading(title),
        const SizedBox(height: 2),
        Text(hint, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.secondary.copyWith(color: context.c.inkSecondary)),
      ],
    );
    return _Card(
      onTap: onTap,
      label: title,
      child: flat
          ? Row(children: [badge, const SizedBox(width: 12), Expanded(child: text)])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [badge, const SizedBox(width: 8), Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: glimpse))]),
                const SizedBox(height: 14),
                text,
              ],
            ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.tone);
  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.medium,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: tone.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
    child: SprFadeText(text, style: AppText.secondary.copyWith(color: tone, fontWeight: FontWeight.w600)),
  );
}

/// The steps of the last check, a mark each in the color of what it found.
class _Checks extends ConsumerWidget {
  const _Checks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final checks = ref.watch(diagnosisProvider).checks;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          for (final step in CheckStep.values)
            AnimatedContainer(
              duration: Motion.medium,
              width: 6,
              height: 16,
              decoration: BoxDecoration(
                color: switch (checks.where((c) => c.step == step).firstOrNull?.mark) {
                  CheckMark.ok => c.success,
                  CheckMark.warn => c.warning,
                  CheckMark.fail => c.danger,
                  _ => c.hairline,
                },
                borderRadius: BorderRadius.circular(3),
              ),
            ),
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
          Text(l.toolsNote, style: AppText.secondary.copyWith(color: context.c.inkSecondary, height: 1.45)),
        ],
      ),
    );
  }
}

const _inset = EdgeInsets.all(16);

/// A section's card; one with [onTap] opens its page.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap, this.label, this.padding = _inset});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (onTap == null) return SprPanel(radius: Radii.card, padding: padding, child: child);
    return SprPressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, hover, pressed, focused) => focusRing(
        context,
        focused,
        SprPanel(radius: Radii.card, padding: padding, color: Color.alphaBlend(pressed ? c.control : (hover ? c.hover : Colors.transparent), c.surface), child: child),
        radius: Radii.card,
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
    final name = Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.heading.copyWith(color: c.ink));
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(child: name),
              const SizedBox(width: 4),
              Icon(context.isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight, size: 16, color: c.inkSecondary),
            ],
          ),
        ),
        if (at case final at?) ...[const SizedBox(width: 12), TestAge(at)]
        else if (status case final status?) ...[const SizedBox(width: 12), Text(status, style: AppText.secondary.copyWith(color: c.inkSecondary))],
      ],
    );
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
      figure(l.download, bytesText(data.fold(0, (a, b) => a + b.down)), c.accent),
      figure(l.upload, bytesText(data.fold(0, (a, b) => a + b.up)), c.violet),
      figure(l.peakSpeed, speedText(data.fold(0, (a, b) => math.max(a, b.peakDown)).toDouble(), unit)),
    ]);
    final hours = ExcludeSemantics(child: CustomPaint(painter: _HoursPainter([for (final b in data) (b.down.toDouble(), b.up.toDouble())], c, rtl: context.isRtl)));
    return _Card(
      onTap: () => openStatistics(context, ref),
      label: l.todayUsage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(l.todayUsage),
          const SizedBox(height: 12),
          if (!ref.pref(K.statistics))
            Text(l.statsOff, style: AppText.secondary.copyWith(color: c.inkSecondary))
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

/// A bar an hour, the upload on the download.
class _HoursPainter extends CustomPainter {
  _HoursPainter(this.hours, this.c, {required this.rtl});
  final List<(double, double)> hours;
  final AppColors c;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (hours.isEmpty) return;
    final top = hours.fold(0.0, (a, h) => math.max(a, h.$1 + h.$2));
    final step = size.width / hours.length, width = math.min(step - 2, 8.0);
    for (final (i, (down, up)) in hours.indexed) {
      final x = step * (rtl ? hours.length - 1 - i : i) + (step - width) / 2;
      // An hour with nothing keeps a mark, so the day reads as a whole.
      final all = top == 0 ? 0.0 : (down + up) / top;
      final height = math.max(3.0, size.height * all);
      final bar = RRect.fromRectAndRadius(Rect.fromLTWH(x, size.height - height, width, height), const Radius.circular(2));
      if (down + up == 0) {
        canvas.drawRRect(bar, Paint()..color = c.hairline);
        continue;
      }
      canvas
        ..save()
        ..clipRRect(bar)
        ..drawRRect(bar, Paint()..color = c.accent)
        ..drawRect(Rect.fromLTWH(x, size.height - height, width, height * up / (down + up)), Paint()..color = c.violet)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_HoursPainter old) => old.c != c || old.rtl != rtl || !listEquals(old.hours, hours);
}

/// The last test's speeds, its lines behind them; the one that runs, while it does. The rest is on its page.
class _Speed extends ConsumerWidget {
  const _Speed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final s = ref.watch(speedTestProvider);
    final run = s.run;
    final (speeds, _) = SpeedFigure.of(l, context.c, run, bytes: ref.pref(K.speedUnit) == 'bytes', speeds: 28, wide: true);
    return _Card(
      onTap: () => openSpeedTest(context, ref),
      label: l.toolSpeedTest,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(top: 48, child: SpeedTrace(run: run, fade: .35)),
          Padding(
            padding: _inset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Heading(l.toolSpeedTest, at: run == null || s.running ? null : run.at, status: s.running ? l.leakRunning : l.speedNever),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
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

/// The last leak test's four checks as one strip, colored by what each found.
class _Leaks extends ConsumerWidget {
  const _Leaks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final s = ref.watch(leakProvider);
    return _Card(
      onTap: () => openLeakTest(context, ref),
      label: s.done ? '${l.leakTest}, ${leakTitle(l, s.verdict)}' : l.leakTest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween, // beside a taller card the strip is at the bottom
        children: [
          _Heading(l.leakTest, at: s.done ? s.at : null, status: s.running ? l.leakRunning : l.leakNever),
          const SizedBox(height: 20),
          LeakStrip(s),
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
          height: 36,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name, style: AppText.bodyStrong.copyWith(color: hover ? c.ink : c.accentText)),
              const SizedBox(width: 5),
              Icon(LucideIcons.externalLink, size: 13, color: c.inkSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
