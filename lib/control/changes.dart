import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/prefs.dart';
import 'lookup.dart';

/// What changed lately and who did it, so that a program finds out why something it knew is gone. In memory: from when other programs were
/// let in, and gone when the app quits.
class ChangeLog {
  static const _max = 200, _named = 5;
  final _entries = <Map<String, Object?>>[];

  /// What there was at the last [look]: by kind, each thing's name and what else of it counts.
  Map<String, Map<String, ({String name, String rest})>>? _seen;

  /// The newest first.
  List<Map<String, Object?>> last(int n) => [..._entries.reversed.take(n)];

  void note(String by, String what) {
    _entries.add({'at': DateTime.now().toIso8601String(), 'by': by, 'what': what});
    if (_entries.length > _max) _entries.removeAt(0);
  }

  /// Notes what is different since the last look as done by [by].
  Future<void> look(Ref ref, String by) async {
    final repo = ref.repo, profile = ref.profileId, group = ref.pref(D.autoGroup);
    final servers = await repo.servers(), subs = await repo.subscriptions(), profiles = await repo.profiles(), rules = await repo.rules(profile);
    if (!ref.mounted) return;
    String named(String id, Iterable<(String, String)> all) => all.where((x) => x.$1 == id).firstOrNull?.$2 ?? '-';
    final now = {
      'server': {for (final s in servers) s.id: (name: shownName(s.name), rest: '${s.viaServerId} ${s.remoteOverride}')},
      'subscription': {for (final s in subs) s.id: (name: shownName(s.name), rest: '')},
      'routing profile': {for (final p in profiles) p.id: (name: shownName(p.name), rest: '${p.finalAction} ${p.finalServerId}')},
      // Of the profile in use, so its id is part of the kind: another profile's rules are not a change.
      'rule in $profile': {for (final r in rules) r.id: (name: shownName(r.name), rest: '${r.action} ${r.serverId} ${r.enabled} ${r.spec}')},
      'in use': {
        'VPN': (name: 'VPN', rest: ref.pref(D.vpnOn) ? 'on' : 'off'),
        'server': (name: 'server in use', rest: group.isEmpty ? named(ref.pref(D.selectedServer), [for (final s in servers) (s.id, shownName(s.name))]) : 'Auto'),
        'profile': (name: 'routing profile in use', rest: named(profile, [for (final p in profiles) (p.id, shownName(p.name))])),
      },
    };
    final was = _seen;
    _seen = now;
    if (was == null) return;
    for (final MapEntry(key: kind, value: things) in now.entries) {
      final old = was[kind];
      if (old == null) continue;
      if (kind == 'in use') {
        for (final e in things.entries) {
          if (old[e.key]?.rest != e.value.rest) note(by, '${e.value.name}: ${old[e.key]?.rest} → ${e.value.rest}');
        }
        continue;
      }
      final label = kind.startsWith('rule in ') ? 'rule' : kind;
      void some(String what, List<String> names) {
        if (names.isEmpty) return;
        final more = names.length - _named;
        note(by, '$label $what: ${names.take(_named).join(', ')}${more > 0 ? ' and $more more' : ''}');
      }

      some('removed', [for (final e in old.entries) if (!things.containsKey(e.key)) '${e.value.name} (${e.key})']);
      some('added', [for (final e in things.entries) if (!old.containsKey(e.key)) '${e.value.name} (${e.key})']);
      some('renamed', [for (final e in things.entries) if (old[e.key] case final o? when o.name != e.value.name) '${o.name} → ${e.value.name}']);
      some('changed', [for (final e in things.entries) if (old[e.key] case final o? when o.rest != e.value.rest) e.value.name]);
    }
  }
}

final changeLogProvider = Provider<ChangeLog>((_) => ChangeLog());
