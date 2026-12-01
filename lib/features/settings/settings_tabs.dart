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
    final reduce = MediaQuery.of(context).disableAnimations;
    return PageScaffold(title: l.settingsGroup, children: [
      const SettingsTabs(),
      ClipRect(
        child: AnimatedSwitcher(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) {
            final incoming = child.key == ValueKey(nav.page);
            final dir = nav.forward ? 1.0 : -1.0;
            return SlideTransition(position: Tween(begin: Offset((incoming ? dir : -dir), 0), end: Offset.zero).animate(anim), child: child);
          },
          child: KeyedSubtree(key: ValueKey(nav.page), child: SettingsEmbed(child: page(nav.page))),
        ),
      ),
    ]);
  }
}
