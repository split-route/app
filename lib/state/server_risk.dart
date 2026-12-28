import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/server_risk.dart';
import '../domain/snapshot_builder.dart' show autoMembers;
import '../l10n/app_localizations.dart';
import '../store/database.dart' as db;
import 'prefs.dart';
import 'services.dart';

String riskText(AppL10n l, ServerRisk r) => switch (r) {
  ServerRisk.identity => l.riskIdentity,
  ServerRisk.plain => l.riskPlain,
  ServerRisk.weak => l.riskWeak,
};

/// The servers that are not safe, and why.
final serverRisksProvider = Provider<Map<String, List<ServerRisk>>>((ref) => {
  for (final s in ref.watch(serverRowsProvider).value ?? const <db.Server>[])
    if (serverRisks(s.protocol, s.options) case final r when r.isNotEmpty) s.id: r,
});

/// The subscriptions whose address is not encrypted.
final plainSubscriptionsProvider = Provider<Set<String>>((ref) {
  ref.watch(secretsChangesProvider);
  final secrets = ref.read(secretsProvider);
  return {
    for (final s in ref.watch(subscriptionRowsProvider).value ?? const <db.Subscription>[])
      if (plainAddress(secrets.subscriptionUrl(s.id) ?? '')) s.id,
  };
});

/// Servers that are not safe are about to be used for the first time: which and why, and what goes on once the person agrees.
typedef UnsafeQuestion = ({Map<String, List<ServerRisk>> servers, void Function() then});

/// Asks before the first use of a server that is not safe, once for each server and what is wrong with it. The shell shows the question
/// (from the menu bar and the shortcuts too). Null when nothing is asked.
class UnsafeServers extends Notifier<UnsafeQuestion?> {
  @override
  UnsafeQuestion? build() => null;

  Map<String, Object?> get _agreed {
    try {
      return jsonDecode(ref.read(prefsProvider).get(D.risksAgreed)) as Map<String, Object?>;
    } catch (_) {
      return const {};
    }
  }

  /// What is wrong with a server, as it is remembered.
  static String keyOf(List<ServerRisk> risks) => [for (final r in risks) r.name].join(',');

  /// Those of [servers] that are not safe and were not agreed to.
  Map<String, List<ServerRisk>> open(Iterable<String> servers) {
    final risks = ref.read(serverRisksProvider), agreed = _agreed;
    return {
      for (final id in servers)
        if (risks[id] case final r? when agreed[id] != keyOf(r)) id: r,
    };
  }

  /// What connecting now would use: the chosen server, or any that Auto can move to.
  List<String> inUse() {
    final p = ref.read(prefsProvider), group = p.get(D.autoGroup);
    return group.isEmpty ? [p.get(D.selectedServer)] : ofGroup(group == '-' ? null : group);
  }

  List<String> ofGroup(String? group) => [for (final s in autoMembers(ref.read(serverRowsProvider).value ?? const <db.Server>[], group)) s.id];

  /// Whether the person has to agree to some of [servers] first; [then] runs when they do.
  bool ask(Iterable<String> servers, void Function() then) {
    final asked = open(servers);
    if (asked.isEmpty) return false;
    state ??= (servers: asked, then: then);
    return true;
  }

  var _shown = false;

  /// Whether the question is not on the screen yet; it is from now on, until [answer].
  bool show() => !_shown && (_shown = true);

  Future<void> answer(bool yes) async {
    final q = state;
    _shown = false;
    state = null;
    if (q == null || !yes) return;
    final risks = ref.read(serverRisksProvider), agreed = _agreed;
    await ref.read(prefsProvider.notifier).set(
      D.risksAgreed,
      jsonEncode({
        // A server that is gone, or safe by now, is forgotten.
        for (final key in risks.keys)
          if (q.servers[key] case final seen?) key: keyOf(seen) else key: ?agreed[key],
      }),
    );
    q.then();
  }
}

final unsafeServersProvider = NotifierProvider<UnsafeServers, UnsafeQuestion?>(UnsafeServers.new);
