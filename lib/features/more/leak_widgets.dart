import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/describe.dart' show flagOf;
import '../../domain/leak.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/leak_test.dart';
import '../../state/leak_watch.dart' show leakFix, leakFixName, leakReason;
import '../../state/prefs.dart';
import '../../state/security.dart';
import '../routing/routing_page.dart' show storedRuleTitle;
import 'speed_page.dart' show lineTestsProvider;
import 'speed_widgets.dart' show Detail, DetailCard, TestedWith, addressOf;

/// Why the test can't run now, or null.
String? leakBlocker(AppL10n l, WidgetRef ref) {
  if (!ref.watch(lineTestsProvider)) return l.toolOldService;
  if (ref.watch(connectionProvider.select((s) => s.phase)) != Phase.on) return l.leakNeedsVpn;
  return ref.pref(D.proxyMode) ? l.leakProxyMode : null;
}

(IconData, Color) leakMark(AppColors c, LeakVerdict v) => switch (v) {
  LeakVerdict.safe => (LucideIcons.circleCheck, c.success),
  LeakVerdict.byRule => (LucideIcons.route, c.warning),
  LeakVerdict.leak => (LucideIcons.circleAlert, c.danger),
  LeakVerdict.unknown => (LucideIcons.circleQuestionMark, c.inkSecondary),
};

/// What the person can turn on against the leaks of [s], where it is still off.
Map<LeakCheck, SecurityCheck> leakFixes(LeakState s, List<SecurityResult> checks) => {
  for (final MapEntry(:key, :value) in s.answers.entries)
    if (value.verdict == LeakVerdict.leak)
      if (leakFix(key) case final fix? when checks.any((r) => r.check == fix && r.isOpen)) key: fix,
};

/// Turns on Block IPv6 or Block STUN.
void turnOnCheck(WidgetRef ref, SecurityCheck check) {
  if (check == SecurityCheck.stun) return ref.setPref(K.blockStun, true);
  final id = ref.read(ipv6RuleProvider)?.id;
  if (id != null) unawaited(ref.read(rulesProvider.notifier).setEnabled(id, true));
}

String leakTitle(AppL10n l, LeakVerdict v) => switch (v) {
  LeakVerdict.safe => l.leakSafe,
  LeakVerdict.byRule => l.leakByRule,
  LeakVerdict.leak => l.leakFound,
  LeakVerdict.unknown => l.leakUnknown,
};

String leakName(AppL10n l, LeakCheck k) => switch (k) {
  LeakCheck.address => l.leakIpv4,
  LeakCheck.dns => l.leakDns,
  LeakCheck.webrtc => l.leakWebrtc,
  LeakCheck.ipv6 => l.leakIpv6,
};

/// Four checks as one strip, colored by what each found; without an answer, plain.
class LeakStrip extends StatelessWidget {
  const LeakStrip(this.state, {super.key});
  final LeakState state;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final k in LeakCheck.values) ...[
        if (k.index > 0) const SizedBox(width: 3),
        Expanded(flex: k == LeakCheck.webrtc ? 4 : 3, child: _segment(context, k, state.answers[k])), // the longest name
      ],
    ],
  );

  Widget _segment(BuildContext context, LeakCheck k, LeakAnswer? a) {
    final c = context.c;
    final mark = a == null ? null : leakMark(c, a.verdict);
    const round = Radius.circular(Radii.control);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: Motion.medium,
          height: 10,
          decoration: BoxDecoration(
            color: mark?.$2 ?? c.hairline,
            borderRadius: BorderRadiusDirectional.horizontal(start: k.index == 0 ? round : Radius.zero, end: k.index == LeakCheck.values.length - 1 ? round : Radius.zero),
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSize(
          duration: Motion.fast,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mark != null || state.running)
                AnimatedSwitcher(
                  duration: Motion.medium,
                  child: mark != null
                      ? Icon(mark.$1, key: ValueKey(a!.verdict), size: 14, color: mark.$2)
                      : Padding(
                          padding: const EdgeInsets.all(1),
                          child: SizedBox.square(dimension: 12, child: CircularProgressIndicator(strokeWidth: 1.6, color: c.inkSecondary)),
                        ),
                ),
              if (mark != null || state.running) const SizedBox(width: 5),
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(leakName(AppL10n.of(context), k), maxLines: 1, style: context.t.bodyStrong.copyWith(color: c.ink)))),
            ],
          ),
        ),
      ],
    );
  }
}

/// Why the test can't run now, in the button's place.
class LeakBlocker extends StatelessWidget {
  const LeakBlocker(this.text, {super.key, required this.height});
  final String text;
  final double height;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: Center(widthFactor: 1, heightFactor: 1, child: Text(text, textAlign: TextAlign.center, style: context.t.body.copyWith(color: context.c.warning, height: 1.45))),
  );
}

/// The verdict with the way to ask for it, whether that and the notices happen by themselves, and what was not simply fine.
class LeakCard extends ConsumerWidget {
  const LeakCard(this.s, {super.key, required this.button});
  final LeakState s;

