import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'text_styles.dart';

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme = ColorScheme.fromSeed(seedColor: c.accent, brightness: brightness).copyWith(
    primary: c.accent,
    onPrimary: Colors.white,
    surface: c.surface,
    onSurface: c.ink,
    error: c.danger,
    outline: c.hairline,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.ground,
    canvasColor: c.surface,
    fontFamily: appFont,
    fontFamilyFallback: fontFallback,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    visualDensity: VisualDensity.compact,
    dividerColor: c.hairline,
    textTheme: TextTheme(
      bodyLarge: AppText.body.copyWith(color: c.ink),
      bodyMedium: AppText.body.copyWith(color: c.ink),
      bodySmall: AppText.secondary.copyWith(color: c.inkSecondary),
      titleMedium: AppText.heading.copyWith(color: c.ink),
      titleLarge: AppText.title.copyWith(color: c.ink),
      labelLarge: AppText.bodyStrong.copyWith(color: c.ink),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 600),
      textStyle: AppText.secondary.copyWith(color: c.ground),
      decoration: BoxDecoration(color: c.ink.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(6)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.panel),
        side: BorderSide(color: c.hairline),
      ),
      textStyle: AppText.body.copyWith(color: c.ink),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.panel + 4), side: BorderSide(color: c.hairline)),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(6),
      radius: const Radius.circular(3),
      thumbColor: WidgetStatePropertyAll(c.inkSecondary.withValues(alpha: 0.35)),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: c.accent, selectionColor: c.accent.withValues(alpha: 0.25)),
    extensions: [c],
  );
}
