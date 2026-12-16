import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/app_window.dart';
import 'core/platform.dart';
import 'features/upgrade/upgrade_page.dart';
import 'link/daemon_link.dart' show androidSocketDir;
import 'link/service_installer.dart';
import 'state/android_notification.dart';
import 'state/app_state.dart';
import 'state/automation.dart';
import 'state/native_events.dart';
import 'state/prefs.dart';
import 'state/services.dart';
import 'state/updates.dart';
import 'store/app_upgrader.dart';
import 'store/database.dart';
import 'store/files.dart';
import 'store/repository.dart';
import 'store/secrets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // The window is a computer's: Android has the whole screen and no window to size, place or drag.
  if (isDesktop) AppWindow.open(prefs, hideTitleBar: isMacOS);
  final support = await getApplicationSupportDirectory();
  androidSocketDir = support.path;
  // The core is part of the app on Android. Opening the app only starts its control API (servers can be added and tested): the VPN starts
  // when the person taps Connect, which is also when the system's VPN permission is asked, the first time. A connection that was never
  // ended by the person but is not running now (the phone was restarted, the system ended the app, another VPN took over) is off: it
  // must not start by itself and take the VPN from another app.
  if (isAndroid) {
    if (!await ServiceInstaller.vpnActive()) await prefs.setBool(D.vpnOn.name, false);
    await ServiceInstaller.startCore(ask: false, apiOnly: true);
  }
  final secrets = await Secrets.secure(File(p.join(support.path, 'secrets.json')));
  final dbFile = File(p.join(support.path, 'splitroute.db'));
  final upgrader = AppUpgrader(prefs: prefs, secrets: secrets, openDatabase: () => AppDatabase.open(dbFile));

  Future<void> start(AppDatabase database) => _startApp(prefs: prefs, support: support, secrets: secrets, database: database);

  // Bringing the data up to this version is usually a matter of milliseconds: the upgrade page shows only when it is not, so a normal
  // start never flashes it.
  final first = upgrader.run();
  final quick = await Future.any([
    first.then((_) => true, onError: (_) => false),
    Future<bool>.delayed(const Duration(milliseconds: 400), () => false),
  ]);
  if (quick) return start(await first);
  late AppDatabase database;
  Future<void> attempt(Future<AppDatabase> run) async => database = await run;
  // The window's close button does nothing while an upgrade runs (one cut short is safe, but the person was asked to wait); after a
  // failure it works again, so an upgrade that fails every time never leaves a window that can not be closed.
  AppWindow.preventClose = true;
  runApp(
    UpgradeApp(
      prefs: prefs,
      first: attempt(first),
      retry: () => attempt(upgrader.run()),
      onRunningChanged: (running) => AppWindow.preventClose = running,
      onDone: () {
        AppWindow.preventClose = false;
        unawaited(start(database));
      },
    ),
  );
}

/// Builds the app's state on the [database] the upgrade left open, starts what runs for as long as the app does, and shows the app.
Future<void> _startApp({
  required SharedPreferences prefs,
  required Directory support,
  required Secrets secrets,
  required AppDatabase database,
}) async {
  try {
    await Repository(database, secrets).dropOrphanSecrets();
  } catch (e) {
    debugPrint('dropping the secrets of removed servers: $e'); // tried again at the next start
  }
  final container = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(database),
      listFilesProvider.overrideWithValue(ListFiles(Directory(p.join(support.path, 'lists')))),
      secretsProvider.overrideWithValue(secrets),
      updatesDirProvider.overrideWithValue(Directory(p.join(support.path, 'Updates'))),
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
  runApp(UncontrolledProviderScope(container: container, child: const SplitrouteApp()));
}
