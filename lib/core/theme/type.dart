import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';

/// The app's font: the system's own (SF Pro) on Apple platforms, like the macOS app and other native apps, and the bundled Inter
/// elsewhere. Persian and Arabic text falls back to the system's face on every platform.
// Tests run on the host but only have the bundled Inter (the system font would be measured as a placeholder).
final String appFont = Platform.environment.containsKey('FLUTTER_TEST')
    ? 'Inter'
    : Platform.isMacOS
    ? '.AppleSystemUIFont'
    : Platform.isIOS
        ? 'CupertinoSystemText'
        : 'Inter';

/// The face before [appFont] for Persian and Arabic text, chosen at start in main (`K.faFont`; a test of which looks best). None in tests.
List<String> persianFonts = const [];

/// The faces in the order text is looked up in them. The Persian face goes first: the system font can draw Arabic script by itself
/// (through its own cascade), so as a fallback it would never be asked. A Persian face with no Latin letters passes those on.
List<String> get _families => [...persianFonts, appFont];

/// A text style in [appFont], with Vazirmatn behind it for Persian and Arabic. Inter and Vazirmatn are variable fonts, so the
/// weight is their `wght` axis too; the system font takes `fontWeight` only. (The name is from when Inter was the only face.)
TextStyle inter(double size, [int weight = 400, Color? color, double? letterSpacing, double? height]) => TextStyle(
      fontFamily: _families.first,
      fontFamilyFallback: _families.sublist(1),
      fontSize: size,
      fontWeight: FontWeight.values[((weight ~/ 100) - 1).clamp(0, 8)],
      // The weight axis serves Inter and Vazirmatn; the system font ignores it and takes `fontWeight`.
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
