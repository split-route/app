import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/legacy.dart';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'state/prefs.dart';
import 'state/services.dart';
import 'store/database.dart';
import 'store/files.dart';
import 'store/secrets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  // The window is sized for a 13-inch screen (1440 x 900), like the macOS app: do not make the default bigger.
  final options = WindowOptions(
    size: const Size(950, 640),
    // Down to an iPhone 16's width (393 pt) so the phone layout can be tried on the desktop; not its height (852), which
    // would not fit a laptop screen.
    minimumSize: const Size(393, 520),
    center: true,
    title: 'Split Route',
    // On macOS the title bar is hidden and the traffic lights sit over the sidebar. Windows and Linux keep their own for now.
    titleBarStyle: Platform.isMacOS ? TitleBarStyle.hidden : TitleBarStyle.normal,
  );
  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  final prefs = await SharedPreferences.getInstance();
  final support = await getApplicationSupportDirectory();
  final database = await AppDatabase.open();
  runApp(ProviderScope(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(database),
      listFilesProvider.overrideWithValue(ListFiles(Directory(p.join(support.path, 'lists')))),
      secretsProvider.overrideWithValue(Secrets(File(p.join(support.path, 'secrets.json')))),
    ],
    child: const SplitrouteApp(),
  ));
}
