import 'package:material_ui/material_ui.dart';

/// The app's fonts on every platform: Inter, and Vazirmatn (Arabic script only) behind it for Persian and Arabic text. Both are
/// variable fonts, so the weight is their `wght` axis. (System fonts were tried: their Persian fallback had uneven weights.)
const appFont = 'Inter';
const fontFallback = ['Vazirmatn'];

/// A text style in [appFont] with the weight on its axis too. (The name is from when it was the only face.)
TextStyle inter(double size, [int weight = 400, Color? color, double? letterSpacing, double? height]) => TextStyle(
      fontFamily: appFont,
      fontFamilyFallback: fontFallback,
      fontSize: size,
      fontWeight: FontWeight.values[((weight ~/ 100) - 1).clamp(0, 8)],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );

/// The type scale of the macOS app: five sizes with set weights.
abstract final class Type {
  static TextStyle title = inter(22, 600);
  static TextStyle heading = inter(15, 600);
  static TextStyle body = inter(13.5);
  static TextStyle bodyStrong = inter(13.5, 500);
  static TextStyle sidebar = inter(14.5);
  static TextStyle sidebarStrong = inter(14.5, 500);
  static TextStyle secondary = inter(12);
  static TextStyle caption = inter(11, 500);
  static TextStyle mono(double size, [int weight = 600]) => TextStyle(
        fontFamily: 'Menlo',
        fontFamilyFallback: const ['SF Mono', 'Consolas', 'DejaVu Sans Mono', 'monospace'],
        fontSize: size,
        fontWeight: FontWeight.values[((weight ~/ 100) - 1).clamp(0, 8)],
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
