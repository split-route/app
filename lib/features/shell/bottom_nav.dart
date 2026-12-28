import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import 'destination_meta.dart';

/// Navigation on a phone: Routing, Servers, Home (in the middle), More and Settings (General; Advanced and About are tabs at the top of
/// the page). Statistics opens from More's first card, and from Home.
const bottomNavPages = [Destination.routing, Destination.servers, Destination.home, Destination.more, Destination.general];

class BottomNav extends ConsumerWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final page = ref.watch(navProvider).page;
    final current = phoneTabOf(page);
    String name(Destination d) => d == Destination.general ? l.settingsGroup : d.title(l);
    // A floating capsule: the chosen page is a pill with its icon and name, the others are icons. The pill grows and shrinks with
    // the content (AnimatedSize), so the change glides instead of jumping.
    final c = context.c;
    final still = MediaQuery.disableAnimationsOf(context);
    final duration = still ? Duration.zero : Motion.medium;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.m),
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: Space.s),
          decoration: BoxDecoration(
            color: c.bar,
            borderRadius: BorderRadius.circular(Radii.full),
            border: Border.all(color: c.hairline),
            boxShadow: Shadows.bar,
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final d in bottomNavPages)
              SprPressable(
                onTap: () {
                  if (d == current && (d == page || settingsPages.contains(page))) {
                    ref.read(scrollTopProvider.notifier).request();
                  } else {
                    ref.read(navProvider.notifier).go(d);
                  }
                },
                semanticLabel: name(d),
                builder: (context, hover, pressed, focused) {
                  final selected = d == current;
                  final label = name(d);
                  return focusRing(
                    context,
                    focused,
                    AnimatedContainer(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      height: 44,
                      // Unselected: 20 + 2 * 12 = 44, as wide as it is tall, so its hover is a circle.
                      padding: EdgeInsets.symmetric(horizontal: selected ? Space.l : Space.m),
                      decoration: BoxDecoration(
                        color: selected ? c.barPill : (pressed ? c.control : (hover ? c.hover : c.hover.clear)),
                        borderRadius: BorderRadius.circular(Radii.full),
                      ),
                      child: AnimatedSize(
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(d.icon, size: IconSize.l, color: selected ? c.onBarPill : c.inkSecondary),
                          if (selected) ...[
                            const SizedBox(width: Space.s),
                            Text(label, maxLines: 1, style: context.t.labelStrong.copyWith(color: c.onBarPill)),
                          ],
                        ]),
                      ),
                    ),
                    radius: Radii.full,
                  );
                },
              ),
          ]),
        ),
      ),
    );
  }
}
