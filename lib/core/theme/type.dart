import 'package:material_ui/material_ui.dart';

/// Inter is a variable font: weight is the `wght` axis, so each style sets both the axis and `fontWeight`.
TextStyle inter(double size, [int weight = 400, Color? color, double? letterSpacing, double? height]) => TextStyle(
      fontFamily: 'Inter',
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
