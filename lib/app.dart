import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/responsive.dart';
import 'core/theme/colors.dart';
import 'core/theme/theme.dart';
import 'core/widgets/theme_reveal.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/shell/shell.dart';
import 'features/upgrade/service_install_page.dart';
import 'l10n/app_localizations.dart';
import 'state/android_notification.dart' show navButtonsProvider;
import 'state/prefs.dart';
import 'state/service_install.dart';

/// The brightness the [K.theme] preference gives, on a system that is [system].
Brightness brightnessOf(String pref, Brightness system) => switch (pref) {
  'light' => Brightness.light,
  'dark' => Brightness.dark,
  _ => system,
};

/// Sets the theme, revealed from [from]'s widget (see [SprThemeReveal]).
Future<void> setTheme(BuildContext from, WidgetRef ref, String pref) =>
    SprThemeReveal.change(from, brightnessOf(pref, MediaQuery.platformBrightnessOf(from)), () => ref.read(prefsProvider.notifier).set(K.theme, pref));

/// The [K.theme] preference as a theme mode.
ThemeMode themeModeOf(String pref) => switch (pref) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

const appLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppL10n.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

class SplitrouteApp extends ConsumerWidget {
  const SplitrouteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navButtons = ref.watch(navButtonsProvider);
    final install = ref.watch(serviceInstallProvider);
    return MaterialApp(
      title: 'Split Route',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeModeOf(ref.pref(K.theme)),
      themeAnimationDuration: Duration.zero, // the change is revealed by SprThemeReveal, not cross-faded
      locale: localeOf(ref.pref(K.locale)),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      // Edge to edge: the system bars are transparent over the page, and their icons are dark on a light page and light on a dark one.
      builder: (context, child) {
        final light = Theme.of(context).brightness == Brightness.light;
        final mq = MediaQuery.of(context);
        // Three-button navigation sits over a list that scrolls under it: the app draws its own scrim there, in the page's color
        // (Android 15+ ignores a navigation bar color, and the system's contrast scrim is near-black on this page).
        // Gesture navigation has no buttons to keep readable: it stays clear (navButtonsProvider, from Android's tappable insets).
        // ponytail: only a bottom bar is drawn; in landscape a phone's buttons may be at a side, with nothing behind them.
        final buttons = navButtons && mq.viewPadding.bottom > 0;
        final page = AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarContrastEnforced: false,
            statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
            systemNavigationBarIconBrightness: light
                ? Brightness.dark
                : Brightness.light,
            statusBarBrightness: light ? Brightness.light : Brightness.dark,
          ),
          child: Stack(
            alignment: Alignment.topLeft,
            children: [
              // Over everything, dialogs too, while the service is installed: nothing under it takes a key.
              ExcludeFocus(excluding: install != null, child: SprThemeReveal(child: child!)),
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: install == null,
                  child: AnimatedSwitcher(
                    duration: mq.disableAnimations ? Duration.zero : Motion.slow,
                    child: install == null ? const SizedBox.shrink() : ServiceInstallPage(install),
                  ),
                ),
              ),
              if (buttons)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: mq.viewPadding.bottom,
                  child: IgnorePointer(child: ColoredBox(color: context.c.ground.withValues(alpha: 0.85))),
                ),
            ],
          ),
        );
        return SprDensity(density: densityOf(mq.size.width), child: page);
      },
      // The first-run page until it is finished, then the app: a cross-fade, not a page pushed on top.
      home: AnimatedSwitcher(
        duration: Motion.slow,
        child: ref.pref(K.onboarded) ? const Shell() : const OnboardingPage(),
      ),
    );
  }
}
