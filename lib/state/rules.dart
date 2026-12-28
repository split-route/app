import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;

import '../domain/automation.dart' show staleOnEnable;
import '../domain/builtin_rules.dart';
import '../domain/names.dart';
import '../domain/releases.dart';
import '../domain/rule_match.dart';
import '../domain/snapshot_builder.dart';
import '../models/models.dart';
import '../net/http.dart';
import '../store/database.dart' as db;
import '../store/database.dart' show RulesCompanion;
import '../store/repository.dart';
import 'prefs.dart';
import 'services.dart';

// ───────────────────────── Routing

class RulesState {
  const RulesState({
    required this.rules,
    required this.profiles,
    this.profileId = 'p1',
    this.query = '',
    this.message,
    this.finalAction = RuleAction.tunnel,
    this.finalServerId,
  });

  final List<RoutingRule> rules;
  final List<RoutingProfile> profiles;
  final String profileId;
  final String query;
  final String? message;

  /// The profile's default route: where traffic no rule matches goes.
  final RuleAction finalAction;
  final String? finalServerId;

  RulesState copyWith({List<RoutingRule>? rules, String? query}) => RulesState(
    rules: rules ?? this.rules,
    profiles: profiles,
    profileId: profileId,
    query: query ?? this.query,
    message: message,
    finalAction: finalAction,
    finalServerId: finalServerId,
  );
}

RuleAction actionOf(String s) => switch (s) { 'direct' => RuleAction.direct, 'block' => RuleAction.block, _ => RuleAction.tunnel };

RuleKind _kindOf(String source) => switch (source) {
      'release' => RuleKind.ready,
      'import' || 'ruleset' => RuleKind.url,
      'file' => RuleKind.file,
      'builtin' => RuleKind.builtin,
      _ => RuleKind.custom,
    };

/// A custom rule's rule-set addresses, as stored (one per line).
List<String> ruleSetUrls(String? stored) => [for (final u in (stored ?? '').split('\n')) if (u.trim().isNotEmpty) u.trim()];

/// Whether [r] can be duplicated: an own rule, or a built-in one whose match a custom rule can hold (not Block IPv6 or the apps).
bool canDuplicate(RoutingRule r) {
  final b = BuiltinRule.of(r.builtin);
  return b == null || b.spec != null || b.ruleSets != null;
}

int _specValues(Map<String, dynamic> spec) => spec.values.whereType<List<Object?>>().fold(0, (n, l) => n + l.length);

/// The custom rules a value can be added to (see [takesValues]), with their fields, by id.
final openRulesProvider = Provider.autoDispose<Map<String, Map<String, dynamic>>>((ref) => {
      for (final r in ref.watch(ruleRowsProvider).value ?? const <db.Rule>[])
        if (r.source == 'custom' && r.spec != null)
          if (jsonDecode(r.spec!) case final Map<String, dynamic> spec when takesValues(spec)) r.id: spec,
    });

class RulesNotifier extends Notifier<RulesState> {
  final _progress = <String, double>{};
  String? _message;
  String _query = '';

  @override
  RulesState build() {
    final rows = ref.watch(ruleRowsProvider).value ?? const <db.Rule>[];
    final profiles = ref.watch(profileRowsProvider).value ?? const <db.Profile>[];
    final p = ref.watch(prefsProvider);
    final profile = profiles.where((x) => x.id == p.get(D.profile)).firstOrNull ?? profiles.firstOrNull;
    return RulesState(
      rules: [
        for (final r in rows)
          if (r.builtin == null || (BuiltinRule.of(r.builtin)?.offered ?? false))
            RoutingRule(
              id: r.id,
              name: r.name,
              note: _note(r),
              action: actionOf(r.action),
              serverId: r.serverId,
              kind: _kindOf(r.source),
              builtin: r.builtin,
              enabled: r.enabled,
              country: r.builtin == BuiltinRule.country.name && r.url != null ? countryOf(r.url!) : null,
              apps: r.builtin == BuiltinRule.apps.name ? appsOf(r.spec) : const [],
              entries: r.entryCount,
              problem: r.lastError.isEmpty ? null : r.lastError,
              progress: _progress[r.id],
            ),
      ],
      profiles: [for (final x in profiles) RoutingProfile(x.id, x.name)],
      profileId: p.get(D.profile),
      query: _query,
      message: _message,
      finalAction: actionOf(profile?.finalAction ?? 'tunnel'),
      finalServerId: profile?.finalServerId,
    );
  }

