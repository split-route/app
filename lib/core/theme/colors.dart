import 'package:material_ui/material_ui.dart';

export 'tokens.dart';

/// The palette (see DESIGN.md: one meaning per color). Solid tones, no blur or glass: structure comes from tone and hairlines.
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
    required this.onSuccess,
    required this.accent,
    required this.accentText,
    required this.accentFill,
    required this.accentFillHover,
    required this.dataDown,
    required this.dataUp,
    required this.routeDirect,
    required this.auto,
    required this.tagPink,
    required this.tagIndigo,
    required this.control,
    required this.controlOff,
    required this.header,
    required this.inset,
    required this.hover,
    required this.sidebar,
    required this.bar,
    required this.barPill,
    required this.onBarPill,
  });

  /// Behind everything (window).
  final Color ground;

  /// Where content sits (cards, rows, fields).
  final Color surface;
  final Color ink;

  /// Secondary text; at least 4.5:1 on the window, a surface and a control on either.
  final Color inkSecondary;
  final Color hairline;

  /// Errors and Block. Nothing else.
  final Color danger;

  /// Protected, passed.
  final Color success;

  /// Needs attention. Nothing else.
  final Color warning;
  final Color onSuccess;

  /// Icons, bars, focus, selection. Not text: [accentText].
  final Color accent;

  /// Links and other text in the accent.
  final Color accentText;

  /// A solid button, under [onAccent].
  final Color accentFill;
  final Color accentFillHover;

  /// Download, everywhere.
  final Color dataDown;

  /// Upload, everywhere.
  final Color dataUp;

  /// Traffic that goes past the VPN.
  final Color routeDirect;

  /// Auto select: its row, and the servers it uses.
  final Color auto;

  /// Tell one thing from another by its icon (a tool on More, proxy mode on Home), with [accent], [dataDown] and [dataUp]; no state.
  final Color tagPink;
  final Color tagIndigo;

  /// A small control on a surface (round buttons, skeleton bars).
  final Color control;

  /// The track of a switch that is off; at least 3:1 on a surface.
  final Color controlOff;

  /// A header row inside a panel.
  final Color header;

  /// A well inside a card (Home's server and address rows).
  final Color inset;

  /// A faint wash under the pointer.
  final Color hover;
  final Color sidebar;

  /// A phone's bottom bar, and its chosen page's pill.
  final Color bar;
  final Color barPill;
  final Color onBarPill;

  /// Traffic through the VPN, and traffic that is refused: what protection and Block look like.
  Color get routeProxy => success;
  Color get routeBlock => danger;

  /// On [accentFill], and the moving part of a switch.
  static const onAccent = Color(0xFFFFFFFF);

  /// Cloudflare's orange, for WARP's own mark and the packets that go through it.
  static const warp = Color(0xFFF38020);

  /// Over the page while a dialog is open.
  static const barrier = Color(0x73000000);

  /// Like Telegram's: a cool gray window, a floating sidebar panel one step lighter, white cards.
  static const light = AppColors(
    ground: Color(0xFFE9EBF0),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF14181F),
    inkSecondary: Color(0xFF576170),
    hairline: Color(0xFFDCE1E7),
    danger: Color(0xFFB92828),
    success: Color(0xFF176B35),
    warning: Color(0xFFA84A08),
    onSuccess: Color(0xFFFFFFFF),
    accent: Color(0xFF1F78C2),
    accentText: Color(0xFF1A66A8),
    accentFill: Color(0xFF1F78C2),
    accentFillHover: Color(0xFF1A66A8),
    dataDown: Color(0xFF0B6A84),
    dataUp: Color(0xFF6D3FD1),
    routeDirect: Color(0xFF1A66A8),
    auto: Color(0xFF8A5E05),
    tagPink: Color(0xFFA82A74),
    tagIndigo: Color(0xFF4A4FC4),
    control: Color(0x0F000000),
    controlOff: Color(0xFF7F8995),
    header: Color(0x08000000),
    inset: Color(0x0A000000),
    hover: Color(0x0A000000),
    sidebar: Color(0xFFF4F5F8),
    bar: Color(0xFFFFFFFF),
    barPill: Color(0xFFE9EBF0),
    onBarPill: Color(0xFF14181F),
  );

  /// A dark navy: the window is the deepest layer, the floating sidebar and the cards one step above it, and a card's wells darker again,
  /// so depth reads without borders doing all the work.
  static const dark = AppColors(
    ground: Color(0xFF0E1621),
    surface: Color(0xFF17212B),
    ink: Color(0xFFF5F7FA),
    inkSecondary: Color(0xFF93A4B6),
    hairline: Color(0xFF243242),
    danger: Color(0xFFFF7B72),
    success: Color(0xFF55D68B),
    warning: Color(0xFFF5BA3E),
    onSuccess: Color(0xFF07140D),
    accent: Color(0xFF3390EC),
    accentText: Color(0xFF5AAAF7),
    accentFill: Color(0xFF2476CF),
    accentFillHover: Color(0xFF1D65B5),
    dataDown: Color(0xFF4CC9E0),
    dataUp: Color(0xFFB794FF),
    routeDirect: Color(0xFF52A5F5),
    auto: Color(0xFFE9B949),
    tagPink: Color(0xFFF58AC6),
    tagIndigo: Color(0xFF939DFF),
    control: Color(0x1AFFFFFF),
    controlOff: Color(0xFF64758A),
    header: Color(0x0AFFFFFF),
    inset: Color(0x40000000),
    hover: Color(0x0DFFFFFF),
    sidebar: Color(0xFF17212B),
    bar: Color(0xFF1B2735),
    barPill: Color(0xFFFFFFFF),
    onBarPill: Color(0xFF1B2735),
  );

  @override
  AppColors copyWith() => this;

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
      onSuccess: l(onSuccess, other.onSuccess),
      accent: l(accent, other.accent),
      accentText: l(accentText, other.accentText),
      accentFill: l(accentFill, other.accentFill),
      accentFillHover: l(accentFillHover, other.accentFillHover),
      dataDown: l(dataDown, other.dataDown),
      dataUp: l(dataUp, other.dataUp),
      routeDirect: l(routeDirect, other.routeDirect),
      auto: l(auto, other.auto),
      tagPink: l(tagPink, other.tagPink),
      tagIndigo: l(tagIndigo, other.tagIndigo),
      control: l(control, other.control),
      controlOff: l(controlOff, other.controlOff),
      header: l(header, other.header),
      inset: l(inset, other.inset),
      hover: l(hover, other.hover),
      sidebar: l(sidebar, other.sidebar),
      bar: l(bar, other.bar),
      barPill: l(barPill, other.barPill),
      onBarPill: l(onBarPill, other.onBarPill),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
}
