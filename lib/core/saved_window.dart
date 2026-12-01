import 'dart:async';
import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/legacy.dart';

/// Remembers the window's size and place between runs: written a moment after the last resize or move, read at start.
class SavedWindow with WindowListener {
  SavedWindow(this._prefs);
  final SharedPreferences _prefs;
  Timer? _later;

  static const _key = 'windowBounds';

  /// The last bounds, or null when there are none or they would not fit the screen now (a smaller screen than last time).
  static ({Size size, Offset? position})? read(SharedPreferences prefs, {Size? screen}) {
    final v = prefs.getString(_key)?.split(',').map(double.tryParse).toList();
    if (v == null || v.length != 4 || v.any((e) => e == null || !e.isFinite)) return null;
    final size = Size(v[2]!, v[3]!);
    if (size.width < 393 || size.height < 520) return null;
    final display = screen ?? _primary();
    if (display != null && (size.width > display.width || size.height > display.height)) return null;
    final at = Offset(v[0]!, v[1]!);
    // ponytail: only the primary screen is known here, so a window last seen on another screen comes back centered. The upgrade is
    // the screen list from the platform (screen_retriever) to keep any position that is still on a screen.
    final onScreen = display == null || (at.dx >= 0 && at.dy >= 0 && at.dx + 120 <= display.width && at.dy + 80 <= display.height);
    return (size: size, position: onScreen ? at : null);
  }

  static Size? _primary() {
    final d = PlatformDispatcher.instance.displays;
    return d.isEmpty ? null : d.first.size / d.first.devicePixelRatio;
  }

  void _save() {
    _later?.cancel();
    _later = Timer(const Duration(milliseconds: 400), () async {
      final r = await windowManager.getBounds();
      await _prefs.setString(_key, '${r.left},${r.top},${r.width},${r.height}');
    });
  }

  @override
  void onWindowResized() => _save();

  @override
  void onWindowMoved() => _save();
}
