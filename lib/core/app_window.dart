import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:nativeapi/nativeapi.dart' show DisplayManager;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import 'responsive.dart' show kCompactMax;

/// The app's desktop window, through window_manager's native API (nativeapi). Only `main` and the title bar's drag zone touch it.
/// The smallest window: as narrow as the icon sidebar goes (the phone layout is for phones), and short enough for a laptop screen.
const kMinWindowSize = Size(kCompactMax, 520);

abstract final class AppWindow {
  static Window? _window;
  static ListenerId? _listener;
  static bool _preventClose = false;
  static Timer? _saveLater;

  /// The app's window, or null where there is none to reach (Android, tests, a native library that did not load). The current window
  /// first; else any window of the app, as Windows reports only the active one as current and the window is not shown yet at start.
  static Window? get current {
    if (_window case final w?) return w;
    try {
      return _window = WindowManager.instance.getCurrent() ?? WindowManager.instance.getAll().firstOrNull;
    } catch (e) {
      debugPrint('window: $e');
      return null;
    }
  }

  /// Sizes, places and shows the window at start: the last run's bounds ([SavedWindow]) or the default, centered. Then keeps the
  /// bounds as the person changes them.
  /// [show] false leaves it out of sight (an update with the app closed).
  static void open(SharedPreferences prefs, {required bool hideTitleBar, bool show = true, bool retry = true}) {
    final w = current;
    if (w == null) {
      // The native window may not be reachable before the first frame: without this the saved bounds were never applied, and no
      // change was ever saved.
      if (retry) {
        WidgetsBinding.instance.addPostFrameCallback((_) => open(prefs, hideTitleBar: hideTitleBar, show: show, retry: false));
      }
      return;
    }
    final saved = SavedWindow.read(prefs, screens: SavedWindow.screens());
    // On macOS the title bar is hidden and the traffic lights sit over the sidebar. Windows and Linux keep their own for now.
    w.titleBarStyle = hideTitleBar ? TitleBarStyle.hidden : TitleBarStyle.normal;
    w.isWindowControlButtonsVisible = true;
    w.title = 'Split Route';
    w.minimumSize = kMinWindowSize.toNative();
    // Sized for a 13-inch screen (1440 x 900), like the macOS app: do not make the default bigger. The last run's bounds win over it.
    w.setSize((saved?.size ?? const Size(950, 640)).toNative(), false);
    if (saved?.position case final at?) {
      w.position = at.toNative();
    } else {
      w.center();
    }
    if (show) {
      w.show();
      w.focus();
    }
    _listen(w, SavedWindow(prefs));
  }

  /// While true the window's close button does nothing (the upgrade page). Quitting the app still works.
  static set preventClose(bool on) => _preventClose = on;

  static void _listen(Window w, SavedWindow saved) {
    if (_listener != null) return;
    _listener = w.addListener((e) {
      switch (e) {
        case WindowCloseRequestedEvent(:final request) when _preventClose:
          request.cancel();
        case WindowResizedEvent() || WindowMovedEvent():
          // A moment after the last change: a drag reports every step.
          _saveLater?.cancel();
          _saveLater = Timer(const Duration(milliseconds: 400), () => unawaited(saved.write(w.bounds.toRect())));
        default:
          break;
      }
    });
  }
}

/// Remembers the window's size and place between runs.
class SavedWindow {
  SavedWindow(this._prefs);
  final SharedPreferences _prefs;

  static const _key = 'windowBounds';

  Future<void> write(Rect r) => _prefs.setString(_key, '${r.left},${r.top},${r.width},${r.height}');

  /// The last bounds, or null when there are none or the size no longer fits. [screens] are the screens' usable areas (the menu bar
  /// and Dock left out) in the window's coordinates, the main one first; empty when unknown, and then the bounds are taken as they are.
  /// The place is kept when it is still on one of them (a second screen too), else the window comes back centered on the main one.
  static ({Size size, Offset? position})? read(SharedPreferences prefs, {List<Rect> screens = const []}) {
    final v = prefs.getString(_key)?.split(',').map(double.tryParse).toList();
    if (v == null || v.length != 4 || v.any((e) => e == null || !e.isFinite)) return null;
    final bounds = Rect.fromLTWH(v[0]!, v[1]!, v[2]!, v[3]!);
    if (bounds.width < kMinWindowSize.width || bounds.height < kMinWindowSize.height) return null;
    if (screens.isEmpty) return (size: bounds.size, position: bounds.topLeft);
    // On a screen: enough of the top strip, where the window is dragged from, is on it to grab.
    final strip = Rect.fromLTWH(bounds.left, bounds.top, bounds.width, 40);
    final home = screens.where((s) {
      final o = s.intersect(strip);
      return o.width >= 120 && o.height >= 20;
    }).firstOrNull;
    final fits = home ?? screens.first;
    if (bounds.width > fits.width || bounds.height > fits.height) return null;
    return (size: bounds.size, position: home == null ? null : bounds.topLeft);
  }

  /// Every screen's usable area, the main one first; empty where the native library cannot say.
  static List<Rect> screens() {
    try {
      final all = DisplayManager.instance.getAll();
      all.sort((a, b) => (b.isPrimary ? 1 : 0) - (a.isPrimary ? 1 : 0));
      return [for (final d in all) d.workArea.toRect()];
    } catch (e) {
      debugPrint('window: screens: $e');
      return const [];
    }
  }
}
