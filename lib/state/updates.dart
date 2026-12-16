import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_version.dart';
import '../core/platform.dart';
import '../domain/updates.dart';
import '../net/http.dart';
import 'prefs.dart';
import 'services.dart';

class UpdateState {
  const UpdateState({
    this.info,
    this.checking = false,
    this.checked = false,
    this.failure,
    this.staged = false,
    this.downloading = false,
    this.progress,
    this.installing = false,
  });

  /// The newer release, once one is found.
  final UpdateInfo? info;
  final bool checking;

  /// A check finished and found nothing newer.
  final bool checked;
  final String? failure;

  /// The found version is downloaded and checked, ready to install.
  final bool staged;
  final bool downloading;

  /// The download's share done; null while its size isn't known.
  final double? progress;
  final bool installing;

  /// The app downloads and installs this release itself (macOS and Android, when the release has the package and its checksum);
  /// otherwise the person is sent to the release page.
  bool get selfInstall =>
      (isMacOS || isAndroid) && info?.asset != null && info?.sha256 != null;
}

/// The app's update check: once when the app opens and then every day while it stays open (the "check automatically" switch), and
/// from the About page's button. Home and About both show this one state.
class UpdateNotifier extends Notifier<UpdateState> {
  static const interval = Duration(hours: 24);
  Timer? _timer;

  @override
  UpdateState build() {
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer.periodic(interval, (_) => unawaited(_auto()));
    Timer.run(() => unawaited(_auto()));
    return const UpdateState();
  }

  Future<void> _auto() async {
    if (!ref.mounted) return; // the first check's timer fired after the app (or a test) was torn down
    final p = ref.read(prefsProvider);
    if (!p.get(K.autoUpdateCheck) ||
        state.checking ||
        state.downloading ||
        state.installing) {
      return;
    }
    // A found version stays found: checking again would only drop it, and a finished download with it.
    if (state.info == null) await check(quiet: true);
    if (!ref.mounted) return;
    // Automatic downloads on macOS only: a phone may be on mobile data, where a 50 MB download costs the person money.
    if (isMacOS &&
        p.get(K.autoUpdateDownload) &&
        state.selfInstall &&
        !state.staged &&
        !state.downloading) {
      await download();
    }
  }

  /// Asks GitHub for the newest release. [quiet] keeps a failure off the page (a scheduled check with no network says nothing).
  Future<void> check({bool quiet = false}) async {
    if (state.checking || state.downloading || state.installing) return;
    state = UpdateState(checking: true, info: quiet ? state.info : null);
    try {
      final found = await checkForUpdate(
        ref.read(fetcherProvider),
        kAppVersion,
      );
      if (!ref.mounted) return;
      final installer = ref.read(updateInstallerProvider);
      state = UpdateState(
        info: found,
        checked: found == null,
        staged:
            found != null &&
            (isMacOS || isAndroid) &&
            installer.ready(kAppVersion) == found.version,
      );
    } on FetchError catch (e) {
      if (!ref.mounted) return;
      state = UpdateState(info: state.info, failure: quiet ? null : e.message);
    }
  }

  Future<void> download() async {
    final u = state.info;
    if (u == null || state.downloading) return;
    final installer = ref.read(updateInstallerProvider);
    final blocked = installer.blockedReason();
    if (blocked != null) {
      state = UpdateState(info: u, failure: blocked);
      return;
    }
    state = UpdateState(info: u, downloading: true, progress: 0);
    try {
      await installer.download(
        u,
        progress: (v) {
          if (ref.mounted && state.downloading) {
            state = UpdateState(info: u, downloading: true, progress: v);
          }
        },
      );
      if (ref.mounted) state = UpdateState(info: u, staged: true);
    } catch (e) {
      // A full disk or a vanished folder must not leave the button spinning.
      if (ref.mounted) state = UpdateState(info: u, failure: _reason(e));
    }
  }

  /// macOS: swaps the app and quits (the swap script reopens it). Android: the system asks the person to confirm, then replaces the
  /// app; that ends this process and the VPN with it.
  Future<void> install() async {
    final u = state.info;
    if (u == null || state.installing) return;
    state = UpdateState(info: u, staged: true, installing: true);
    try {
      await ref.read(updateInstallerProvider).install(u.version, kAppVersion);
      if (isMacOS) {
        await ref
            .read(nativeProvider)
            .terminateApp(); // the swap script waits for this process to end
      }
      if (ref.mounted) state = UpdateState(info: u, staged: true);
    } catch (e) {
      if (!ref.mounted) return;
      final staged =
          ref.read(updateInstallerProvider).ready(kAppVersion) == u.version;
      state = UpdateState(info: u, staged: staged, failure: _reason(e));
    }
  }

  static String _reason(Object e) => e is FetchError ? e.message : '$e';
}

final updateProvider = NotifierProvider<UpdateNotifier, UpdateState>(
  UpdateNotifier.new,
);
