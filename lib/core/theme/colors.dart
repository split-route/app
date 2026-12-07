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

  /// A light theme in Telegram's: a cool gray window, a floating sidebar panel one step lighter, white cards. The accent is Telegram's
  /// blue, a shade deeper so white text on it keeps its contrast (4.7:1), and the secondary text is a cool gray at 4.9:1 on white.
  static const light = AppColors(
    ground: Color(0xFFE9EBF0),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF14181F),
    inkSecondary: Color(0xFF67717F),
    hairline: Color(0xFFDCE1E7),
    danger: Color(0xFFC62F2F),
    success: Color(0xFF1B7A3D),
    warning: Color(0xFFC2570C),
    violet: Color(0xFF6D3FD1),
    coral: Color(0xFFB8432F),
    onSuccess: Color(0xFFFFFFFF),
    accent: Color(0xFF1F78C2),
    accentLight: Color(0xFF3A92DC),
    accentDeep: Color(0xFF1A66A8),
    control: Color(0x0F000000),
    header: Color(0x08000000),
    inset: Color(0x0A000000),
    hover: Color(0x0A000000),
    sidebar: Color(0xFFF4F5F8),
  );

  /// A dark navy, like Telegram's: the window is the deepest layer, the floating sidebar and the cards one step above it, and a
  /// card's wells darker again, so depth reads without borders doing all the work.
  static const dark = AppColors(
    ground: Color(0xFF0E1621),
    surface: Color(0xFF17212B),
    ink: Color(0xFFF5F7FA),
    inkSecondary: Color(0xFF7F91A4),
    hairline: Color(0xFF243242),
    danger: Color(0xFFFF7B72),
    success: Color(0xFF55D68B),
    warning: Color(0xFFF5BA3E),
    violet: Color(0xFFB794FF),
    coral: Color(0xFFFF8C78),
    onSuccess: Color(0xFF07140D),
    accent: Color(0xFF3390EC),
    accentLight: Color(0xFF52A5F5),
    accentDeep: Color(0xFF2271C9),
    control: Color(0x1AFFFFFF),
    header: Color(0x0AFFFFFF),
    inset: Color(0x40000000),
    hover: Color(0x0DFFFFFF),
    sidebar: Color(0xFF17212B),
  );

  /// The tile behind a page's icon in the sidebar.
  static const tileHome = Color(0xFF2F7BF0);
  static const tileServers = Color(0xFF2FB85A);
  static const tileRouting = Color(0xFF9B4FD8);
  static const tileStats = Color(0xFF1FB5A8);
  static const tileGeneral = Color(0xFF7C7C84);
  static const tileAdvanced = Color(0xFF5B5FC7);
  static const tileAbout = Color(0xFF1F9FD8);
  static const tileTools = Color(0xFFE8892B);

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
