import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/deep_link.dart' show cleanLinkName;
import '../domain/warp.dart' show warpServer;
import '../state/connection.dart' show warpSetupProvider;
import '../state/prefs.dart';
import '../state/server_risk.dart' show unsafeServersProvider;
import '../state/services.dart';
import '../store/database.dart' as db;
import '../store/repository.dart';
import 'action.dart';

/// Finds what another program names, by its id or its name (whatever the case).
T _find<T>(Iterable<T> all, String what, String kind, String Function(T) id, String Function(T) name) {
  final want = cleanLinkName(what).toLowerCase();
  return all.where((x) => id(x) == what).firstOrNull ??
      all.where((x) => cleanLinkName(name(x)).toLowerCase() == want).firstOrNull ??
      (throw ControlError('There is no $kind "$what".'));
}

extension ControlLookup on Ref {
  Repository get repo => read(repoProvider);
  T pref<T>(PrefKey<T> k) => read(prefsProvider).get(k);
  Future<void> setPref<T>(PrefKey<T> k, T v) => read(prefsProvider.notifier).set(k, v);
  String get profileId => pref(D.profile);

  Future<db.Server> server(String what) async => _find<db.Server>(await repo.servers(), what, 'server', (s) => s.id, (s) => s.name);
  Future<db.Subscription> subscription(String what) async => _find<db.Subscription>(await repo.subscriptions(), what, 'subscription', (s) => s.id, (s) => s.name);
  Future<db.Profile> profile(String what) async => _find<db.Profile>(await repo.profiles(), what, 'routing profile', (p) => p.id, (p) => p.name);

  /// A rule of the profile in use.
  Future<db.Rule> rule(String what) async => _find<db.Rule>(await repo.rules(profileId), what, 'rule in the profile in use', (r) => r.id, (r) => r.name);

  /// A group of servers: a subscription, or null for the ones added by hand (`added`).
  Future<String?> group(String what) async => what == 'added' ? null : (await subscription(what)).id;

  /// Refuses a WARP nobody set up: using it would open a dialog and wait there.
  void needsWarp(String id) {
    if (id == warpServer && read(warpSetupProvider.notifier).needed(id)) throw const ControlError('WARP is not set up yet: use set_up_warp first.');
  }

  /// Says so when what was asked for waits for the person: only they can agree to a server that is not safe.
  void unsafeAsked() {
    if (read(unsafeServersProvider) != null) {
      throw const ControlError('The server is not safe (see "risks" in get_server), so the app now asks the person whether to use it. Nothing has changed yet: ask them to answer in the app, then call status.');
    }
  }
}

/// A name as it may stand in a question: nothing in it can make it read as something else.
String shownName(String s) => cleanLinkName(s);

String textOf(Args a, String key) => (a[key] as String? ?? '').trim();

/// A state notifier's `String?` answer: null worked.
void orThrow(String? why) {
  if (why != null) throw ControlError(why);
}
