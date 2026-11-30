import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart' show DragToMoveArea;

/// Lets a desktop window be dragged by this area. The only place that imports `window_manager`, so a mobile build
/// swaps this one file (it is a plain pass-through there).
class DragArea extends StatelessWidget {
  const DragArea({super.key, required this.child});
  final Widget child;

  static bool get _desktop => Platform.isMacOS || Platform.isWindows || Platform.isLinux;

  @override
  Widget build(BuildContext context) => _desktop ? DragToMoveArea(child: child) : child;
}
