import 'dart:async';
import 'dart:convert';


import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;

import '../domain/names.dart';
import '../domain/releases.dart';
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
    this.defaultAction = RuleAction.tunnel,
    this.defaultServerId,
    this.query = '',
    this.message,
  });

  final List<RoutingRule> rules;
  final List<RoutingProfile> profiles;
  final String profileId;
  final RuleAction defaultAction;

  /// The server of the default route when the action is `tunnel`; null is the active server.
  final String? defaultServerId;
  final String query;
  final String? message;
}

RuleAction _actionOf(String s) => switch (s) { 'direct' => RuleAction.direct, 'block' => RuleAction.block, 'none' => RuleAction.none, _ => RuleAction.tunnel };

RuleKind _kindOf(String source) => switch (source) {
      'release' => RuleKind.ready,
      'import' || 'ruleset' => RuleKind.url,
      'file' => RuleKind.file,
      _ => RuleKind.custom,
    };

class RulesNotifier extends Notifier<RulesState> {
  final _progress = <String, double>{};
  String? _message;
  String _query = '';

  @override
  RulesState build() {
    final rows = ref.watch(ruleRowsProvider).value ?? const <db.Rule>[];
    final profiles = ref.watch(profileRowsProvider).value ?? const <db.Profile>[];
    final p = ref.watch(prefsProvider);
    final active = profiles.where((x) => x.id == p.get(D.profile)).firstOrNull ?? profiles.firstOrNull;
    final finalServer = active?.finalServerId ?? '';
    return RulesState(
      rules: [
        for (final r in rows)
          RoutingRule(
            id: r.id,
            name: r.name,
            note: _note(r),
            action: _actionOf(r.action),
            serverId: r.serverId,
            kind: _kindOf(r.source),
            entries: r.entries,
            problem: r.lastError.isEmpty ? null : r.lastError,
            progress: _progress[r.id],
          ),
      ],
      profiles: [for (final x in profiles) RoutingProfile(x.id, x.name)],
      profileId: p.get(D.profile),
      defaultAction: _actionOf(active?.finalAction ?? 'tunnel'),
      defaultServerId: finalServer.isEmpty ? null : finalServer,
      query: _query,
      message: _message,
    );
  }

