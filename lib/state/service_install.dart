import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart' show isAndroid, isMacOS;
import '../domain/sync.dart';
import '../link/daemon_link.dart';
import '../models/models.dart' show Phase;
import 'background.dart';
import 'connection.dart';
import 'prefs.dart';
import 'services.dart';

enum ServiceStep { install, start, connect, done }

/// The system service being installed, or replaced by the program this app ships.
class ServiceInstall {
  const ServiceInstall({required this.updating, required this.connects, this.blocks = false, this.step = ServiceStep.install, this.error});

  /// One was there before.
  final bool updating;

  /// The VPN is on, so it comes back at the end.
  final bool connects;

  /// Connected as it starts: the new program's installer blocks what would leave outside the tunnel until it is back (macOS only).
  final bool blocks;
  final ServiceStep step;

  /// Why it stopped: `missing`, `no_answer`, or the system's own words.
  final String? error;

  bool get running => error == null;

  ServiceInstall at(ServiceStep step, {String? error}) => ServiceInstall(updating: updating, connects: connects, blocks: blocks, step: step, error: error);
}

/// Installs the service and follows it until it answers and the VPN is back. Null while nothing is installed.
class ServiceInstallNotifier extends Notifier<ServiceInstall?> {
  /// How often the service is asked how it is: much more often than the usual poll, for the VPN is down in the meantime.
  static const _pace = Duration(milliseconds: 150);

  @override
  ServiceInstall? build() {
    listenSelf((was, s) {
      final running = s?.running ?? false;
      if (running != (was?.running ?? false)) ref.read(serviceReplacedProvider.notifier).set(running);
    });
    return null;
  }

  var _tried = false;

  /// The update an app of a new version starts by itself, once a run of the app: with the password refused, or a failure closed, the app
  /// goes on with the service that is there, and the next start tries again.
  Future<void> updateOnce() async {
    if (_tried) return;
    _tried = true;
    // Called from a listener, while providers are being refreshed: the connection, which this changes, may be one of them.
    await Future<void>.delayed(Duration.zero);
    if (ref.mounted) await run();
  }

  Future<void> run() async {
    final installer = ref.read(installerProvider);
    // Android's core is part of the app: this only asks for the VPN permission.
    if (isAndroid) {
      await installer.install();
      return;
    }
    if (state?.running ?? false) return;
    final before = ref.read(syncProvider).status?.bootId;
    var now = state = ServiceInstall(updating: before != null, connects: ref.read(prefsProvider).get(D.vpnOn), blocks: isMacOS && !ref.read(prefsProvider).get(D.proxyMode) && ref.read(connectionProvider).phase == Phase.on);
    void to(ServiceStep step, {String? error}) => state = now = now.at(step, error: error);
    final sync = ref.read(syncProvider.notifier).sync;
    Future<void> ask() async {
      await sync.poll();
      await Future<void>.delayed(_pace);
    }

    String? why;
    var ended = false;
    unawaited(installer.install().then((w) => why = w, onError: (Object e) => why = '$e').whenComplete(() => ended = true));
    while (!ended) {
      await ask();
      if (!ref.mounted) return;
      // The old one stopped: the password was given and the new program is in place.
      if (now.updating && now.step == ServiceStep.install && sync.state.link == LinkState.down) to(ServiceStep.start);
    }
    if (why == 'canceled') return state = null;
    if (why case final w?) return to(now.step, error: w);

    to(ServiceStep.start);
    bool answers(SyncState s) => s.link == LinkState.up && s.status?.bootId != before;
    if (!await _until(() => answers(sync.state), const Duration(seconds: 20), ask)) {
      if (ref.mounted) to(ServiceStep.start, error: 'no_answer');
      return;
    }
    if (now.connects) {
      to(ServiceStep.connect);
      // A server that doesn't answer is no fault of the install: Home shows it.
      await _until(() => ref.read(connectionProvider).phase != Phase.connecting, const Duration(seconds: 15), ask);
      if (!ref.mounted) return;
    }
    to(ServiceStep.done);
    await Future<void>.delayed(const Duration(milliseconds: 1100)); // long enough to be read
    if (ref.mounted && state?.step == ServiceStep.done) state = null;
  }

  Future<bool> _until(bool Function() ready, Duration limit, Future<void> Function() ask) async {
    for (final clock = Stopwatch()..start(); clock.elapsed < limit;) {
      if (!ref.mounted) return false;
      if (ready()) return true;
      await ask();
    }
    return ref.mounted && ready();
  }

  /// Closes the page after a failure.
  void dismiss() {
    if (!(state?.running ?? true)) state = null;
  }
}

final serviceInstallProvider = NotifierProvider<ServiceInstallNotifier, ServiceInstall?>(ServiceInstallNotifier.new);

/// The version of the service program this app ships; null when it can't say.
final shippedServiceProvider = FutureProvider<String?>((ref) => ref.watch(installerProvider).version());

/// Whether the service that runs is not the one this app ships, or is too old for it.
final serviceOutdatedProvider = Provider<bool>((ref) {
  if (isAndroid) return false;
  final (link, version) = ref.watch(syncProvider.select((s) => (s.link, s.status?.version)));
  if (link == LinkState.tooOld) return true;
  final shipped = ref.watch(shippedServiceProvider).value;
  return link == LinkState.up && shipped != null && shipped != version;
});

/// Whether the service has to be updated now: this version of the app came with another one, and there is someone at the screen to give
/// the password.
final serviceUpdateDueProvider = Provider<bool>((ref) =>
    ref.watch(serviceOutdatedProvider) && ref.watch(shippedServiceProvider).value != null && !ref.watch(backgroundProvider));
