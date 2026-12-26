import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError, StatusCode;

import '../domain/sync.dart' show ServiceApi;
import '../domain/warp.dart';
import '../models/models.dart' show Phase;
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'connection.dart';
import 'prefs.dart';
import 'services.dart';

enum WarpFailure { license, account, unreachable }

/// What Cloudflare is being asked for: its progress shows on the control that asked.
enum WarpTask { turnOn, protocol, license, renew }

final warpAccountProvider = Provider<WarpAccount?>((ref) {
  ref.watch(secretsChangesProvider);
  return ref.read(secretsProvider).warpAccount;
});

/// What Cloudflare last said of the account, kept on this device: the page shows it at once, and [warpInfoProvider] brings it up to date.
final savedWarpInfoProvider = Provider<pb.WarpInfoResponse?>((ref) {
  final s = ref.watch(prefsProvider.select((p) => p.get(D.warpInfo)));
  if (s.isEmpty || ref.watch(warpAccountProvider) == null) return null;
  try {
    return pb.WarpInfoResponse.fromJson(s);
  } catch (_) {
    return null;
  }
});

/// What Cloudflare says of the account now, asked while its page is open; `gone` when it no longer knows it. Null when it couldn't be asked.
final warpInfoProvider = FutureProvider.autoDispose<({pb.WarpInfoResponse? info, bool gone})?>((ref) async {
  final a = ref.watch(warpAccountProvider.select((a) => a == null ? null : (a.id, a.token, a.license)));
  // While the connection is being made there is no way out to ask through.
  final connecting = ref.watch(connectionProvider.select((c) => c.phase == Phase.connecting && c.error == null));
  if (a == null || connecting) return null;
  try {
    final info = await ref.read(apiProvider).warpInfo(a.$1, a.$2);
    // Another account by now: the answer is not about it.
    if (ref.mounted) unawaited(ref.read(prefsProvider.notifier).set(D.warpInfo, info.writeToJson()));
    return (info: info, gone: false);
  } on GrpcError catch (e) {
    if (e.code == StatusCode.notFound && ref.mounted) unawaited(ref.read(prefsProvider.notifier).set(D.warpInfo, ''));
    return e.code == StatusCode.notFound ? (info: null, gone: true) : null;
  } catch (_) {
    return null;
  }
});

/// Turns WARP on and keeps its account; the state is what Cloudflare is being asked for, if anything. A setting is saved only once the account has the
/// keys for it, so a failed change leaves the old one working.
class WarpNotifier extends Notifier<WarpTask?> {
  @override
  WarpTask? build() => null;

  /// Null when it worked.
  Future<(WarpFailure, String)?> _enroll(WarpTask task, String protocol, {String license = '', bool fresh = false}) async {
    final replaced = ref.read(secretsProvider).warpAccount;
    final old = fresh ? null : replaced;
    final api = ref.read(apiProvider), secrets = ref.read(secretsProvider);
    state = task;
    try {
      final r = await api.warpAccount(id: old?.id ?? '', token: old?.token ?? '', tunnel: warpTunnel(protocol), license: license);
      // What was said of another account, or before a license key, is not shown for this one.
      // Nothing waits for it: the new keys are saved first of all.
      if (r.id != replaced?.id || license.isNotEmpty) unawaited(ref.read(prefsProvider.notifier).set(D.warpInfo, ''));
      await secrets.setWarpAccount(
        WarpAccount(id: r.id, token: r.token, type: r.type, tunnel: warpTunnel(protocol), keys: r.keys, license: license.isEmpty ? old?.license ?? '' : license),
      );
      if (fresh) unawaited(_leave(api, replaced));
      return null;
    } on GrpcError catch (e) {
      return (
        switch (e.code) { StatusCode.invalidArgument => WarpFailure.license, StatusCode.notFound => WarpFailure.account, _ => WarpFailure.unreachable },
        e.message ?? '',
      );
    } catch (e) {
      return (WarpFailure.unreachable, '$e');
    } finally {
      if (ref.mounted) state = null;
    }
  }

  /// Takes this device off an account that was replaced: a license key has a place for only a few. The service connects again with the new
  /// account just then, so it is tried a few times.
  // ponytail: quitting the app within those seconds leaves the place taken; the person can free it in Cloudflare's app.
  static Future<void> _leave(ServiceApi api, WarpAccount? a) async {
    if (a == null) return;
    for (var i = 0; i < 4; i++) {
      try {
        return await api.warpRemove(a.id, a.token);
      } catch (_) {
        await Future<void>.delayed(const Duration(seconds: 5));
      }
    }
  }

  String get _protocol => ref.read(prefsProvider).get(K.warpProtocol);

  /// Makes the account when there is none, and adds WARP to the servers with it.
  Future<(WarpFailure, String)?> create() async {
    if (state != null || ref.read(secretsProvider).warpAccount != null) return null;
    final repo = ref.read(repoProvider);
    final failed = await _enroll(WarpTask.turnOn, _protocol);
    if (failed == null) await repo.addWarp();
    return failed;
  }

