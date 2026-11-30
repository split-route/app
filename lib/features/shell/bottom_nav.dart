import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/basics.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import 'destination_meta.dart';

/// Navigation on a phone: Home, Servers, Routing, Statistics and Settings (which opens General; Advanced and About are
/// tabs at the top of the settings pages).
const bottomNavPages = [Destination.home, Destination.servers, Destination.routing, Destination.statistics, Destination.general];

class BottomNav extends ConsumerWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final page = ref.watch(navProvider).page;
    final current = settingsPages.contains(page) ? Destination.general : page;
    return Container(
      decoration: BoxDecoration(color: c.sidebar, border: Border(top: BorderSide(color: c.hairline))),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Row(children: [
        for (final d in bottomNavPages)
          Expanded(
            child: Pressable(
              onTap: () {
                if (d == current && d == page) {
                  ref.read(scrollTopProvider.notifier).request();
                } else if (d != current) {
                  ref.read(navProvider.notifier).go(d);
                }
              },
              semanticLabel: d == Destination.general ? l.settingsGroup : d.title(l),
              builder: (context, hover, pressed, focused) {
                final selected = d == current;
                return focusRing(
                  context,
                  focused,
                  AnimatedContainer(
                    duration: kFast,
                    constraints: const BoxConstraints(minHeight: 52),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: selected ? LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.accentLight, c.accent]) : null,
                      color: !selected && (hover || pressed) ? c.hover : null,
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                      AnimatedContainer(
                        duration: kFast,
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(7),
                          color: selected ? Colors.white : null,
                          gradient: selected ? null : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [d.tile.withValues(alpha: 0.85), d.tile]),
                        ),
                        child: Icon(d.icon, size: 14, color: selected ? c.accent : Colors.white),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        d == Destination.general ? l.settingsGroup : d.title(l),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: inter(10.5, selected ? 600 : 500, selected ? Colors.white : c.inkSecondary),
                      ),
                    ]),
                  ),
                  radius: 12,
                );
              },
            ),
          ),
      ]),
    );
  }
}
