import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/legacy.dart';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/platform.dart';
import 'state/prefs.dart';
import 'state/services.dart';
import 'store/database.dart';
import 'core/saved_window.dart';
import 'store/files.dart';
import 'link/daemon_link.dart' show androidSocketDir;
import 'link/service_installer.dart';
import 'store/repository.dart';
import 'store/secrets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // The window is a computer's: Android has the whole screen and no window to size, place or drag.
  if (isDesktop) await _showWindow(prefs);
  final support = await getApplicationSupportDirectory();
  androidSocketDir = support.path;
  // The engine is part of the app on Android: start it unless the VPN permission is still to be asked (Home asks, on a tap).
  if (isAndroid) await ServiceInstaller.startEngine(ask: false);
  final database = await AppDatabase.open();
  // The default route used to be one setting; it is now one per profile, so the old setting is copied into each profile, once.
  if (prefs.containsKey('finalAction')) {
    await Repository(database).setProfileDefaultForAll(prefs.getString('finalAction') ?? 'tunnel', prefs.getString('finalServer') ?? '');
    await prefs.remove('finalAction');
    await prefs.remove('finalServer');
    await prefs.remove('routingOn'); // routing has no off switch any more
  }
  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(database),
        listFilesProvider.overrideWithValue(
          ListFiles(Directory(p.join(support.path, 'lists'))),
        ),
        secretsProvider.overrideWithValue(
          Secrets(File(p.join(support.path, 'secrets.json'))),
        ),
        updatesDirProvider.overrideWithValue(
          Directory(p.join(support.path, 'Updates')),
        ),
      ],
      child: const SplitrouteApp(),
    ),
  );
}

Future<void> _showWindow(SharedPreferences prefs) async {
  await windowManager.ensureInitialized();
  final saved = SavedWindow.read(prefs);
  // The window is sized for a 13-inch screen (1440 x 900), like the macOS app: do not make the default bigger. The size and place
  // of the last run win over it.
  final options = WindowOptions(
    size: saved?.size ?? const Size(950, 640),
    // Down to an iPhone 16's width (393 pt) so the phone layout can be tried on the desktop; not its height (852), which
    // would not fit a laptop screen.
    minimumSize: const Size(393, 520),
    center: saved?.position == null,
    title: 'Split Route',
    // On macOS the title bar is hidden and the traffic lights sit over the sidebar. Windows and Linux keep their own for now.
    titleBarStyle: isMacOS
        ? TitleBarStyle.hidden
        : TitleBarStyle.normal,
  );
  await windowManager.waitUntilReadyToShow(options, () async {
    if (saved?.position case final at?) await windowManager.setPosition(at);
    await windowManager.show();
    await windowManager.focus();
  });

  windowManager.addListener(SavedWindow(prefs));
}
