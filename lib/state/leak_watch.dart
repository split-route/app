import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/leak.dart';
import '../l10n/app_localizations.dart';
import '../link/daemon_link.dart' show lineTestApiRev;
import '../models/models.dart' show Phase;
import 'background.dart' show backgroundProvider;
import 'connection.dart';
import 'latency.dart' show effectiveServerIdProvider;
import 'leak_test.dart';
import 'native_events.dart' show l10nFor;
import 'notices.dart';
import 'prefs.dart';
import 'security.dart';
import 'services.dart';

/// What a leak in [k] means.
String leakReason(AppL10n l, LeakCheck k) => switch (k) {
  LeakCheck.address => l.leakAddressLeak,
  LeakCheck.dns => l.leakDnsLeak,
  LeakCheck.webrtc => l.leakWebrtcLeak,
  LeakCheck.ipv6 => l.leakIpv6Leak,
};

/// The setting that stops a leak in [k], or null.
SecurityCheck? leakFix(LeakCheck k) => switch (k) {
  LeakCheck.webrtc => SecurityCheck.stun,
  LeakCheck.ipv6 => SecurityCheck.ipv6,
  _ => null,
};

String leakFixName(AppL10n l, SecurityCheck fix) => fix == SecurityCheck.stun ? l.blockStun : l.blockIpv6;

/// Runs the leak test by itself (`K.leakWatch`): after connecting, when the server changes and every hour. Only a leak that a second test
/// finds too is told of; what a rule explains or a test can't say is not one. The security page shows the last result, and the history
/// keeps only the leaks told of. Held by main().
class LeakWatchNotifier extends Notifier<void> {
  static const settle = Duration(seconds: 10); // the connection has just come up, or moved
  static const gap = Duration(minutes: 1); // Auto may move often
  static const every = Duration(hours: 1);
  static const confirm = Duration(seconds: 5);
  static const again = Duration(days: 1); // the same leak of the same server is told of again

  Timer? _timer;
  bool _checking = false;
  int _connection = 0; // changes with what a test is about
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);
  Set<LeakCheck> _told = const {};
  String _toldOf = '';
  DateTime _toldAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(connectionProvider.select((c) => c.phase), (_, _) => _plan(), fireImmediately: true);
    ref.listen(effectiveServerIdProvider, (_, _) => _plan());
    ref.listen(prefsProvider.select((p) => (p.get(K.leakWatch), p.get(D.proxyMode))), (_, now) {
      if (!now.$1) _forget();
      _plan();
    });
  }

  bool get _wanted {
    final p = ref.read(prefsProvider);
    return p.get(K.leakWatch) && !p.get(D.proxyMode) && ref.read(connectionProvider).phase == Phase.on;
  }

  void _plan() {
    _connection++;
    _timer?.cancel();
    if (!_wanted) {
      if (ref.read(connectionProvider).phase == Phase.off) _forget();
      return;
    }
    final rest = _last.add(gap).difference(DateTime.now());
    _in(rest > settle ? rest : settle);
  }

  void _in(Duration wait) {
    _timer?.cancel();
    _timer = Timer(wait, () => unawaited(_check()));
  }

  Future<void> _check() async {
    if (_checking) return _in(gap);
    _in(every);
    if (!_wanted || ref.read(backgroundProvider) || (ref.read(syncProvider).status?.apiRev ?? 0) < lineTestApiRev) return;
    _checking = true;
    try {
      final connection = _connection, test = ref.read(leakProvider.notifier);
      _last = DateTime.now();
      // Null: the person runs one themselves, or the connection changed under it, which plans the next.
      Future<LeakState?> run() async {
        final r = await test.check();
        return ref.mounted && connection == _connection ? r : null;
      }

      Set<LeakCheck> leaks(LeakState s) => {for (final MapEntry(:key, :value) in s.answers.entries) if (value.verdict == LeakVerdict.leak) key};
      var result = await run();
      if (result == null) return;
      var found = leaks(result);
      if (found.isNotEmpty) {
        await Future<void>.delayed(confirm);
        if (!ref.mounted || connection != _connection) return;
        result = await run();
        if (result == null) return;
        found = found.intersection(leaks(result));
        if (found.isEmpty) return; // two tests that disagree say nothing
      }
      if (found.isEmpty) {
        test.show(result);
        if (_told.every((k) => const {LeakVerdict.safe, LeakVerdict.byRule}.contains(result!.answers[k]?.verdict))) _forget();
        return;
      }
      if (_toldOf == result.tunnel && _told.containsAll(found) && DateTime.now().difference(_toldAt) < again) return test.show(result);
      test.keep(result);
      _told = found;
      _toldOf = result.tunnel;
      _toldAt = DateTime.now();
      final l = l10nFor(ref.read(prefsProvider).get(K.locale));
      final checks = ref.read(securityProvider);
      String text(LeakCheck k) => [
        leakReason(l, k),
        if (leakFix(k) case final fix? when checks.any((r) => r.check == fix && r.isOpen)) l.leakFixAdvice(leakFixName(l, fix)),
      ].join(' ');
      ref.read(noticesProvider.notifier).tell(Notice.leak, l.leakFound, [for (final k in LeakCheck.values) if (found.contains(k)) text(k)].join('\n'));
    } finally {
      _checking = false;
    }
  }

  void _forget() {
    _told = const {};
    _toldOf = '';
    ref.read(noticesProvider.notifier).takeBack(Notice.leak);
  }
}

final leakWatchProvider = NotifierProvider<LeakWatchNotifier, void>(LeakWatchNotifier.new);
