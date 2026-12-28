import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/snapshot_builder.dart' show autoMembers, autoMinServers;
import '../models/models.dart';
import 'connection.dart';
import 'native_events.dart' show l10nFor;
import 'notices.dart';
import 'prefs.dart';
import 'servers.dart';
import 'services.dart';

/// The chosen server (Auto off) that stopped answering while the network works, as the service found it: Home says so while it lasts.
/// [auto] is whether its group has Auto to offer.
typedef ServerDown = ({String id, String name, String? groupId, bool auto});

/// Set from when the chosen server stops answering until it answers, another server or Auto is chosen, or the connection ends. With
/// `K.serverDownNotice` on, the person is told once ([noticesProvider]), and a notification is taken back when it is over or they open the
/// app; for a server that comes and goes, again only after [again]. Held by main().
class ServerDownNotifier extends Notifier<ServerDown?> {
  static const again = Duration(hours: 1);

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
    state = (
      id: id,
      name: s.name,
      groupId: s.groupId,
      auto: autoMembers(ref.read(serverRowsProvider).value ?? const [], s.groupId).length >= autoMinServers,
    );
    if (_told == id || (_last == id && DateTime.now().difference(_toldAt) < again)) return;
    final notices = ref.read(noticesProvider.notifier), wanted = p.get(K.serverDownNotice);
    if (!notices.here && !wanted) return;
    _told = _last = id;
    _toldAt = DateTime.now();
    if (!wanted) return; // Home says it
    final l = l10nFor(p.get(K.locale));
    notices.tell(Notice.serverDown, l.serverDownTitle, l.serverDownNotice(s.name));
  }

  void _forget() {
    _told = '';
    _takeBack();
    state = null;
  }

  void _takeBack() => ref.read(noticesProvider.notifier).takeBack(Notice.serverDown);
}

final serverDownProvider = NotifierProvider<ServerDownNotifier, ServerDown?>(ServerDownNotifier.new);