  Future<(WarpFailure, String)?> setProtocol(String protocol) async {
    if (state != null) return null;
    final account = ref.read(secretsProvider).warpAccount;
    if (account != null && account.tunnel != warpTunnel(protocol)) {
      final failed = await _enroll(WarpTask.protocol, protocol);
      if (failed != null) return failed;
    }
    await ref.read(prefsProvider.notifier).set(K.warpProtocol, protocol);
    return null;
  }

  /// New keys for the same device.
  Future<(WarpFailure, String)?> newKeys() async => state != null ? null : _enroll(WarpTask.renew, _protocol);

  /// A new device in the place of one Cloudflare deleted, with the same license key.
  Future<(WarpFailure, String)?> replaceDeleted() async =>
      state != null ? null : _enroll(WarpTask.renew, _protocol, fresh: true, license: ref.read(secretsProvider).warpAccount?.license ?? '');

  Future<(WarpFailure, String)?> setLicense(String license) async => state != null ? null : _enroll(WarpTask.license, _protocol, license: license);

  /// Back to a free account: a new one, since a device can't leave a license and keep its account.
  Future<(WarpFailure, String)?> removeLicense() async => state != null ? null : _enroll(WarpTask.license, _protocol, fresh: true);

  /// A new account in the old one's place.
  Future<(WarpFailure, String)?> renew() async => state != null ? null : _enroll(WarpTask.renew, _protocol, fresh: true);
}

final warpProvider = NotifierProvider<WarpNotifier, WarpTask?>(WarpNotifier.new);

/// While nothing gets through WARP, gives it what Cloudflare takes: a new device when it no longer knows this one, new keys when its server
/// refuses the ones here. That happens when a change of the keys reached Cloudflare and its answer was lost: it refuses the old keys a minute
/// later. The terms were agreed to with the first account. Held by main().
class WarpRepair extends Notifier<void> {
  static const _again = Duration(minutes: 1);

  /// Between two repairs of a kind: one that is needed again so soon is somebody's doing (the license key's owner), or didn't help.
  static const _between = Duration(minutes: 30);

  Timer? _timer;
  final _done = <bool, DateTime>{}; // by whether the device was gone

  @override
  void build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(connectionProvider.select((c) => c.error == 'warp_down'), (_, _) => _changed());
    ref.listen(syncProvider.select((s) => _serverDown(s.status)), (_, _) => _changed(), fireImmediately: true);
  }

  void _changed() {
    _timer?.cancel();
    if (_down) unawaited(_check());
  }

  bool get _down => ref.read(connectionProvider).error == 'warp_down' || _serverDown(ref.read(syncProvider).status);

  /// WARP is the server, and the service's own checks of the connection fail while the network works.
  static bool _serverDown(pb.StatusResponse? s) => s != null && s.hasLatency() && s.latency.tunnel == warpServer && s.latency.down;

  Future<void> _check() async {
    final a = ref.read(secretsProvider).warpAccount;
    if (a == null) return;
    var gone = false, known = false;
    try {
      await ref.read(apiProvider).warpInfo(a.id, a.token);
      known = true;
    } on GrpcError catch (e) {
      gone = e.code == StatusCode.notFound;
    } catch (_) {}
    if (!ref.mounted || !_down) return;
    // WireGuard's server never says that it refuses a key, nor does the check of WARP as the server. Any other reason goes away by itself or with other settings.
    final refused = known && (a.tunnel == 'wireguard' || _serverDown(ref.read(syncProvider).status) || (ref.read(syncProvider).status?.warp.error.contains('certificate') ?? false));
    final last = _done[gone];
    if ((gone || refused) &&
        (last == null || DateTime.now().difference(last) >= _between) &&
        ref.read(warpProvider) == null &&
        ref.read(secretsProvider).warpAccount?.id == a.id) {
      final warp = ref.read(warpProvider.notifier);
      if (await (gone ? warp.replaceDeleted() : warp.newKeys()) == null) _done[gone] = DateTime.now();
      if (!ref.mounted) return;
    }
    _timer?.cancel();
    _timer = Timer(_again, () {
      if (_down) unawaited(_check());
    });
  }
}

final warpRepairProvider = NotifierProvider<WarpRepair, void>(WarpRepair.new);

/// Keeps the WARP server named after its account: WARP, or WARP+ with a license. Held by main().
final warpTitleProvider = Provider<void>((ref) {
  final title = ref.watch(warpAccountProvider.select((a) => a?.title ?? 'WARP'));
  final row = ref.watch(serverRowsProvider.select((r) => r.value?.where((s) => s.id == warpServer).firstOrNull?.name));
  // One that had to be told apart from another server of that name keeps its number.
  if (row == null || row == title || RegExp('^${RegExp.escape(title)} [0-9]+\$').hasMatch(row)) return;
  unawaited(ref.read(repoProvider).renameServer(warpServer, title));
});
