import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart' show Phase;
import 'connection.dart';
import 'latency.dart' show autoPooledProvider, effectiveServerIdProvider;
import 'native_events.dart' show l10nFor;
import 'notices.dart';
import 'prefs.dart';
import 'server_risk.dart';
import 'services.dart';

/// Tells the person (`K.riskNotice`) when the server in use is not safe and they were not asked about it: its subscription changed it, or
/// the app connected by itself. Once for each server and what is wrong with it, a restart included; what they agreed to is not told of.
/// Held by main().
class RiskWatchNotifier extends Notifier<void> {
  @override
  void build() {
    ref.listen(connectionProvider.select((c) => c.phase), (_, _) => _check(), fireImmediately: true);
    ref.listen(effectiveServerIdProvider, (_, _) => _check());
    ref.listen(autoPooledProvider, (_, _) => _check());
    ref.listen(serverRisksProvider, (_, _) => _check());
    ref.listen(prefsProvider.select((p) => (p.get(K.riskNotice), p.get(D.risksAgreed))), (_, _) => _check());
  }

  void _check() {
    final p = ref.read(prefsProvider), rows = ref.read(serverRowsProvider).value;
    if (rows == null) return; // not read yet: nothing is known to be safe
    final notices = ref.read(noticesProvider.notifier), phase = ref.read(connectionProvider).phase;
    if (phase == Phase.off || !p.get(K.riskNotice)) return notices.takeBack(Notice.unsafeServer);
    if (phase != Phase.on) return;
    final unsafe = ref.read(unsafeServersProvider.notifier);
    final open = unsafe.open(ref.read(autoPooledProvider) ? unsafe.inUse() : [ref.read(effectiveServerIdProvider)]);
    if (open.isEmpty) notices.takeBack(Notice.unsafeServer);

    final risks = ref.read(serverRisksProvider), saved = _told;
    // One that is safe by now, or has something else wrong with it, is told of again.
    final told = {
      for (final MapEntry(:key, :value) in saved.entries)
        if (risks[key] case final r? when UnsafeServers.keyOf(r) == value) key: value,
    };
    final fresh = [for (final id in open.keys) if (!told.containsKey(id)) id];
    for (final id in fresh) {
      told[id] = UnsafeServers.keyOf(open[id]!);
    }
    if (!mapEquals(told, saved)) unawaited(ref.read(prefsProvider.notifier).set(D.risksTold, jsonEncode(told)));
    if (fresh.isEmpty) return;
    final l = l10nFor(p.get(K.locale)), names = {for (final s in rows) s.id: s.name};
    notices.tell(Notice.unsafeServer, l.riskNoticeTitle, [
      for (final id in fresh.take(_most)) [names[id] ?? id, for (final r in open[id]!) riskText(l, r)].join('\n'),
    ].join('\n\n'));
  }

  static const _most = 3; // a notification has no room for a whole pool

  Map<String, Object?> get _told {
    try {
      return jsonDecode(ref.read(prefsProvider).get(D.risksTold)) as Map<String, Object?>;
    } catch (_) {
      return const {};
    }
  }
}

final riskWatchProvider = NotifierProvider<RiskWatchNotifier, void>(RiskWatchNotifier.new);
