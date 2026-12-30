import 'package:material_ui/material_ui.dart';

import '../responsive.dart' show Density;
import 'colors.dart';
import 'text_styles.dart';

ThemeData buildTheme(Brightness brightness) {
  final t = AppTypography.of(Density.pointer);
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme = ColorScheme.fromSeed(seedColor: c.accent, brightness: brightness).copyWith(
    primary: c.accent,
    onPrimary: AppColors.onAccent,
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
      bodyLarge: t.body.copyWith(color: c.ink),
      bodyMedium: t.body.copyWith(color: c.ink),
      bodySmall: t.label.copyWith(color: c.inkSecondary),
      titleMedium: t.heading.copyWith(color: c.ink),
      titleLarge: t.title.copyWith(color: c.ink),
      labelLarge: t.bodyStrong.copyWith(color: c.ink),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 600),
      textStyle: t.label.copyWith(color: c.ground),
      decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(Radii.control)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: AppColors.barrier,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.panel),
        side: BorderSide(color: c.hairline),
      ),
      textStyle: t.body.copyWith(color: c.ink),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card), side: BorderSide(color: c.hairline)),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(6),
      radius: const Radius.circular(3),
      thumbColor: WidgetStatePropertyAll(c.inkSecondary.outlineTone),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: c.accent, selectionColor: c.accent.tintStrong),
    extensions: [c, const AppTypography()],
  );
}
