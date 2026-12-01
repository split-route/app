import 'package:material_ui/material_ui.dart';

/// The palette of the macOS app (`Design/Tokens.swift`), kept so both apps read the same.
/// Solid tones, no blur or glass: structure comes from tone and hairlines.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ground,
    required this.surface,
    required this.ink,
    required this.inkSecondary,
    required this.hairline,
    required this.danger,
    required this.success,
    required this.warning,
    required this.violet,
    required this.coral,
    required this.onSuccess,
    required this.accent,
    required this.accentLight,
    required this.accentDeep,
    required this.control,
    required this.header,
    required this.inset,
    required this.hover,
    required this.sidebar,
  });

  /// Behind everything (window).
  final Color ground;

  /// Where content sits (cards, rows, fields).
  final Color surface;
  final Color ink;

  /// Secondary text; at least 4.5:1 on both surfaces.
  final Color inkSecondary;
  final Color hairline;

  /// Errors and Block; never a server.
  final Color danger;
  final Color success;
  final Color warning;

  /// Home's Routing card.
  final Color violet;

  /// Home's Auto Select card.
  final Color coral;
  final Color onSuccess;
  final Color accent;
  final Color accentLight;
  final Color accentDeep;

  /// A small control on a surface (round buttons, skeleton bars).
  final Color control;

  /// A header row inside a panel.
  final Color header;

  /// A well inside a card (Home's server and address rows).
  final Color inset;

  /// A faint wash under the pointer.
  final Color hover;
  final Color sidebar;

  static const light = AppColors(
    ground: Color(0xFFEDF0F3),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF16202E),
    inkSecondary: Color(0xFF566173),
    hairline: Color(0xFFD5DAE1),
    danger: Color(0xFFC62F2F),
    success: Color(0xFF1B7A3D),
    warning: Color(0xFF8F5600),
    violet: Color(0xFF6D3FD1),
    coral: Color(0xFFB8432F),
    onSuccess: Color(0xFFFFFFFF),
    accent: Color(0xFF2F6BF0),
    accentLight: Color(0xFF4C8DF6),
    accentDeep: Color(0xFF1B4FD0),
    control: Color(0x13000000),
    header: Color(0x0A000000),
    inset: Color(0x0A000000),
    hover: Color(0x0A000000),
    sidebar: Color(0xFFE4E8EC),
  );

  /// A graphite with a trace of blue, close to macOS's own dark windows: the window is the darkest layer, the sidebar one step above
  /// it, cards another, and a card's wells darker again, so depth reads without borders doing all the work.
  static const dark = AppColors(
    ground: Color(0xFF141416),
    surface: Color(0xFF1E1F23),
    ink: Color(0xFFF3F4F7),
    inkSecondary: Color(0xFF9C9FAB),
    hairline: Color(0xFF2C2E35),
    danger: Color(0xFFFF7B72),
    success: Color(0xFF55D68B),
    warning: Color(0xFFF5BA3E),
    violet: Color(0xFFB794FF),
    coral: Color(0xFFFF8C78),
    onSuccess: Color(0xFF07140D),
    accent: Color(0xFF3D82F7),
    accentLight: Color(0xFF5496FA),
    accentDeep: Color(0xFF2257DB),
    control: Color(0x1AFFFFFF),
    header: Color(0x0AFFFFFF),
    inset: Color(0x40000000),
    hover: Color(0x0DFFFFFF),
    sidebar: Color(0xFF191A1D),
  );

  /// The tile behind a page's icon in the sidebar.
  static const tileHome = Color(0xFF2F7BF0);
  static const tileServers = Color(0xFF2FB85A);
  static const tileRouting = Color(0xFF9B4FD8);
  static const tileStats = Color(0xFF1FB5A8);
  static const tileGeneral = Color(0xFF7C7C84);
  static const tileAdvanced = Color(0xFF5B5FC7);
  static const tileAbout = Color(0xFF1F9FD8);

  @override
  AppColors copyWith({
    Color? ground,
    Color? surface,
    Color? ink,
    Color? inkSecondary,
    Color? hairline,
    Color? danger,
    Color? success,
    Color? warning,
    Color? violet,
    Color? coral,
    Color? onSuccess,
    Color? accent,
    Color? accentLight,
    Color? accentDeep,
    Color? control,
    Color? header,
    Color? inset,
    Color? hover,
    Color? sidebar,
  }) =>
      AppColors(
        ground: ground ?? this.ground,
        surface: surface ?? this.surface,
        ink: ink ?? this.ink,
        inkSecondary: inkSecondary ?? this.inkSecondary,
        hairline: hairline ?? this.hairline,
        danger: danger ?? this.danger,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        violet: violet ?? this.violet,
        coral: coral ?? this.coral,
        onSuccess: onSuccess ?? this.onSuccess,
        accent: accent ?? this.accent,
        accentLight: accentLight ?? this.accentLight,
        accentDeep: accentDeep ?? this.accentDeep,
        control: control ?? this.control,
        header: header ?? this.header,
        inset: inset ?? this.inset,
        hover: hover ?? this.hover,
        sidebar: sidebar ?? this.sidebar,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      ground: l(ground, other.ground),
      surface: l(surface, other.surface),
      ink: l(ink, other.ink),
      inkSecondary: l(inkSecondary, other.inkSecondary),
      hairline: l(hairline, other.hairline),
      danger: l(danger, other.danger),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      violet: l(violet, other.violet),
      coral: l(coral, other.coral),
      onSuccess: l(onSuccess, other.onSuccess),
      accent: l(accent, other.accent),
      accentLight: l(accentLight, other.accentLight),
      accentDeep: l(accentDeep, other.accentDeep),
      control: l(control, other.control),
      header: l(header, other.header),
      inset: l(inset, other.inset),
      hover: l(hover, other.hover),
      sidebar: l(sidebar, other.sidebar),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
}

/// Radii by role: a field is not a row is not a panel.
abstract final class Radii {
  static const double control = 6;
  static const double row = 8;
  static const double panel = 12;
  static const double card = 18;
  static const double hero = 22;
}

abstract final class Space {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
}
