import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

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
      // Edge to edge: the system bars take the page's color, and their icons are dark on a light page and light on a dark one. Three-button
      // navigation gets the system's scrim, so its buttons stay readable over a list that scrolls under them.
      builder: (context, child) {
        final light = Theme.of(context).brightness == Brightness.light;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarContrastEnforced: true, // a scrim behind three-button navigation only; gesture navigation stays clear
            statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
            systemNavigationBarIconBrightness: light
                ? Brightness.dark
                : Brightness.light,
            statusBarBrightness: light ? Brightness.light : Brightness.dark,
          ),
          child: child!,
        );
      },
      home: const Shell(),
    );
  }
}
