import 'dart:async';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';
import '../models/models.dart';
import 'app_state.dart';
import 'native_events.dart' show l10nFor;
import 'pause.dart';
import 'prefs.dart';
import 'services.dart';

const _core = MethodChannel('splitroute/core');

/// What Android's home screen widgets show, in the app's language: the state, the server, the profile, and the text of every state, since
/// the widget goes on without the app (HomeWidget.kt).
final homeWidgetDataProvider = Provider<Map<String, Object>>((ref) {
  final locale = ref.watch(prefsProvider.select((p) => p.get(K.locale)));
  final l = l10nFor(locale);
  final (phase, since) = ref.watch(connectionProvider.select((c) => (c.phase, c.since)));
  final server = ref.watch(serversProvider.select((s) => s.selected));
  final profiles = ref.watch(rulesProvider.select((s) => s.profiles));
  final profile = ref.watch(prefsProvider.select((p) => p.get(D.profile)));
  final paused = ref.watch(pauseProvider);
  return {
    'phase': switch (phase) { Phase.on => 'on', Phase.connecting => 'connecting', Phase.failed => 'failed', Phase.off => 'off' },
    'since': since?.millisecondsSinceEpoch ?? 0,
    'server': server?.name ?? '',
    'flag': server?.flag ?? '',
    // The saved profile, or the first when it was removed, as on Home.
    'profile': (profiles.where((x) => x.id == profile).firstOrNull ?? profiles.firstOrNull)?.name ?? '',
    'on': l.pillProtected,
    'connecting': l.trayConnecting,
    'failed': l.pillFailed,
    'off': l.trayNotConnected,
    // The end of a pause: the widget counts down to it by itself, in the text's %s.
    'until': paused?.millisecondsSinceEpoch ?? 0,
    'paused': l.homePaused,
    'pausedFor': l.pausedFor('%s'),
    'empty': l.addServers,
    'rtl': l.localeName == 'fa',
  };
});

/// Tells the widgets when something they show has changed. Held by main().
class HomeWidgetNotifier extends Notifier<void> {
  Map<String, Object>? _sent;

  @override
  void build() {
    if (!isAndroid) return;
    ref.listen(homeWidgetDataProvider, (_, _) => _send(), fireImmediately: true);
    ref.listen(serverRowsProvider.select((s) => s.hasValue), (_, _) => _send());
  }

  void _send() {
    // Not before the servers are read: the widget would say for a moment that there are none.
    if (!ref.read(serverRowsProvider).hasValue) return;
    final data = ref.read(homeWidgetDataProvider);
    if (mapEquals(data, _sent)) return;
    _sent = data;
    unawaited(_core.invokeMethod<void>('widget', data).catchError((_) {}));
  }
}

final homeWidgetProvider = NotifierProvider<HomeWidgetNotifier, void>(HomeWidgetNotifier.new);
