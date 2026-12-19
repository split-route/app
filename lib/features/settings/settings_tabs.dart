import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/basics.dart' show SprRoundButton;
import '../../core/widgets/controls.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/swipe_pager.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../shell/destination_meta.dart';
import 'about_page.dart';
import 'advanced_page.dart';
import 'general_page.dart';

/// Opens Settings. A phone: a page of its own pushed over the app, which goes back with its button, the system's back, or iOS's
/// swipe from the edge. A wider screen: General, which the sidebar lists with the other settings pages.
void openSettings(BuildContext context, WidgetRef ref) {
  if (!context.isCompact) return ref.read(navProvider.notifier).go(Destination.general);
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
}

/// A phone's Settings: a back button and the title, General, Advanced and About as tabs, and the chosen tab's content, which slides
/// left or right when the tab changes (without fading, like the bottom bar's pages) and follows a swipe to the next tab.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  var _tab = Destination.general;
  var _forward = true;

  /// Set by a swipe, which has slid the new tab in already: that change is instant.
  final _swiped = ValueNotifier(false);

  /// Where a swipe has the pages, for the tabs' pill.
  final _progress = ValueNotifier<double?>(null);

  @override
  void dispose() {
    _swiped.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _go(Destination d) => setState(() {
    _forward = settingsPages.indexOf(d) >= settingsPages.indexOf(_tab);
    _tab = d;
  });

  static Widget _page(Destination d) => SprSettingsEmbed(
    child: switch (d) {
      Destination.advanced => const AdvancedPage(),
      Destination.about => const AboutPage(),
      _ => const GeneralPage(),
    },
  );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final reduce = MediaQuery.of(context).disableAnimations;
    final instant = _swiped.value;
    if (instant) WidgetsBinding.instance.addPostFrameCallback((_) => _swiped.value = false);
    final duration = reduce || instant ? Duration.zero : const Duration(milliseconds: 200);
    final rtl = context.isRtl;
    return Scaffold(
      backgroundColor: context.c.ground,
      body: SafeArea(
        bottom: false,
        child: SprPageScaffold(
          title: l.settingsGroup,
          leading: SprRoundButton(
            icon: rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.maybePop(context),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16, top: 4),
              child: ValueListenableBuilder(
                valueListenable: _progress,
                builder: (context, at, _) =>
                    SprSegmentTabs<Destination>(options: settingsPages, selected: _tab, position: at, label: (d) => d.title(l), expand: true, onChanged: _go),
              ),
            ),
            SprSwipePager<Destination>(
              pages: settingsPages,
              current: _tab,
              handedOver: _swiped,
              progress: _progress,
              // The pages are inside the page's margins: they slide as whole screens would, a margin apart on each side.
              gap: context.isCompact ? 32 : 48,
              onGo: _go,
              pageOf: _page,
              // The height follows the new tab at once and is eased by AnimatedSize; the old tab leaves over it without taking part in
              // the layout (a Stack of both is as tall as the taller one, and its height jumped when the old tab was removed).
              child: ClipRect(
                // Its duration never changes (a swipe's instant change is only the switcher's): changed in the middle of a resize, it
                // would re-dirty the box while it lays out.
                child: AnimatedSize(
                  duration: reduce ? Duration.zero : const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: duration,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topCenter,
                      clipBehavior: Clip.none,
                      children: [
                        for (final p in previous) Positioned(top: 0, left: 0, right: 0, child: p),
                        ?current,
                      ],
                    ),
                    transitionBuilder: (child, anim) {
                      final incoming = child.key == ValueKey(_tab);
                      final dir = (_forward ? 1.0 : -1.0) * (rtl ? -1.0 : 1.0);
                      return SlideTransition(position: Tween(begin: Offset(incoming ? dir : -dir, 0), end: Offset.zero).animate(anim), child: child);
                    },
                    child: KeyedSubtree(key: ValueKey(_tab), child: _page(_tab)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