  /// Null where the page has it elsewhere.
  final Widget? button;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final fixes = leakFixes(s, ref.watch(securityProvider));
    final firstReason = LeakCheck.values.where((k) => (s.answers[k]?.verdict ?? LeakVerdict.safe) != LeakVerdict.safe).firstOrNull;
    // Each part changes its own height, slowly; the server's line is always there, so a test that starts moves nothing.
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium,
          curve: Curves.easeOut,
          alignment: AlignmentDirectional.topStart,
          child: Semantics(
          liveRegion: true,
          child: SprFadeText(
            s.done ? leakTitle(l, s.verdict) : (s.running ? l.leakRunning : l.leakNever),
            style: context.t.heading.copyWith(color: s.done && s.verdict == LeakVerdict.leak ? c.danger : c.ink),
          ),
        )),
        const SizedBox(height: 4),
        s.done ? TestedWith(tunnel: s.tunnel, at: s.at) : TestedWith(tunnel: ref.watch(autoPooledProvider) ? '' : ref.watch(effectiveServerIdProvider), at: 0, status: ''),
      ],
    );
    return SprCard(
      footer: isMacOS || isAndroid
          ? SprToggleRow(title: l.leakWatch, subtitle: l.leakWatchDesc, value: ref.pref(K.leakWatch), onChanged: (v) => ref.setPref(K.leakWatch, v))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (button case final b?)
            if (context.isCompact) ...[words, const SizedBox(height: 14), b] else Row(children: [Expanded(child: words), const SizedBox(width: 16), Flexible(child: Align(alignment: AlignmentDirectional.centerEnd, heightFactor: 1, child: b))])
          else
            words,
          const SizedBox(height: 18),
          LeakStrip(s),
          // Why, for what is not simply fine.
          for (final k in LeakCheck.values)
            _Unfold(switch (s.answers[k]) {
              final a? when a.verdict != LeakVerdict.safe => Padding(
                key: ValueKey(a.verdict),
                // The first stands further off: the strip is one thing, the reasons another.
                padding: EdgeInsets.only(top: k == firstReason ? 20 : 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(padding: const EdgeInsets.only(top: 1), child: Icon(leakMark(c, a.verdict).$1, size: 16, color: leakMark(c, a.verdict).$2)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: '${leakName(l, k)}  ',
                              style: context.t.bodyStrong.copyWith(color: c.ink),
                              children: [TextSpan(text: _why(l, ref, k, a), style: context.t.body.copyWith(color: c.inkSecondary, height: 1.4))],
                            ),
                          ),
                          if (fixes[k] case final fix?) ...[
                            const SizedBox(height: Space.s),
                            SprButton(l.leakFix(leakFixName(l, fix)), size: SprSize.small, onPressed: () => turnOnCheck(ref, fix)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _ => null,
            }),
        ],
      ),
    );
  }

  static String _why(AppL10n l, WidgetRef ref, LeakCheck k, LeakAnswer a) => switch (a.verdict) {
    LeakVerdict.byRule => a.rule!.kind == 'default' ? l.leakRuleDefault : l.leakRule(a.rule!.kind == 'list' ? storedRuleTitle(l, ref.read(rulesProvider).rules, a.rule!.list) : a.rule!.tunnel),
    LeakVerdict.leak => leakReason(l, k),
    _ => l.leakCheckUnknown,
  };
}

/// Opens to [child] and closes on it, fading.
class _Unfold extends StatelessWidget {
  const _Unfold(this.child);
  final Widget? child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium,
    switchInCurve: Curves.easeOut,
    switchOutCurve: Curves.easeIn,
    transitionBuilder: (child, a) => SizeTransition(sizeFactor: a, alignment: Alignment.topCenter, child: FadeTransition(opacity: a, child: child)),
    child: child ?? const SizedBox(width: double.infinity),
  );
}

/// The connection that was tested, and beside it what each check saw, in the color of its verdict.
class LeakDetails extends ConsumerWidget {
  const LeakDetails(this.s, {super.key});
  final LeakState s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final id = s.running ? (ref.watch(autoPooledProvider) ? '' : ref.watch(effectiveServerIdProvider)) : s.tunnel;
    final server = ref.watch(serversProvider.select((x) => x.servers.where((e) => e.id == id).firstOrNull));
    // The two addresses are asked for first; an answer means that both are in, or failed.
    final asking = s.running && s.answers.isEmpty;
    String? own(String? v) => v == null || v.isEmpty ? (asking ? null : l.leakNotKnown) : v;
    Detail seen(LeakCheck k, IconData icon) {
      final a = s.answers[k];
      return Detail(
        icon,
        leakName(l, k),
        a == null ? (s.running ? null : '–') : (a.seen.isNotEmpty ? a.seen.map(k == LeakCheck.dns ? _tidy : (x) => x).toSet().join('\n') : (a.verdict == LeakVerdict.safe ? l.leakNotSeen : l.leakNotKnown)),
        networks: k == LeakCheck.dns,
        tone: a == null || a.verdict == LeakVerdict.unknown ? null : leakMark(c, a.verdict).$2,
      );
    }

    final country = s.own?.country ?? '';
    final connection = DetailCard(title: l.connection, rows: Detail.connection(l, server: server, direct: false, address: addressOf(s.exit), loading: asking && s.exit == null, gone: id.isNotEmpty));
    final outside = DetailCard(
      title: l.leakSeen,
      rows: [
        seen(LeakCheck.address, LucideIcons.globe),
        seen(LeakCheck.ipv6, LucideIcons.network),
        seen(LeakCheck.dns, LucideIcons.bookOpen),
        seen(LeakCheck.webrtc, LucideIcons.video),
        Detail(LucideIcons.house, l.leakOwn, own(s.own?.ip), mark: country.isEmpty ? null : SprFlagIcon(flagOf(country), size: 16)),
        Detail(LucideIcons.building2, l.leakOwnProvider, own(networkName(s.own?.provider ?? '')), networks: true),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < kCardRowMin
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [connection, const SizedBox(height: 12), outside])
          : IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: connection), const SizedBox(width: 12), Expanded(child: outside)]),
            ),
    );
  }

  /// "CLOUDFLARENET, DE" as "Cloudflare, DE".
  static String _tidy(String network) {
    final key = networkKey(network), comma = network.lastIndexOf(', ');
    return key.isEmpty ? network : networkName(key) + (comma < 0 ? '' : network.substring(comma));
  }
}
