import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import 'destination_meta.dart';

/// Navigation on a phone: Routing, Servers, Home (in the middle), Statistics and Settings (which opens General; Advanced and About are
/// tabs at the top of the settings pages).
const bottomNavPages = [Destination.routing, Destination.servers, Destination.home, Destination.statistics, Destination.general];

class BottomNav extends ConsumerWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final page = ref.watch(navProvider).page;
    final current = settingsPages.contains(page) ? Destination.general : page;
    // A floating capsule: the chosen page is a pill with its icon and name, the others are icons. The pill grows and shrinks with
    // the content (AnimatedSize), so the change glides instead of jumping. Dark theme: a navy capsule with a white pill. Light theme:
    // a white capsule (Telegram's) with a gray pill, the name and icon in the text color.
    final light = Theme.of(context).brightness == Brightness.light;
    final bar = light ? Colors.white : const Color(0xFF1B2735);
    final quiet = light ? const Color(0xFF67717F) : const Color(0xFF8798AB);
    final pill = light ? context.c.ground : Colors.white;
    final onPill = light ? context.c.ink : const Color(0xFF1B2735);
    final rim = light ? Colors.black.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.08);
    final hoverFill = light ? Colors.black.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.08);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: bar,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: rim),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: light ? 0.16 : 0.25), blurRadius: 18, offset: const Offset(0, 6))],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final d in bottomNavPages)
              SprPressable(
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
                  final label = d == Destination.general ? l.settingsGroup : d.title(l);
                  return focusRing(
                    context,
                    focused,
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      height: 44,
                      // Unselected: 20 + 2 * 12 = 44, as wide as it is tall, so its hover is a circle.
                      padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 12),
                      decoration: BoxDecoration(
                        color: selected ? pill : (hover || pressed ? hoverFill : hoverFill.withValues(alpha: 0)),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(d.icon, size: 20, color: selected ? onPill : quiet),
                          if (selected) ...[
                            const SizedBox(width: 8),
                            Text(label, maxLines: 1, style: fontStyle(13.5, 600, onPill)),
                          ],
                        ]),
                      ),
                    ),
                    radius: 22,
                  );
                },
              ),
          ]),
        ),
      ),
    );
  }
}
