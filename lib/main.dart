import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'control/server.dart';
import 'core/app_log.dart';
import 'core/app_window.dart';
import 'core/licenses.dart';
import 'core/platform.dart';
import 'features/upgrade/upgrade_page.dart';
import 'link/daemon_link.dart' show androidSocketDir;
import 'link/service_installer.dart';
import 'state/android_notification.dart';
import 'state/app_state.dart';
import 'state/auto_connect.dart';
import 'state/automation.dart';
import 'state/background.dart';
import 'state/backup.dart';
import 'state/commands.dart';
import 'state/home_widget.dart';
import 'state/leak_test.dart' show leakHistoryProvider;
import 'state/leak_watch.dart' show leakWatchProvider;
import 'state/native_events.dart';
import 'state/pause.dart';
import 'state/prefs.dart';
import 'state/risk_watch.dart' show riskWatchProvider;
import 'state/server_down.dart';
import 'state/services.dart';
import 'state/site_icons.dart' show siteIconsDirProvider;
import 'state/speed_test.dart' show speedHistoryProvider;
import 'state/threats.dart';
import 'state/updates.dart';
import 'state/warp.dart' show warpRepairProvider, warpTitleProvider;
import 'store/app_upgrader.dart';
import 'store/backup.dart' show restorePending;
import 'store/database.dart';
import 'store/files.dart';
import 'store/repository.dart';
import 'store/secrets.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLog.instance.install();
  registerLicenses();
  final prefs = await SharedPreferences.getInstance();
  // The confirmations are no longer settings: what an earlier version saved for them goes.
  for (final k in const [
    'askOnStop',
    'confirmDisconnect',
    'confirmKillSwitch',
    'confirmProfile',
    'quitAction',
  ]) {
    if (prefs.containsKey(k)) await prefs.remove(k);
  }
  // Started by the system to update the subscriptions, with the app closed (see AutomationNotifier.update).
  final background = isAndroid
      ? await const MethodChannel('splitroute/core')
                .invokeMethod<bool>('background') ??
            false
      : args.contains('--background');
  // The window is a computer's: Android has the whole screen and no window to size, place or drag.
  // Started by the command line, or by an agent's (cli/main.go): the app as always, but with its window closed until it is needed.
  final hidden = isMacOS && args.contains('--hidden');
  if (isDesktop) {
    AppWindow.open(prefs, hideTitleBar: isMacOS, show: !background && !hidden);
  }
  final support = await getApplicationSupportDirectory();
  androidSocketDir = support.path;
  // The core is part of the app on Android. Opening the app only starts its control API (servers can be added and tested): the VPN starts
  // when the person taps Connect, which is also when the system's VPN permission is asked, the first time. A connection that was never
  // ended by the person but is not running now (the phone was restarted, the system ended the app, another VPN took over) is off: it
  // must not start by itself and take the VPN from another app (auto-connect starts it only when no other app has it).
  if (isAndroid) {
    if (!await ServiceInstaller.vpnActive()) {
      // Not ended by the person: auto-connect, which they did ask for, may bring it back on this same network.
      if (prefs.getBool(D.vpnOn.name) ?? false) {
        await prefs.remove(D.autoNetwork.name);
      }
      await prefs.setBool(D.vpnOn.name, false);
    }
    await ServiceInstaller.startCore(ask: false, apiOnly: true);
  }
  final secrets = await Secrets.secure(
    File(p.join(support.path, 'secrets.json')),
  );
  final dbFile = File(p.join(support.path, 'splitroute.db'));
  final upgrader = AppUpgrader(
    prefs: prefs,
    secrets: secrets,
    openDatabase: () => AppDatabase.open(dbFile),
  );

  // One that was cut short, by a crash or the power, is done again from its start.
  Future<void> restore() async {
    try {
      await restorePending(
        support: support,
        database: dbFile,
        secrets: secrets,
        prefs: prefs,
      );
    } catch (e) {
      debugPrint('restoring a backup, tried again at the next start: $e');
    }
  }

  await restore();
  await _boot(
    prefs: prefs,
    support: support,
    secrets: secrets,
    upgrader: upgrader,
    background: background,
    restore: restore,
  );
}