  // ignore: todo
  // TODO(l10n): these notes are English; they move to the ARB files with the rule dialogs' rework.
  String _note(db.Rule r) {
    final kind = switch (r.source) { 'release' => 'Ready-made', 'file' => 'File', 'custom' || 'builtin' => '', _ => 'URL' };
    if (r.lastError.isNotEmpty) return kind.isEmpty ? 'Download failed' : '$kind · download failed';
    if (r.source == 'builtin') return ''; // what it matches is in its dialog, not a count
    final n = r.entryCount;
    final count = n == 0 ? '' : '${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ')} entries';
    return [kind, count].where((x) => x.isNotEmpty).join(' · ');
  }

  Repository get _repo => ref.read(repoProvider);
  PrefsNotifier get _prefs => ref.read(prefsProvider.notifier);
  String get _profile => ref.read(prefsProvider).get(D.profile);

  void setQuery(String q) {
    _query = q;
    state = state.copyWith(query: q);
  }

  void setProfile(String id) => _prefs.set(D.profile, id);

  Future<void> setAction(String ruleId, RuleAction a, {String? serverId}) =>
      _repo.updateRule(ruleId, RulesCompanion(action: Value(a.name), serverId: Value(a == RuleAction.tunnel ? serverId : null)));

  /// Turns a rule on or off, one that is a setting in every profile. One turned on is downloaded now when it never was or its copy is out
  /// of date (see [staleOnEnable]).
  Future<void> setEnabled(String id, bool on) async {
    final r = (await _repo.rules(_profile)).where((x) => x.id == id).firstOrNull;
    final b = BuiltinRule.of(r?.builtin);
    await (b != null && b.isSetting ? _repo.setBuiltinEverywhere(b, enabled: on) : _repo.updateRule(id, RulesCompanion(enabled: Value(on))));
    if (!on) return;
    final p = ref.read(prefsProvider);
    if (r != null && staleOnEnable(r, DateTime.now(), defaultHours: p.get(K.ruleInterval), autoUpdate: p.get(K.ruleAutoUpdate))) {
      unawaited(_fetch(id));
    }
  }

  /// The rules in the order the person dragged them to: the order they apply in.
  Future<void> reorder(List<String> ids) => _repo.reorderRules(_profile, ids);

  /// Where traffic no rule matches goes, for the profile in use.
  Future<void> setFinal(RuleAction a, String? serverId) => _repo.setFinalRoute(_profile, a.name, serverId);

  /// The country rule's country, as its rule-sets: they are downloaded now. The last country's sets stay in use until the new ones are
  /// in, so a failed download never leaves the rule matching nothing.
  Future<void> setCountry(String id, List<String> ruleSets) async {
    await _repo.updateRule(id, RulesCompanion(url: Value(ruleSets.join('\n')), lastError: const Value('')));
    unawaited(_fetch(id));
  }

  /// The apps rule's apps; the rule is on while it has any.
  Future<void> setApps(String id, List<String> apps) =>
      _repo.updateRule(id, RulesCompanion(spec: Value(appsSpec(apps)), entryCount: Value(apps.length), enabled: Value(apps.isNotEmpty)));

  /// The country of every profile's country rule (the first-run page's region). The profile in use downloads its sets now, the others
  /// when automatic updates next run.
  Future<void> setCountryEverywhere(List<String> ruleSets) async {
    await _repo.setCountryEverywhere(ruleSets.join('\n'));
    unawaited(_fetch(BuiltinRule.country.idIn(_profile)));
  }

  /// The country of the profile in use (its country rule's), or null when the rule has none.
  Future<String?> country() async {
    final r = (await _repo.rules(_profile)).where((r) => r.builtin == BuiltinRule.country.name).firstOrNull;
    return r?.url == null ? null : countryOf(r!.url!);
  }

  Future<void> remove(String id) async {
    await _repo.removeRule(id);
    await ref.read(listFilesProvider).remove(id);
  }

  /// Adds a ready-made list of the release and downloads it.
  Future<String?> addRelease(String name, {required RuleAction action, String? serverId}) async {
    try {
      final r = await _repo.addRule(
        profileId: _profile,
        name: describeRelease(name).title,
        source: 'release',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        url: name, // the release file's name
      );
      unawaited(_fetch(r.id));
      return null;
    } on StoreError catch (e) {
      return e.message;
    }
  }

  /// Adds a list kept at an http or https address and downloads it.
  Future<String?> addUrl(String name, String url, {required RuleAction action, String? serverId}) async {
    try {
      final r = await _repo.addRule(
        profileId: _profile,
        name: name,
        source: 'import',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        url: url.trim(),
      );
      unawaited(_fetch(r.id));
      return null;
    } on StoreError catch (e) {
      return e.message;
    }
  }

  /// Checks a custom rule's fields with the service (its rule-set addresses are checked as they download).
  Future<void> _check(Map<String, dynamic> spec) async {
    if (_specValues(spec) > 0 || spec.containsKey('ip_version')) await ref.read(apiProvider).checkRules(ruleSpecFromJson(spec));
  }

  /// Adds a rule built from fields and rule-set addresses, after the service has checked every value; the addresses download after.
  /// [after]: the rule it was copied from, which it follows. Without one it goes to the others of its action.
  Future<String?> addCustom(String name, Map<String, dynamic> spec, List<String> urls, {required RuleAction action, String? serverId, String? after}) async {
    try {
      await _check(spec);
      final r = await _repo.addRule(
        profileId: _profile,
        name: name,
        source: 'custom',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        spec: jsonEncode(spec),
        url: urls.isEmpty ? null : urls.join('\n'),
        entryCount: _specValues(spec),
      );
      if (after != null) await _placeAfter(after, r.id);
      if (urls.isNotEmpty) unawaited(_fetch(r.id));
      return null;
    } on StoreError catch (e) {
      return e.message;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the rule.';
    }
  }

  /// Adds [matches] to a custom rule, after the service has checked them.
  Future<String?> addTo(String id, List<RuleMatch> matches) async {
    try {
      final fields = fieldsOf(matches);
      await _check(fields);
      await _repo.addToRule(id, fields);
      return null;
    } on StoreError catch (e) {
      return e.message;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the rule.';
    }
  }

  /// Changes a custom rule: its name, fields and rule-set addresses, after the service has checked every value.
  Future<String?> editCustom(String id, String name, Map<String, dynamic> spec, List<String> urls) async {
    try {
      await _check(spec);
      final rows = await _repo.rules(_profile);
      if (rows.any((r) => r.id != id && r.name.toLowerCase() == name.trim().toLowerCase())) return 'Another rule already has this name.';
      final before = rows.where((r) => r.id == id).firstOrNull;
      final url = urls.isEmpty ? null : urls.join('\n');
      await _repo.updateRule(id, RulesCompanion(name: Value(capName(name.trim())), spec: Value(jsonEncode(spec)), url: Value(url), entryCount: Value(_specValues(spec))));
      if (url != before?.url) {
        await ref.read(listFilesProvider).remove(id);
        if (url != null) unawaited(_fetch(id));
      }
      return null;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the rule.';
    }
  }

  /// Adds a copy of rule [id] (a ready-made, address or file rule, with its lists) right after it, as [name] going to [action].
  Future<String?> duplicate(String id, String name, {required RuleAction action, String? serverId}) async {
    final r = (await _repo.rules(_profile)).firstWhere((x) => x.id == id);
    try {
      final c = await _repo.addRule(
        profileId: _profile,
        name: name,
        source: r.source,
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        spec: r.spec,
        url: r.url,
        enabled: r.enabled,
        entryCount: r.entryCount,
      );
      await _placeAfter(id, c.id);
      await ref.read(listFilesProvider).copy(id, c.id);
      ref.read(syncProvider.notifier).sync.markDirty();
      return null;
    } on StoreError catch (e) {
      return e.message;
    }
  }

  Future<void> _placeAfter(String id, String copy) async {
    final rows = await _repo.rules(_profile);
    await _repo.reorderRules(_profile, [for (final x in rows) if (x.id != copy) ...[x.id, if (x.id == id) copy]]);
  }

  /// Renames a rule of the person's own.
  Future<String?> rename(String id, String name) async {
    final clash = (await _repo.rules(_profile)).where((r) => r.id != id && r.name.toLowerCase() == name.trim().toLowerCase());
    if (clash.isNotEmpty) return 'Another rule already has this name.';
    await _repo.updateRule(id, RulesCompanion(name: Value(capName(name.trim()))));
    return null;
  }

  /// A custom rule's fields and rule-set addresses as they were saved, for the editor; a built-in one's as a custom rule's (a copy).
  Future<(Map<String, dynamic>, List<String>)?> builderOf(String id) async {
    final r = (await _repo.rules(_profile)).where((x) => x.id == id).firstOrNull;
    final b = BuiltinRule.of(r?.builtin);
    if (b != null) return (b.spec ?? <String, dynamic>{}, b == BuiltinRule.country ? ruleSetUrls(r!.url) : b.ruleSets ?? const <String>[]);
    if (r?.spec == null) return null;
    return (jsonDecode(r!.spec!) as Map<String, dynamic>, ruleSetUrls(r.url));
  }

  /// Adds a rule-set (a sing-box .srs or its JSON source) the person picked, kept exactly as the service read it.
  Future<String?> addRuleSet(String name, List<int> bytes, {required RuleAction action, String? serverId}) async {
    try {
      final info = await ref.read(apiProvider).checkRuleSet(bytes);
      final r = await _repo.addRule(
        profileId: _profile,
        name: name,
        source: 'ruleset',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        entryCount: info.rules,
      );
      await ref.read(listFilesProvider).writeData(r.id, info.data);
      ref.read(syncProvider.notifier).sync.markDirty();
      return null;
    } on StoreError catch (e) {
      return e.message;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the rule-set.';
    }
  }

  /// Adds the text of a file the person picked (a plain list, a hosts file, a domain list) as a list.
  Future<String?> addText(String name, String text, {required RuleAction action, String? serverId}) async {
    try {
      final info = await ref.read(apiProvider).parseEntries(text);
      if (info.count == 0) return 'No entries found in the file.';
      final r = await _repo.addRule(
        profileId: _profile,
        name: name,
        source: 'file',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        entryCount: info.count,
      );
      await ref.read(listFilesProvider).writeText(r.id, text);
      ref.read(syncProvider.notifier).sync.markDirty();
      return null;
    } on StoreError catch (e) {
      return e.message;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the file.';
    }
  }

  final _fetches = <String, int>{};

  /// [download], tried again after a failure ([_retries], [threatRetries]; the automatic updates take over after that). A newer fetch of the rule, or the rule turned off or gone, ends the retries.
  /// [failed]: the first try was made, and failed.
  Future<void> _fetch(String id, {bool failed = false}) async {
    final mine = _fetches[id] = (_fetches[id] ?? 0) + 1;
    final waits = id == BuiltinRule.threats.idIn(_profile) ? threatRetries : _retries;
    for (var i = 0; ; i++) {
      if (!(failed && i == 0) && await download(id) || i == waits.length) return;
      await Future<void>.delayed(waits[i]);
      if (!ref.mounted || _fetches[id] != mine) return;
      final r = (await _repo.rules(_profile)).where((x) => x.id == id).firstOrNull;
      if (r == null || !r.enabled) return;
    }
  }

  static const _retries = [Duration(seconds: 5), Duration(seconds: 10), Duration(seconds: 20), Duration(seconds: 40), Duration(seconds: 80), Duration(seconds: 160), Duration(minutes: 5)];

  /// Threat protection's: it is on without anybody asking, so it is not in a hurry, and blocks nothing until it has its lists.
  static const threatRetries = [Duration(seconds: 30), Duration(minutes: 2), Duration(minutes: 5), Duration(minutes: 10)];

  /// Downloads a list and, when it verifies and parses, replaces the saved copy. A failure keeps the last good copy. True once saved.
  Future<bool> download(String id) async {
    final rule = (await _repo.rules(_profile)).where((r) => r.id == id).firstOrNull;
    if (rule == null || rule.url == null) return false;
    // What it was asked for changed while it downloaded (another country picked): the newer download saves, this one doesn't.
    Future<bool> stale() async => (await _repo.rules(_profile)).where((r) => r.id == id).firstOrNull?.url != rule.url;
    _progress[id] = 0;
    ref.invalidateSelf();
    try {
      final fetcher = ref.read(fetcherProvider);
      void report(double? f) {
        _progress[id] = f ?? 0;
        state = state.copyWith(rules: [for (final r in state.rules) r.id == id ? r.withProgress(f ?? 0) : r]);
      }

      final builtin = BuiltinRule.of(rule.builtin);
      if (rule.source == 'custom' || builtin != null) {
        // Its rule-set addresses: each checked by the service (an .srs, or sing-box's JSON source), kept together, all or none. A
        // built-in rule's are the app's (the country rule's are stored: the person picks the country).
        final urls = builtin == null || builtin == BuiltinRule.country ? ruleSetUrls(rule.url) : builtin.ruleSets ?? const <String>[];
        final sets = <List<int>>[];
        var count = 0;
        for (final (n, u) in urls.indexed) {
          final r = await fetcher.get(Uri.parse(u), limit: maxListBytes, progress: (f) => report(((f ?? 0) + n) / urls.length), allowHttp: true);
          if (r.status == 404 && builtin != null && isOptionalRuleSet(u)) continue; // a country without a sites set
          if (r.status != 200) throw FetchError('${Uri.parse(u).host} answered HTTP ${r.status}.');
          final info = await ref.read(apiProvider).checkRuleSet(r.body);
          sets.add(info.data);
          count += info.rules;
        }
        if (await stale()) return false;
        await ref.read(listFilesProvider).writeSets(id, sets);
        final spec = rule.spec == null ? const <String, dynamic>{} : jsonDecode(rule.spec!) as Map<String, dynamic>;
        await _repo.updateRule(id, RulesCompanion(entryCount: Value(_specValues(spec) + count), lastError: const Value(''), fetchedAt: Value(DateTime.now()), checkedAt: Value(DateTime.now())));
        ref.read(syncProvider.notifier).sync.markDirty();
        return true;
      }
      String text;
      if (rule.source == 'release') {
        final r = await downloadRelease(fetcher, rule.url!, progress: report);
        if (r.text == null) throw FetchError(r.error!);
        text = r.text!;
      } else {
        final r = await fetcher.get(Uri.parse(rule.url!), limit: maxListBytes, progress: report, allowHttp: true);
        if (r.status != 200) throw FetchError('${Uri.parse(rule.url!).host} answered HTTP ${r.status}.');
        text = r.text;
      }
      final info = await ref.read(apiProvider).parseEntries(text);
      if (info.count == 0) throw const FetchError('No entries found in what was downloaded.');
      await ref.read(listFilesProvider).writeText(id, text);
      await _repo.updateRule(id, RulesCompanion(entryCount: Value(info.count), lastError: const Value(''), fetchedAt: Value(DateTime.now()), checkedAt: Value(DateTime.now())));
      ref.read(syncProvider.notifier).sync.markDirty();
      return true;
    } on FetchError catch (e) {
      if (!await stale()) await _repo.updateRule(id, RulesCompanion(lastError: Value(e.message), checkedAt: Value(DateTime.now())));
    } on GrpcError catch (e) {
      if (!await stale()) await _repo.updateRule(id, RulesCompanion(lastError: Value(e.message ?? 'The service refused the list.'), checkedAt: Value(DateTime.now())));
    } finally {
      _progress.remove(id);
      ref.invalidateSelf();
    }
    return false;
  }

  Future<void> retryDownload(String id) => _fetch(id);

  /// After a [download] that failed: tries again by itself.
  Future<void> retryLater(String id) => _fetch(id, failed: true);

  void _fail(String message) {
    _message = message;
    ref.invalidateSelf();
  }

  // ───── profiles

  /// Adds a profile with the built-in rules and makes it the one in use; the lists of those that start on are downloaded.
  Future<void> addProfile(String name) async {
    // A new profile's country rule is of the profile in use's country, not the app's default: the person chose it.
    final now = await _repo.rules(_profile);
    final country = now.where((r) => r.builtin == BuiltinRule.country.name).firstOrNull?.url;
    final p = await _repo.addProfile(name);
    // What is a setting stays as it is set.
    for (final r in now) {
      final b = BuiltinRule.of(r.builtin);
      if (b != null && b.isSetting) await _repo.updateRule(b.idIn(p.id), RulesCompanion(enabled: Value(r.enabled), action: Value(r.action), serverId: Value(r.serverId)));
    }
    if (country != null) await _repo.updateRule(BuiltinRule.country.idIn(p.id), RulesCompanion(url: Value(country)));
    await _prefs.set(D.profile, p.id);
    for (final r in await _repo.rules(p.id)) {
      if (r.enabled && r.url != null) unawaited(_fetch(r.id));
    }
  }

  /// Copies profile [from] with its rules and their lists as [name], and makes the copy the one in use, as a new one is.
  Future<void> copyProfile(String from, String name) async {
    final (p, copies) = await _repo.copyProfile(from, name);
    for (final e in copies.entries) {
      await ref.read(listFilesProvider).copy(e.key, e.value);
    }
    await _prefs.set(D.profile, p.id);
  }

  Future<void> renameProfile(String id, String name) => _repo.renameProfile(id, name);

  Future<void> removeProfile(String id) async {
    try {
      final rest = (await _repo.profiles()).where((p) => p.id != id).toList();
      await _repo.removeProfile(id);
      if (ref.read(prefsProvider).get(D.profile) == id) await _prefs.set(D.profile, rest.first.id);
    } on StoreError catch (e) {
      _fail(e.message);
    }
  }
}

final rulesProvider = NotifierProvider<RulesNotifier, RulesState>(RulesNotifier.new);

