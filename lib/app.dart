import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/colors.dart';
import 'core/theme/theme.dart';
import 'features/shell/shell.dart';
import 'l10n/app_localizations.dart';
import 'state/android_notification.dart' show navButtonsProvider;
import 'state/prefs.dart';

/// The [K.theme] preference as a theme mode.
ThemeMode themeModeOf(String pref) => switch (pref) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

/// The [K.locale] preference as a locale; null follows the system.
Locale? localeOf(String pref) => pref == 'system' ? null : Locale(pref);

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
    return MaterialApp(
      title: 'Split Route',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeModeOf(ref.pref(K.theme)),
      themeAnimationDuration: const Duration(milliseconds: 250),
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
        return AnnotatedRegion<SystemUiOverlayStyle>(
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
              child!,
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
      },
      home: const Shell(),
    );
  }
}
