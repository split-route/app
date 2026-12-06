import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/controls.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../shell/destination_meta.dart';

/// General, Advanced and About as tabs at the top of the phone's Settings page, where the sidebar that lists them is not there.
class SettingsTabs extends ConsumerWidget {
  const SettingsTabs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final page = ref.watch(navProvider).page;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 4),
      child: SegmentTabs<Destination>(
        options: settingsPages,
        selected: settingsPages.contains(page) ? page : Destination.general,
        label: (d) => d.title(l),
        expand: true,
        onChanged: (d) => ref.read(navProvider.notifier).go(d),
      ),
    );
  }
}

/// The phone's Settings page: a fixed title and tabs, and the chosen tab's content, which slides left or right when the tab changes
/// (without fading, like the bottom bar's pages).
class SettingsHost extends ConsumerWidget {
  const SettingsHost({super.key, required this.page});
  final Widget Function(Destination) page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final nav = ref.watch(navProvider);
    // While another page is the open one (the Settings page shown beside it during a swipe) the first tab is what shows.
    final shown = settingsPages.contains(nav.page) ? nav.page : Destination.general;
    final reduce = MediaQuery.of(context).disableAnimations;
    return PageScaffold(title: l.settingsGroup, children: [
      const SettingsTabs(),
      // The height follows the new tab at once and is eased by AnimatedSize; the old tab leaves over it without taking part in the
      // layout (a Stack of both is as tall as the taller one, and its height jumped when the old tab was removed).
      ClipRect(
        child: AnimatedSize(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: reduce ? Duration.zero : const Duration(milliseconds: 200),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                for (final p in previous) Positioned(top: 0, left: 0, right: 0, child: p),
                if (current != null) current,
              ],
            ),
            transitionBuilder: (child, anim) {
              final incoming = child.key == ValueKey(shown);
              final dir = nav.forward ? 1.0 : -1.0;
              return SlideTransition(position: Tween(begin: Offset((incoming ? dir : -dir), 0), end: Offset.zero).animate(anim), child: child);
            },
            child: KeyedSubtree(key: ValueKey(shown), child: SettingsEmbed(child: page(shown))),
          ),
        ),
      ),
    ]);
  }
}
