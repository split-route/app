import 'package:material_ui/material_ui.dart';

import 'platform.dart' show isMobile;

/// From here a page's content has room for a wider gutter, and for two charts side by side.
const double kWideContent = 840;

/// The widest a page's content gets: lists, forms and text, and the pages of cards (Home, Statistics, More).
const double kListMax = 860;
const double kDashboardMax = 1120;

/// The window's width class, from the whole window (not a page's content):
/// - compact (< 640): a phone. Bottom navigation, 16 px gutters, dialogs as bottom sheets.
/// - medium (640 to 880): a narrow window or a tablet. A sidebar of icons only.
/// - expanded (880 and up): the desktop layout with the full sidebar.
/// Pages that need to react to their own width (Home's columns) measure it with a `LayoutBuilder` instead.
enum SizeClass { compact, medium, expanded }

const double kCompactMax = 640;
const double kMediumMax = 880;

/// From this width of its content a page keeps its cards side by side; under it they go one to a row. The full sidebar leaves at least
/// 565, so that happens only once the sidebar is icons, and not at once then: the icons give the page more room.
const double kCardRowMin = 560;

/// What the person points with, apart from how wide the window is: a tablet is wide and still touched. It decides the type, how tall
/// controls are and how large what can be tapped is; the layout follows [SizeClass].
enum Density { pointer, touch }

Density densityOf(double width) => isMobile || width < kCompactMax ? Density.touch : Density.pointer;

/// Tells everything below it the [Density]: only a change of it rebuilds what uses it, where the window's size would at every step of a
/// resize.
class SprDensity extends InheritedWidget {
  const SprDensity({super.key, required this.density, required super.child});
  final Density density;

  @override
  bool updateShouldNotify(SprDensity old) => density != old.density;
}

/// The three heights of a control: in a tight row, in a row or a toolbar, and in a form or at the end of a dialog.
enum SprSize { small, medium, large }

/// How tall controls are, and the least side of what can be tapped.
class ControlSize {
  const ControlSize._(this.small, this.medium, this.large, this.hit, this.row);
  static const pointer = ControlSize._(28, 36, 40, 28, 48);
  static const touch = ControlSize._(36, 44, 48, 44, 56);

  final double small, medium, large;

  double of(SprSize size) => switch (size) { SprSize.small => small, SprSize.medium => medium, SprSize.large => large };

  /// The least side of what can be tapped.
  final double hit;

  /// The least height of a row in a list.
  final double row;
}

SizeClass sizeClassOf(double width) => width < kCompactMax ? SizeClass.compact : (width < kMediumMax ? SizeClass.medium : SizeClass.expanded);

/// What a widget needs to know about the screen it is on. Each getter reads `MediaQuery`, so a widget that uses one is rebuilt when
/// the window is resized, turned or its text direction changes.
extension ResponsiveContext on BuildContext {
  /// The window's size in logical pixels.
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  SizeClass get sizeClass => sizeClassOf(screenWidth);
  bool get isCompact => sizeClass == SizeClass.compact;
  bool get isMedium => sizeClass == SizeClass.medium;
  bool get isExpanded => sizeClass == SizeClass.expanded;

  Density get density => dependOnInheritedWidgetOfExactType<SprDensity>()?.density ?? densityOf(screenWidth);
  bool get isTouch => density == Density.touch;
  ControlSize get controls => isTouch ? ControlSize.touch : ControlSize.pointer;

  /// The system's text is so large that a row has no room for text and a button beside it: they go one under the other.
  bool get isLargeText => MediaQuery.textScalerOf(this).scale(10) > 14;

  bool get isLandscape => MediaQuery.orientationOf(this) == Orientation.landscape;

  /// Right-to-left text (Persian): what sits at the start goes right.
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
