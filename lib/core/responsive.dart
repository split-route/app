import 'package:material_ui/material_ui.dart';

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

  bool get isLandscape => MediaQuery.orientationOf(this) == Orientation.landscape;

  /// Right-to-left text (Persian): what sits at the start goes right.
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
