import 'package:material_ui/material_ui.dart';

/// The window's width class, from the whole window (not a page's content):
/// - compact (< 640): a phone. Bottom navigation, 16 px gutters, dialogs as bottom sheets.
/// - medium (640 to 880): a narrow window or a tablet. A sidebar of icons only.
/// - expanded (880 and up): the desktop layout with the full sidebar.
/// Pages that need to react to their own width (Home's columns) measure it with a `LayoutBuilder` instead.
enum SizeClass { compact, medium, expanded }

const double kCompactMax = 640;
const double kMediumMax = 880;

SizeClass sizeClassOf(double width) => width < kCompactMax ? SizeClass.compact : (width < kMediumMax ? SizeClass.medium : SizeClass.expanded);

extension ResponsiveContext on BuildContext {
  SizeClass get sizeClass => sizeClassOf(MediaQuery.sizeOf(this).width);
  bool get isCompact => sizeClass == SizeClass.compact;
}
