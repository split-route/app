import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../../core/format.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/pause.dart';
import '../shared/actions.dart';

/// The connection, one card.
class ConnectionCard extends ConsumerWidget {
  const ConnectionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final conn = ref.watch(connectionProvider);
    final st = ref.watch(serversProvider);
    final on = conn.phase == Phase.on;
    final wantsOn = conn.phase == Phase.on || conn.phase == Phase.connecting;
    final paused = conn.phase == Phase.off ? ref.watch(pauseProvider) : null;
    final title = switch (conn.phase) {
      Phase.on => l.homeConnected,
      Phase.connecting => l.homeConnecting,
      Phase.failed => l.homeNotConnected,
      Phase.off => paused == null ? l.disconnected : l.homePaused,
    };
    final name = st.selected?.name;
    // Slim: Home has the full card. Here it says what is on and switches it: the state on the first line, the server and the time
    // on the second.
    return SprPanel(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 10),
        child: Row(
          children: [
            _SwitchIcon(on: wantsOn, on_: LucideIcons.shieldCheck, off: LucideIcons.shieldOff, size: 34, tone: c.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (on) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        // The same rolling letters as Home's status.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: SprRollText(
                            title,
                            style: AppText.bodyStrong.copyWith(color: c.ink),
                            options: TextRollerOptions(
                              motion: CurveMotion(time: const Duration(milliseconds: 300)),
                              stagger: const Duration(milliseconds: 40),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  DefaultTextStyle.merge(
                    style: AppText.secondary.copyWith(color: c.inkSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    // The time while connected (or what is left of a pause) and " · ", then the server's name, cut with "…" when long (one line, always).
                    child: Row(
                      children: [
                        if (on || paused != null) ...[_SessionClock(since: conn.since, until: paused), const Text(' · ')],
                        Flexible(
                          // Always there, connecting too: the card keeps its height. Another server fades in over the old name instead
                          // of replacing it at once.
                          child: AnimatedSwitcher(
                            duration: Motion.medium,
                            layoutBuilder: (current, previous) =>
                                Stack(alignment: AlignmentDirectional.centerStart, children: [...previous, ?current]),
                            child: Text(
                              name ?? l.selectServerThenConnect,
                              key: ValueKey(name),
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _ConnectPill(on: wantsOn, onTap: () => toggleConnection(context, ref)),
          ],
        ),
      ),
    );
  }
}

/// The HH:MM:SS of the clock, or what is left [until] the end of a pause, in the surrounding text style.
class _SessionClock extends StatefulWidget {
  const _SessionClock({required this.since, this.until});
  final DateTime? since, until;
  @override
  State<_SessionClock> createState() => _SessionClockState();
}

class _SessionClockState extends State<_SessionClock> {
  late final Stream<int> _ticks = Stream.periodic(const Duration(seconds: 1), (i) => i);

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
    stream: _ticks,
    builder: (_, _) => Text(
      widget.until != null ? countdown(widget.until!.difference(DateTime.now())) : uptime(widget.since == null ? Duration.zero : DateTime.now().difference(widget.since!)),
      style: DefaultTextStyle.of(context).style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    ),
  );
}

/// Connect or Disconnect, a pill: red with a stop square while the VPN is on or coming up, the accent with a power icon otherwise.
class _ConnectPill extends StatelessWidget {
  const _ConnectPill({required this.on, required this.onTap});
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final tone = on ? c.danger : c.accent;
    final label = on ? l.disconnect : l.connect;
    return SprPressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (_, hover, _, _) => AnimatedContainer(
        duration: Motion.fast,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: hover ? 0.2 : 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            on
                ? Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(2.5)),
                  )
                : Icon(LucideIcons.power, size: 13, color: tone),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppText.secondary.copyWith(color: tone, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card's icon: lit with the accent while on, grey while off, the symbol turning into the other when the switch moves.
class _SwitchIcon extends StatelessWidget {
  const _SwitchIcon({required this.on, required this.on_, required this.off, required this.size, required this.tone});
  final bool on;
  final IconData on_, off;
  final double size;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: Motion.medium,
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        color: on ? tone : c.control,
      ),
      child: AnimatedSwitcher(
        duration: Motion.medium,
        transitionBuilder: (child, a) => ScaleTransition(
          scale: a,
          child: FadeTransition(opacity: a, child: child),
        ),
        child: Icon(on ? on_ : off, key: ValueKey(on), size: size * 0.5, color: on ? Colors.white : c.inkSecondary),
      ),
    );
  }
}
