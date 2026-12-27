import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';
import '../domain/builtin_rules.dart';
import '../domain/threats.dart';
import '../store/database.dart';
import '../store/repository.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'background.dart';
import 'connections.dart' show programName;
import 'native_events.dart' show l10nFor;
import 'prefs.dart';
import 'services.dart';

/// What the threat protection rule blocked in the last [Repository.threatDays] days, the latest first.
final threatsProvider = StreamProvider<List<Threat>>((ref) => ref.watch(repoProvider).watchThreats().map(threatsOf));

/// The threats that programs other than browsers reached for and the person has not looked at, the latest first; none while they don't want
/// to be told. The shell shows them in a dialog.
final unseenThreatsProvider = Provider<List<Threat>>((ref) {
  final (on, seen) = ref.watch(prefsProvider.select((p) => (p.get(K.threatNotice), p.get(D.threatsSeen))));
  final all = ref.watch(threatsProvider).value ?? const <Threat>[]; // followed when off too: a page that opens has them at once
  return on ? [for (final t in all) if (!t.byBrowser && t.told > seen) t] : const [];
});

/// Keeps the threats the service reports, and tells the person of the new ones: with a notification when they are not in the app, and
/// a dialog in it ([unseenThreatsProvider]). The state is a browser's site to name in passing. Held by main().
class ThreatWatchNotifier extends Notifier<({String site, int at})?> {
  static const noticeId = 'threat';

  final _seen = <String, int>{}; // the service's id → last_ms as it was saved
  Future<void>? _work; // one report at a time

  /// Once all that was reported so far is kept, and told of.
  Future<void> get idle async => _work;

  @override
  ({String site, int at})? build() {
    ref.listen(syncProvider.select((s) => s.status), (_, s) {
      if (s != null && s.threats.any((t) => _seen[t.id] != t.lastMs.toInt())) _work = (_work ?? Future.value()).then((_) => _take(s.threats));
    });
    if (isMacOS) {
      ref.listen(_wakeProvider, (_, on) {
        if (on != null) unawaited(ref.read(nativeProvider).setThreatWake(on));
      }, fireImmediately: true);
    }
    return null;
  }

  Future<void> _take(List<pb.BlockedRequest> all) async {
    if (!ref.mounted) return;
    try {
      final repo = ref.read(repoProvider), p = ref.read(prefsProvider), now = DateTime.now();
      final oldest = now.subtract(const Duration(days: Repository.threatDays)).millisecondsSinceEpoch, cleared = p.get(D.threatsCleared);
      final news = [for (final t in all) if (_seen[t.id] != t.lastMs.toInt() && t.lastMs.toInt() > cleared && t.lastMs.toInt() >= oldest) t];
      await repo.saveThreats([
        for (final t in news)
          ThreatRowsCompanion.insert(
            id: t.id,
            app: t.app,
            site: t.host.isEmpty ? t.address : t.host,
            port: t.port,
            network: Value(t.network),
            address: Value(t.address),
            protocol: Value(t.protocol),
            attempts: t.count.toInt(),
            first: t.firstMs.toInt(),
            last: t.lastMs.toInt(),
          ),
      ], oldest);
      _seen
        ..clear()
        ..addAll({for (final t in all) t.id: t.lastMs.toInt()});
      if (news.isEmpty) return;
      final ids = {for (final t in news) t.id};
      final tell = threatsToTell(await repo.threats(), now).where((r) => ids.contains(r.id)).toList();
      if (tell.isEmpty || !ref.mounted) return;
      await repo.threatsTold(tell.map((r) => r.id), now.millisecondsSinceEpoch);
      if (ref.mounted) await _tell(tell, now);
    } catch (e) {
      debugPrint('threats: ${e.runtimeType}'); // not the error itself: it can hold a site
    }
  }

  Future<void> _tell(List<ThreatRow> rows, DateTime now) async {
    final programs = rows.where((r) => !isBrowser(r.app)).toList();
    final life = WidgetsBinding.instance.lifecycleState;
    if (!ref.read(backgroundProvider) && (life == null || life == AppLifecycleState.resumed)) {
      if (programs.isEmpty) state = (site: rows.first.site, at: now.millisecondsSinceEpoch);
      return;
    }
    final p = ref.read(prefsProvider);
    if (programs.isEmpty || !p.get(K.threatNotice)) return;
    final l = l10nFor(p.get(K.locale)), app = programs.first.app;
    final others = programs.map((r) => r.app).toSet().length - 1;
    await ref.read(nativeProvider).notify(
      l.threatAlertTitle,
      others > 0 ? l.threatAlertMany(others + 1) : app.isEmpty ? l.threatAlertUnknown(programs.first.site) : l.threatAlert(programName(app), programs.first.site),
      id: noticeId,
    );
  }

  /// The person has seen those told of up to [at], or all.
  Future<void> seen([int? at]) async {
    unawaited(ref.read(nativeProvider).cancelNotice(noticeId));
    await ref.read(prefsProvider.notifier).set(D.threatsSeen, at ?? DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> clear() async {
    await ref.read(prefsProvider.notifier).set(D.threatsCleared, DateTime.now().millisecondsSinceEpoch);
    await ref.read(repoProvider).clearThreats();
  }
}

final threatWatchProvider = NotifierProvider<ThreatWatchNotifier, ({String site, int at})?>(ThreatWatchNotifier.new);

/// The threat protection rule of the profile in use; null while it is read.
final threatRuleProvider = Provider<Rule?>((ref) => (ref.watch(ruleRowsProvider).value ?? const <Rule>[]).where((r) => r.builtin == BuiltinRule.threats.name).firstOrNull);

/// Whether to be started for a threat while closed: the person wants to be told, and the rule blocks. Null while the rule is read.
final _wakeProvider = Provider<bool?>((ref) {
  final r = ref.watch(threatRuleProvider);
  return r == null ? null : r.enabled && r.action == 'block' && ref.watch(prefsProvider.select((p) => p.get(K.threatNotice)));
});

/// Whether threats are blocked while the VPN is on: the rule is on, blocks, and has its lists.
final threatsBlockedProvider = Provider<bool>((ref) {
  final r = ref.watch(threatRuleProvider);
  return r != null && r.enabled && r.action == 'block' && r.fetchedAt != null;
});

/// Who signed a macOS program: [by] is the developer, 'Apple' or 'App Store'; null when no developer known to Apple did, or it was changed since.
typedef Signature = ({String? by});

/// The signature of the program at a path; null where it can't be checked (another system, a program that is gone).
final signatureProvider = FutureProvider.autoDispose.family<Signature?, String>((ref, path) async {
  if (!isMacOS || !path.startsWith('/') || !File(path).existsSync()) return null;
  // The names in a signature prove nothing by themselves: anyone can make a certificate that says "Apple". So the chain is checked first.
  final ok = await Process.run('/usr/bin/codesign', ['--verify', '--ignore-resources', '-R=anchor apple generic', path]);
  if (ok.exitCode != 0) return (by: null);
  final r = await Process.run('/usr/bin/codesign', ['-d', '--verbose=2', path]);
  return (by: signerIn('${r.stderr}'));
});

/// The signer in what `codesign -d --verbose=2` says.
String? signerIn(String text) {
  final name = RegExp(r'^Authority=(.+)$', multiLine: true).firstMatch(text)?[1];
  return switch (name) {
    null => null,
    'Apple Mac OS Application Signing' => 'App Store',
    _ when name.endsWith('Software Signing') => 'Apple',
    _ => name.replaceFirst(RegExp(r'^[^:]+: '), ''),
  };
}
