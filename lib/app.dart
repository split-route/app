import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'core/platform.dart';
import 'core/theme/colors.dart';
import 'core/theme/theme.dart';
import 'features/shell/shell.dart';
import 'l10n/app_localizations.dart';
import 'state/prefs.dart';

class SplitrouteApp extends ConsumerWidget {
  const SplitrouteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.pref(K.theme);
    final locale = ref.pref(K.locale);
    return MaterialApp(
      title: 'Split Route',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      themeAnimationDuration: const Duration(milliseconds: 250),
      locale: locale == 'system' ? null : Locale(locale),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: [
        AppL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Edge to edge: the system bars are transparent over the page, and their icons are dark on a light page and light on a dark one.
      builder: (context, child) {
        final light = Theme.of(context).brightness == Brightness.light;
        final mq = MediaQuery.of(context);
        // Three-button navigation sits over a list that scrolls under it: the app draws its own scrim there, in the page's color
        // (Android 15+ ignores a navigation bar color, and the system's contrast scrim is near-black on this page).
        // Gesture navigation has back-swipe edges and no buttons to keep readable: it stays clear.
        // ponytail: "no left gesture inset" stands for three-button navigation (Android says it outright only to native code:
        // WindowInsets.tappableElement), and only a bottom bar is drawn (in landscape the buttons may be at a side).
        final buttons = isAndroid && mq.viewPadding.bottom > 0 && mq.systemGestureInsets.left == 0;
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
