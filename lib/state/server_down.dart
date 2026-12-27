import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener, AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/snapshot_builder.dart' show autoMembers, autoMinServers;
import '../models/models.dart';
import 'connection.dart';
import 'native_events.dart' show l10nFor;
import 'prefs.dart';
import 'servers.dart';
import 'services.dart';

/// The chosen server (Auto off) that stopped answering while the network works, as the service found it: Home says so while it lasts.
/// [auto] is whether its group has Auto to offer.
typedef ServerDown = ({String id, String name, String? groupId, bool auto});

/// Set from when the chosen server stops answering until it answers, another server or Auto is chosen, or the connection ends. With
/// `K.serverDownNotice` on, a person who is not in the app is told once with a notification, taken back when it is over or they open the
/// app; for a server that comes and goes, again only after [again]. Held by main().
class ServerDownNotifier extends Notifier<ServerDown?> {
  static const again = Duration(hours: 1);
  static const noticeId = 'server_down'; // ConnectTile.kt has it too

  bool _noticed = false; // a notification about it may still be there
  String _told = ''; // told about, until it answers
  String _last = ''; // the one told about last, at [_toldAt]
  DateTime _toldAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  ServerDown? build() {
    final life = AppLifecycleListener(onResume: _takeBack);
    ref.onDispose(life.dispose);
    ref.listen(connectionProvider.select((c) => c.phase), (_, phase) {
      // Asked once by the system, while the person is here: a notification can't wait for the answer.
      if (phase == Phase.on) unawaited(ref.read(nativeProvider).requestNotifications());
      _check();
    });
    ref.listen(prefsProvider.select((p) => p.get(K.serverDownNotice)), (_, on) {
      if (on) unawaited(ref.read(nativeProvider).requestNotifications());
      if (!on) _takeBack();
    });
    ref.listen(prefsProvider.select((p) => (p.get(D.selectedServer), p.get(D.autoGroup))), (_, _) => _check());
    ref.listen(syncProvider.select((s) => s.status?.hasLatency() == true ? s.status!.latency : null), (_, _) => _check());
    return null;
  }

  void _check() {
    final p = ref.read(prefsProvider);
    final id = p.get(D.selectedServer);
    final conn = ref.read(connectionProvider), phase = conn.phase;
    if (phase == Phase.off || p.get(D.autoGroup).isNotEmpty) return _forget();
    if (state != null && state!.id != id) _forget();
    final status = ref.read(syncProvider).status;
    if ((phase != Phase.on && conn.error != 'no_answer') || status == null || !status.hasLatency() || status.latency.tunnel != id) return;
    if (status.latency.pingMs > 0) return _forget();
    if (!status.latency.down) return;
    final s = ref.read(serversProvider).servers.where((x) => x.id == id).firstOrNull;
    if (s == null) return;
    final down = state = (
      id: id,
      name: s.name,
      groupId: s.groupId,
      auto: autoMembers(ref.read(serverRowsProvider).value ?? const [], s.groupId).length >= autoMinServers,
    );
    if (_told == id || (_last == id && DateTime.now().difference(_toldAt) < again)) return;
    final seen = WidgetsBinding.instance.lifecycleState;
    final here = seen == null || seen == AppLifecycleState.resumed; // Home says it
    if (!here && !p.get(K.serverDownNotice)) return;
    _told = _last = id;
    _toldAt = DateTime.now();
    if (here) return;
    _noticed = true;
    final l = l10nFor(p.get(K.locale));
    unawaited(ref.read(nativeProvider).notify(l.serverDownTitle, down.auto ? l.serverDownNoticeAuto(s.name) : l.serverDownNotice(s.name), id: noticeId));
  }

  void _forget() {
    _told = '';
    _takeBack();
    state = null;
  }

  void _takeBack() {
    if (!_noticed) return;
    _noticed = false;
    unawaited(ref.read(nativeProvider).cancelNotice(noticeId));
  }
}

final serverDownProvider = NotifierProvider<ServerDownNotifier, ServerDown?>(ServerDownNotifier.new);
