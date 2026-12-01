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
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    constraints: const BoxConstraints(minHeight: 52),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      // Always a gradient: a solid color and a gradient don't blend, which flickered at the halfway point.
                      gradient: selected
                          ? LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.accentLight, c.accent])
                          : LinearGradient(colors: [if (hover || pressed) c.hover else c.hover.withValues(alpha: 0), if (hover || pressed) c.hover else c.hover.withValues(alpha: 0)]),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(7),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [selected ? Colors.white : d.tile.withValues(alpha: 0.85), selected ? Colors.white.withValues(alpha: 0.9) : d.tile],
                          ),
                        ),
                        child: TweenAnimationBuilder<Color?>(
                          tween: ColorTween(end: selected ? c.accent : Colors.white),
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          builder: (_, color, _) => Icon(d.icon, size: 14, color: color),
                        ),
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
