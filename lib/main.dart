import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/legacy.dart';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/platform.dart';
import 'state/android_notification.dart';
import 'state/app_state.dart';
import 'state/automation.dart';
import 'state/native_events.dart';
import 'state/prefs.dart';
import 'state/updates.dart';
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
  // The core is part of the app on Android. Opening the app only starts its control API (servers can be added and tested): the VPN starts
  // when the person taps Connect, which is also when the system's VPN permission is asked, the first time. A connection that was never
  // ended by the person but is not running now (the phone was restarted, the system ended the app, another VPN took over) is off: it
  // must not start by itself and take the VPN from another app.
  if (isAndroid) {
    if (!await ServiceInstaller.vpnActive())
      await prefs.setBool(D.vpnOn.name, false);
    await ServiceInstaller.startCore(ask: false, apiOnly: true);
  }
  final database = await AppDatabase.open();
  // Settings that no longer exist: the old default route and routing's off switch.
  if (prefs.containsKey('finalAction')) {
    await prefs.remove('finalAction');
    await prefs.remove('finalServer');
    await prefs.remove('routingOn'); // routing has no off switch any more
  }
  final secretsFile = File(p.join(support.path, 'secrets.json'));
  final secrets = await Secrets.secure(secretsFile);
  try {
    await Repository(database, secrets).secureCredentials();
  } catch (e) {
    debugPrint('moving credentials to the secure store: $e'); // tried again at the next start
  }
  final container = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(database),
      listFilesProvider.overrideWithValue(
        ListFiles(Directory(p.join(support.path, 'lists'))),
      ),
      secretsProvider.overrideWithValue(secrets),
      updatesDirProvider.overrideWithValue(
        Directory(p.join(support.path, 'Updates')),
      ),
    ],
  );
  // What runs for as long as the app does: the service sync, the traffic log, the latency card, the automatic updates, the app's update
  // check and Android's notification and tile. Held here, not by a widget: on Android the Quick Settings tile runs this with no screen.
  container.listen(syncProvider, (_, _) {});
  container.listen(trafficLogProvider, (_, _) {});
  container.listen(latencyProvider, (_, _) {});
  container.listen(automationProvider, (_, _) {});
  container.listen(nativeEventsProvider, (_, _) {});
  container.listen(androidNotificationProvider, (_, _) {});
  container.listen(updateProvider, (_, _) {});
  runApp(
    UncontrolledProviderScope(
      container: container,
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
    titleBarStyle: isMacOS ? TitleBarStyle.hidden : TitleBarStyle.normal,
  );
  await windowManager.waitUntilReadyToShow(options, () async {
    if (saved?.position case final at?) await windowManager.setPosition(at);
    await windowManager.show();
    await windowManager.focus();
  });

  windowManager.addListener(SavedWindow(prefs));
}
