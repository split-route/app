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

/// The chosen server (Auto off) that stopped answering while the network works, as the service found it: the shell asks about it.
/// [auto] is whether its group has Auto to offer.
typedef ServerDown = ({String id, String name, String? groupId, bool auto});

/// Tells the person once when the chosen server stops answering: in the app through the shell, else with a notification (and the shell
/// when they are back, if it still doesn't answer). An answer, another server, Auto or a disconnect ends it; a server that comes and
/// goes is told again only after [again]. Held by main().
class ServerDownNotifier extends Notifier<ServerDown?> {
  static const again = Duration(hours: 1);

  ServerDown? _waiting; // told with a notification: asked about when the app is back on screen
  String _told = ''; // told about, until it answers
  String _last = ''; // the one told about last, at [_toldAt]
  DateTime _toldAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  ServerDown? build() {
    final life = AppLifecycleListener(onResume: () {
      if (_waiting != null) state = _waiting;
      _waiting = null;
    });
    ref.onDispose(life.dispose);
    ref.listen(connectionProvider.select((c) => c.phase), (_, phase) {
      // Asked once by the system, while the person is here: a notification can't wait for the answer.
      if (phase == Phase.on) unawaited(ref.read(nativeProvider).requestNotifications());
      _check();
    });
    ref.listen(prefsProvider.select((p) => (p.get(D.selectedServer), p.get(D.autoGroup))), (_, _) => _check());
    ref.listen(syncProvider.select((s) => s.status?.hasLatency() == true ? s.status!.latency : null), (_, _) => _check());
    return null;
  }

  void clear() => state = null;

  void _check() {
    final p = ref.read(prefsProvider);
    final id = p.get(D.selectedServer);
    final conn = ref.read(connectionProvider), phase = conn.phase;
    final seen = WidgetsBinding.instance.lifecycleState;
    final here = seen == null || seen == AppLifecycleState.resumed;
    if (phase == Phase.off || p.get(D.autoGroup).isNotEmpty || (_told.isNotEmpty && _told != id)) {
      _forget();
      if (phase == Phase.off || p.get(D.autoGroup).isNotEmpty) return;
    }
    final status = ref.read(syncProvider).status;
    // A VPN that connects again by itself says so on Home: only a person who is away is told.
    if ((phase != Phase.on && (here || conn.error != 'no_answer')) || status == null || !status.hasLatency() || status.latency.tunnel != id) return;
    if (status.latency.pingMs > 0) return _forget();
    if (!status.latency.down || _told == id || (_last == id && DateTime.now().difference(_toldAt) < again)) return;
    final s = ref.read(serversProvider).servers.where((x) => x.id == id).firstOrNull;
    if (s == null) return;
    _told = _last = id;
    _toldAt = DateTime.now();
    final down = (
      id: id,
      name: s.name,
      groupId: s.groupId,
      auto: autoMembers(ref.read(serverRowsProvider).value ?? const [], s.groupId).length >= autoMinServers,
    );
    if (here) {
      state = down;
      return;
    }
    _waiting = down;
    final l = l10nFor(p.get(K.locale));
    unawaited(ref.read(nativeProvider).notify(l.serverDownTitle, down.auto ? l.serverDownNoticeAuto(s.name) : l.serverDownNotice(s.name)));
  }

  void _forget() {
    _told = '';
    _waiting = null;
    state = null;
  }
}

final serverDownProvider = NotifierProvider<ServerDownNotifier, ServerDown?>(ServerDownNotifier.new);
