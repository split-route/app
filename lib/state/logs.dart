import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/log_line.dart';
import '../domain/scrub.dart';
import 'rules.dart';
import 'servers.dart';
import 'services.dart';

class LogsState {
  const LogsState({this.lines = const [], this.loaded = false, this.failed = false});
  final List<LogLine> lines;
  final bool loaded;

  /// The service did not answer the last time it was asked; what it said before stays.
  final bool failed;
}

/// The service's last lines, asked for while a page shows them.
class LogsNotifier extends Notifier<LogsState> {
  List<String> _raw = const [], _cleared = const [];
  bool _busy = false;

  @override
  LogsState build() {
    final timer = Timer.periodic(const Duration(seconds: 2), (_) => unawaited(_poll()));
    ref.onDispose(timer.cancel);
    unawaited(Future.microtask(_poll));
    return const LogsState();
  }

  /// Hides the lines there are; the service keeps them.
  void clear() {
    _cleared = _raw;
    state = LogsState(loaded: state.loaded, failed: state.failed);
  }

  Future<void> _poll() async {
    final seen = WidgetsBinding.instance.lifecycleState;
    if (_busy || !ref.mounted || seen == AppLifecycleState.hidden || seen == AppLifecycleState.paused) return;
    _busy = true;
    try {
      final r = await ref.read(apiProvider).logs(), raw = r.lines.toList();
      if (!ref.mounted) return;
      final hidden = seenLines(_cleared, raw);
      _cleared = raw.sublist(0, hidden);
      _raw = raw;
      state = LogsState(lines: LogLine.parseAll(raw, [for (final t in r.atMs) t.toInt()]).sublist(hidden), loaded: true);
    } catch (_) {
      if (ref.mounted) state = LogsState(lines: state.lines, loaded: true, failed: true);
    } finally {
      _busy = false;
    }
  }
}

final logsProvider = NotifierProvider.autoDispose<LogsNotifier, LogsState>(LogsNotifier.new);

/// The names a person gave, or that came with a subscription: [scrub] can't tell them from other words.
final ownNamesProvider = Provider.autoDispose<List<String>>((ref) {
  final servers = ref.watch(serversProvider), rules = ref.watch(rulesProvider);
  return [for (final s in servers.servers) s.name, for (final s in servers.subscriptions) s.name, for (final r in rules.rules) r.name, for (final p in rules.profiles) p.name];
});

/// Line by line, so that a lone quote in one takes nothing of the next, and only the text: a time looks like an address.
String scrubLines(Iterable<LogLine> lines, List<String> names) => [for (final x in lines) x.withText(scrub(x.text, known: names))].join('\n');