/// Brings the data up to this version and starts the app on it; again after a restore.
Future<void> _boot({
  required SharedPreferences prefs,
  required Directory support,
  required Secrets secrets,
  required AppUpgrader upgrader,
  required bool background,
  required Future<void> Function() restore,
}) async {
  Future<void> start(AppDatabase database) => _startApp(
    prefs: prefs,
    support: support,
    secrets: secrets,
    database: database,
    background: background,
    startOver: () async {
      await restore();
      await _boot(
        prefs: prefs,
        support: support,
        secrets: secrets,
        upgrader: upgrader,
        background: false,
        restore: restore,
      );
    },
  );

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
  required bool background,
  required Future<void> Function() startOver,
}) async {
  try {
    await Repository(database, secrets).dropOrphanSecrets();
  } catch (e) {
    debugPrint(
      'dropping the secrets of removed servers: $e',
    ); // tried again at the next start
  }
  late final ProviderContainer container;
  AppLifecycleListener? shown;
  container = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(database),
      listFilesProvider.overrideWithValue(
        ListFiles(Directory(p.join(support.path, 'lists'))),
      ),
      secretsProvider.overrideWithValue(secrets),
      supportDirProvider.overrideWithValue(support),
      startOverProvider.overrideWithValue(() async {
        // The pages go first: they read what is closed next.
        runApp(const SizedBox.shrink());
        await WidgetsBinding.instance.endOfFrame;
        shown?.dispose();
        container.dispose();
        await database.close();
        await startOver();
      }),
      backgroundProvider.overrideWith(() => BackgroundNotifier(background)),
      updatesDirProvider.overrideWithValue(
        Directory(p.join(support.path, 'Updates')),
      ),
      siteIconsDirProvider.overrideWithValue(
        Directory(p.join(support.path, 'site_icons')),
      ),
    ],
  );
  // What runs for as long as the app does: the service sync, the traffic log, the latency card, the automatic updates, the app's update
  // check and Android's notification and tile. Held here, not by a widget: on Android the Quick Settings tile runs this with no screen.
  container.listen(syncProvider, (_, _) {});
  container.listen(trafficLogProvider, (_, _) {});
  container.listen(latencyProvider, (_, _) {});
  container.listen(automationProvider, (_, _) {});
  container.listen(autoConnectProvider, (_, _) {});
  container.listen(pauseProvider, (_, _) {});
  container.listen(nativeEventsProvider, (_, _) {});
  container.listen(commandsProvider, (_, _) {});
  container.listen(androidNotificationProvider, (_, _) {});
  container.listen(homeWidgetProvider, (_, _) {});
  container.listen(serverDownProvider, (_, _) {});
  container.listen(leakWatchProvider, (_, _) {});
  container.listen(riskWatchProvider, (_, _) {});
  container.listen(threatWatchProvider, (_, _) {});
  container.listen(warpRepairProvider, (_, _) {});
  container.listen(warpTitleProvider, (_, _) {});
  if (controlSupported) container.listen(controlServerProvider, (_, _) {});
  // The app's own updates wait until it is opened.
  if (!background) {
    container.listen(updateProvider, (_, _) {});
  } else {
    shown = AppLifecycleListener(
      onResume: container.read(backgroundProvider.notifier).shown,
    );
    container.listen(backgroundProvider, (_, on) {
      if (!on) container.listen(updateProvider, (_, _) {});
    });
    // On Android the job asks for it itself.
    if (!isAndroid) {
      unawaited(container.read(automationProvider.notifier).update());
    }
  }
  // Read now, so the last results are there when their page opens.
  container.listen(speedHistoryProvider, (_, _) {});
  container.listen(leakHistoryProvider, (_, _) {});
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SplitrouteApp(),
    ),
  );
}