  // ignore: todo
  // TODO(l10n): these notes are English; they move to the ARB files with the rule dialogs' rework.
  String _note(db.Rule r) {
    if (r.description.isNotEmpty && r.lastError.isEmpty) return r.description;
    final kind = switch (r.source) { 'release' => 'Ready-made', 'custom' => 'Custom', 'file' => 'File', _ => 'URL' };
    if (r.lastError.isNotEmpty) return '$kind · download failed';
    final n = r.entries;
    final count = n == 0 ? '' : ' · ${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ')} entries';
    return '$kind$count';
  }

  Repository get _repo => ref.read(repoProvider);
  PrefsNotifier get _prefs => ref.read(prefsProvider.notifier);

  void setQuery(String q) {
    _query = q;
    state = RulesState(
      rules: state.rules,
      profiles: state.profiles,
      profileId: state.profileId,
      defaultAction: state.defaultAction,
      defaultServerId: state.defaultServerId,
      query: q,
      message: _message,
    );
  }

  void setProfile(String id) => _prefs.set(D.profile, id);

  void setDefault(RuleAction a, {String? serverId}) {
    // The profile shown (the saved id can name one that is gone; the first one stands in for it, as when the snapshot is built).
    final id = state.profiles.any((p) => p.id == state.profileId) ? state.profileId : state.profiles.firstOrNull?.id;
    if (id == null) return;
    _repo.setProfileDefault(id, a.name, a == RuleAction.tunnel ? (serverId ?? '') : '');
  }

  Future<void> setAction(String ruleId, RuleAction a, {String? serverId}) =>
      _repo.updateRule(ruleId, RulesCompanion(action: Value(a.name), serverId: Value(a == RuleAction.tunnel ? serverId : null)));

  Future<void> remove(String id) async {
    await _repo.removeRule(id);
    await ref.read(listFilesProvider).remove(id);
  }

  /// Adds a ready-made list of the release and downloads it.
  Future<String?> addRelease(String name, {required RuleAction action, String? serverId}) async {
    try {
      final c = describeRelease(name);
      final r = await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: c.title,
        description: c.description,
        source: 'release',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        url: name, // the release file's name
      );
      unawaited(download(r.id));
      return null;
    } on StoreError catch (e) {
      return e.message;
    }
  }

  /// Adds a list kept at an http or https address and downloads it.
  Future<String?> addUrl(String name, String url, {required RuleAction action, String? serverId, String description = ''}) async {
    try {
      final r = await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: name,
        description: description,
        source: 'import',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        url: url.trim(),
      );
      unawaited(download(r.id));
      return null;
    } on StoreError catch (e) {
      return e.message;
    }
  }

  /// Adds a rule built from fields, after the service has checked every value.
  Future<String?> addCustom(String name, Map<String, dynamic> spec, {required RuleAction action, String? serverId, String description = ''}) async {
    try {
      await ref.read(apiProvider).checkRules(ruleSpecFromJson(spec));
      await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: name,
        description: description,
        source: 'custom',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        builder: jsonEncode(spec),
        entries: spec.values.whereType<List>().fold(0, (n, l) => n + l.length),
      );
      return null;
    } on StoreError catch (e) {
      return e.message;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the rule.';
    }
  }

  /// Changes a custom rule: its name, description and fields, after the service has checked every value.
  Future<String?> editCustom(String id, String name, Map<String, dynamic> spec, {String description = ''}) async {
    try {
      await ref.read(apiProvider).checkRules(ruleSpecFromJson(spec));
      final clash = (await _repo.rules(ref.read(prefsProvider).get(D.profile))).where((r) => r.id != id && r.name.toLowerCase() == name.trim().toLowerCase());
      if (clash.isNotEmpty) return 'Another rule already has this name.';
      await _repo.updateRule(id, RulesCompanion(name: Value(capName(name.trim())), description: Value(description), builder: Value(jsonEncode(spec)), entries: Value(spec.values.whereType<List>().fold(0, (n, l) => n + l.length))));
      return null;
    } on GrpcError catch (e) {
      return e.message ?? 'The service refused the rule.';
    }
  }

  /// Renames a rule or changes its description (every kind).
  Future<String?> rename(String id, String name, String description) async {
    final clash = (await _repo.rules(ref.read(prefsProvider).get(D.profile))).where((r) => r.id != id && r.name.toLowerCase() == name.trim().toLowerCase());
    if (clash.isNotEmpty) return 'Another rule already has this name.';
    await _repo.updateRule(id, RulesCompanion(name: Value(capName(name.trim())), description: Value(description)));
    return null;
  }

  /// A custom rule's fields as they were saved, for the editor.
  Future<Map<String, dynamic>?> builderOf(String id) async {
    final r = (await _repo.rules(ref.read(prefsProvider).get(D.profile))).where((x) => x.id == id).firstOrNull;
    return r?.builder == null ? null : jsonDecode(r!.builder!) as Map<String, dynamic>;
  }

  /// Adds a rule-set (a sing-box .srs or its JSON source) the person picked, kept exactly as the service read it.
  Future<String?> addRuleSet(String name, List<int> bytes, {required RuleAction action, String? serverId, String description = ''}) async {
    try {
      final info = await ref.read(apiProvider).checkRuleSet(bytes);
      final r = await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: name,
        description: description,
        source: 'ruleset',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        entries: info.rules,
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
  Future<String?> addText(String name, String text, {required RuleAction action, String? serverId, String description = ''}) async {
    try {
      final info = await ref.read(apiProvider).parseEntries(text);
      if (info.count == 0) return 'No entries found in the file.';
      final r = await _repo.addRule(
        profileId: ref.read(prefsProvider).get(D.profile),
        name: name,
        description: description,
        source: 'file',
        action: action.name,
        serverId: action == RuleAction.tunnel ? serverId : null,
        entries: info.count,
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

  /// Downloads a list and, when it verifies and parses, replaces the saved copy. A failure keeps the last good copy.
  Future<void> download(String id) async {
    final rule = (await _repo.rules(ref.read(prefsProvider).get(D.profile))).where((r) => r.id == id).firstOrNull;
    if (rule == null || rule.url == null) return;
    _progress[id] = 0;
    ref.invalidateSelf();
    try {
      final fetcher = ref.read(fetcherProvider);
      void report(double? f) {
        _progress[id] = f ?? 0;
        state = RulesState(
          rules: [for (final r in state.rules) r.id == id ? r.withProgress(f ?? 0) : r],
          profiles: state.profiles,
          profileId: state.profileId,
          defaultAction: state.defaultAction,
          defaultServerId: state.defaultServerId,
          query: state.query,
          message: state.message,
        );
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
      await _repo.updateRule(id, RulesCompanion(entries: Value(info.count), lastError: const Value(''), fetchedAt: Value(DateTime.now()), checkedAt: Value(DateTime.now()), sha256: Value(sha256Hex(utf8.encode(text)))));
      ref.read(syncProvider.notifier).sync.markDirty();
    } on FetchError catch (e) {
      await _repo.updateRule(id, RulesCompanion(lastError: Value(e.message), checkedAt: Value(DateTime.now())));
    } on GrpcError catch (e) {
      await _repo.updateRule(id, RulesCompanion(lastError: Value(e.message ?? 'The service refused the list.'), checkedAt: Value(DateTime.now())));
    } finally {
      _progress.remove(id);
      ref.invalidateSelf();
    }
  }

  Future<void> retryDownload(String id) => download(id);

  void _fail(String message) {
    _message = message;
    ref.invalidateSelf();
  }

  // ───── profiles

  Future<void> addProfile(String name) async {
    final p = await _repo.addProfile(name);
    _prefs.set(D.profile, p.id);
  }

  Future<void> renameProfile(String id, String name) => _repo.renameProfile(id, name);

  Future<void> removeProfile(String id) async {
    try {
      final rest = (await _repo.profiles()).where((p) => p.id != id).toList();
      await _repo.removeProfile(id);
      if (ref.read(prefsProvider).get(D.profile) == id) _prefs.set(D.profile, rest.first.id);
    } on StoreError catch (e) {
      _fail(e.message);
    }
  }
}

final rulesProvider = NotifierProvider<RulesNotifier, RulesState>(RulesNotifier.new);

