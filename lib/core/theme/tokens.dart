import 'package:material_ui/material_ui.dart';

/// Radii by role: a field is not a row is not a panel. A corner inside another is that one less the padding between them.
abstract final class Radii {
  static const double control = 6;
  static const double row = 8;
  static const double panel = 12;
  static const double card = 18;
  static const double hero = 22;

  /// A capsule, whatever its height.
  static const double full = 999;
}

/// The steps between things. [hair] and [tight] only inside a component.
abstract final class Space {
  static const double hair = 2;
  static const double xs = 4;
  static const double tight = 6;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Lucide's one stroke, at the sizes it is drawn in.
abstract final class IconSize {
  static const double xs = 12;
  static const double s = 14;
  static const double m = 16;
  static const double l = 20;
  static const double xl = 24;
}

/// The square behind an icon: in a row or a card's header, and on a tool's card.
abstract final class TileSize {
  static const double row = 28;
  static const double card = 36;
}

/// How long things move: `easeOutCubic` coming, `easeInCubic` going. Flutter cuts the animations it runs once to a twentieth when the
/// system asks for less motion; one that repeats has to look at that itself.
abstract final class Motion {
  /// Hover, press, a switch.
  static const fast = Duration(milliseconds: 160);

  /// A size, a card's content, a page.
  static const medium = Duration(milliseconds: 240);

  /// A chart that appears.
  static const slow = Duration(milliseconds: 400);
}

/// The two shadows there are: under what floats over the page, and under a moving part of a control. A card has none.
abstract final class Shadows {
  static const floating = [BoxShadow(color: Color(0x47000000), blurRadius: 24, offset: Offset(0, 8))];
  static const bar = [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2))];
  static const thumb = [BoxShadow(color: Color(0x1F000000), blurRadius: 3, offset: Offset(0, 1))];
}

/// How strong a tone is behind or around something: no other opacity of a tone is used.
extension Tones on Color {
  /// A large area: an alert, the connected card.
  Color get tintSubtle => withValues(alpha: 0.10);

  /// A pill, an icon's tile.
  Color get tint => withValues(alpha: 0.14);

  /// The same under the pointer, or a press.
  Color get tintStrong => withValues(alpha: 0.22);

  /// A line around a tinted area.
  Color get outlineTone => withValues(alpha: 0.35);

  /// The tone with nothing of it seen: where a fade starts or ends.
  Color get clear => withValues(alpha: 0);
}
