import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_roller/text_roller.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/pause.dart';
import '../shared/actions.dart';

/// The state's letters roll one after the other, as on Home.
const _stagger = Duration(milliseconds: 40);
const _roll = TextRollerOptions(motion: CurveMotion(time: Motion.medium), stagger: _stagger);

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
    final button = SprButton(
      wantsOn ? l.disconnect : l.connect,
      icon: wantsOn ? LucideIcons.square : LucideIcons.power,
      tone: wantsOn ? c.danger : c.accentText,
      size: SprSize.medium,
      onPressed: () => toggleConnection(context, ref),
    );
    final beside = !(context.isCompact && context.isLargeText);
    return SprPanel(
      child: Padding(
        padding: const EdgeInsets.all(Space.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SprIconTile(icon: wantsOn ? LucideIcons.shieldCheck : LucideIcons.shieldOff, tone: on ? c.success : (wantsOn ? c.accent : c.inkSecondary), size: TileSize.card),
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
                                style: context.t.bodyStrong.copyWith(color: c.ink),
                                options: _roll,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      DefaultTextStyle.merge(
                        style: context.t.label.copyWith(color: c.inkSecondary),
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
                if (beside) ...[const SizedBox(width: Space.m), button],
              ],
            ),
            if (!beside) ...[const SizedBox(height: Space.m), button],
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
