import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'core/theme/theme.dart';
import 'features/shell/shell.dart';
import 'l10n/app_localizations.dart';
import 'state/app_state.dart';
import 'state/automation.dart';
import 'state/native_events.dart';
import 'state/prefs.dart';
import 'state/services.dart';
import 'state/smart_select.dart';

class SplitrouteApp extends ConsumerWidget {
  const SplitrouteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // What runs for as long as the app does: the service sync, the traffic log, the latency card and the automatic updates.
    ref.watch(syncProvider);
    ref.watch(trafficLogProvider);
    ref.watch(latencyProvider);
    ref.watch(automationProvider);
    ref.watch(smartSelectProvider);
    ref.watch(nativeEventsProvider);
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
      home: const Shell(),
    );
  }
}
