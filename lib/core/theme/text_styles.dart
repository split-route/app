import 'package:material_ui/material_ui.dart';

import '../responsive.dart';

/// The app's fonts on every platform: Inter, and Vazirmatn (Arabic script only) behind it for Persian and Arabic text. Both are
/// variable fonts, so the weight is their `wght` axis. (System fonts were tried: their Persian fallback had uneven weights.)
const appFont = 'Inter';
const fontFallback = ['Vazirmatn'];

/// A text style in [appFont] (with the Persian face behind it) with the weight on its axis. Only the theme makes styles: a widget takes
/// one of [AppType]'s roles.
TextStyle fontStyle(double size, [int weight = 400, Color? color, double? letterSpacing, double? height]) => TextStyle(
      fontFamily: appFont,
      fontFamilyFallback: fontFallback,
      fontSize: size,
      fontWeight: FontWeight.values[((weight ~/ 100) - 1).clamp(0, 8)],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      leadingDistribution: TextLeadingDistribution.even,
    );

TextStyle _role(double size, double line, int weight, [double? letterSpacing]) => fontStyle(size, weight, null, letterSpacing, line / size);

TextStyle _mono(double size, double line) => TextStyle(
      fontFamily: 'Menlo',
      fontFamilyFallback: const ['SF Mono', 'Consolas', 'DejaVu Sans Mono', 'monospace'],
      fontSize: size,
      fontWeight: FontWeight.w500,
      height: line / size,
      leadingDistribution: TextLeadingDistribution.even,
    );

/// The type scale: ten roles, and no text in any other size or weight.
@immutable
class AppType {
  const AppType._({
    required this.metric,
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.label,
    required this.labelStrong,
    required this.caption,
    required this.mono,
  });

  factory AppType._of({required bool touch, required bool joined}) => AppType._(
        // Tighter only at the large sizes, and never where letters join.
        metric: touch ? _role(32, 38, 600, joined ? null : -0.8) : _role(34, 40, 600, joined ? null : -0.8),
        display: _role(28, 34, 600, joined ? null : -0.6),
        title: _role(22, 28, 600),
        heading: touch ? _role(17, 24, 600) : _role(16, 22, 600),
        body: touch ? _role(15, 22, 400) : _role(14, 20, 400),
        bodyStrong: touch ? _role(15, 22, 500) : _role(14, 20, 500),
        label: touch ? _role(13, 18, 400) : _role(12, 16, 400),
        labelStrong: touch ? _role(13, 18, 600) : _role(12, 16, 600),
        caption: touch ? _role(12, 16, 500) : _role(11, 14, 500),
        mono: touch ? _mono(13, 18) : _mono(12, 16),
      );

  /// The one live number of a card.
  final TextStyle metric;

  /// A total, the title of the first-run page.
  final TextStyle display;

  /// A page's title.
  final TextStyle title;

  /// A card's or a dialog's title.
  final TextStyle heading;

  /// Rows, buttons, the sidebar.
  final TextStyle body, bodyStrong;

  /// A second line, a section's title, a pill.
  final TextStyle label, labelStrong;

  /// A chart's axis, a chip. Nothing else.
  final TextStyle caption;

  /// Addresses, keys, logs.
  final TextStyle mono;
}

/// The type scale in its two densities, for scripts whose letters stand apart and for those that join (Persian).
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography();

  static final _pointer = AppType._of(touch: false, joined: false), _touch = AppType._of(touch: true, joined: false);
  static final _pointerJoined = AppType._of(touch: false, joined: true), _touchJoined = AppType._of(touch: true, joined: true);

  static AppType of(Density density, {bool joined = false}) => switch (density) {
        Density.pointer => joined ? _pointerJoined : _pointer,
        Density.touch => joined ? _touchJoined : _touch,
      };

  @override
  AppTypography copyWith() => this;
  @override
  AppTypography lerp(AppTypography? other, double t) => this;
}

extension AppTypeContext on BuildContext {
  AppType get t => AppTypography.of(density, joined: isRtl);
}

extension TabularText on TextStyle {
  /// At the system's text size, for what draws its text itself and does not follow it.
  TextStyle scaled(BuildContext context) => copyWith(fontSize: MediaQuery.textScalerOf(context).scale(fontSize!));

  /// How much a line of it grows at the system's text size: a control of a set height grows by as much.
  double growth(BuildContext context) => (MediaQuery.textScalerOf(context).scale(fontSize!) - fontSize!) * (height ?? 1);

  /// Every digit as wide as the others: for a number that changes, or lines up in a column.
  TextStyle get tabular => copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// The type of the pages that are not on `context.t` yet, always a pointer's: it goes with the last of them (the guard in
/// test/core/design_tokens_test.dart counts them down).
abstract final class AppText {
  static final AppType _type = AppTypography.of(Density.pointer);
  static TextStyle get title => _type.title;
  static TextStyle get heading => _type.heading;
  static TextStyle get body => _type.body;
  static TextStyle get bodyStrong => _type.bodyStrong;
  static TextStyle get sidebar => _type.body;
  static TextStyle get sidebarStrong => _type.bodyStrong;
  static TextStyle get secondary => _type.label;
  static TextStyle get caption => _type.caption;
  static TextStyle mono(double size, [int weight = 600]) => TextStyle(
        fontFamily: 'Menlo',
        fontFamilyFallback: const ['SF Mono', 'Consolas', 'DejaVu Sans Mono', 'monospace'],
        fontSize: size,
        fontWeight: FontWeight.values[((weight ~/ 100) - 1).clamp(0, 8)],
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

/// The letter that stands for a site without an icon, in a mark of this [size].
TextStyle letterMark(double size, Color color) => fontStyle(size * 0.5, 600, color, 0, 1);

/// The number in the middle of the speed test's dial, in the size the dial has.
TextStyle dialNumber(double dial, Color color) => fontStyle(dial * 0.19, 600, color, dial * -0.004, 1.1);

/// The app's name on a phone's Home, as its logo writes it.
TextStyle wordmark(Color color) => fontStyle(22, 700, color);
