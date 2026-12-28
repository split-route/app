import 'dart:async';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';
import '../domain/deep_link.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import 'app_state.dart';
import 'native_events.dart' show l10nFor;
import 'pause.dart';
import 'prefs.dart';
import 'server_risk.dart';
import 'services.dart';

const _channel = MethodChannel('splitroute/commands');

/// What other programs can have the app do: a link (`splitroute://connect`, see [parseCommandLink]) and, on macOS, the actions of the
/// Shortcuts app (Runner/AppShortcuts.swift), which come over a channel. Held by main(), so they work with the window closed.
class CommandsNotifier extends Notifier<void> {
  @override
  void build() {
    if (!isMacOS) return;
    _channel.setMethodCallHandler((c) async {
      final args = (c.arguments as Map?)?.cast<String, Object?>() ?? const {};
      switch (c.method) {
        case 'run':
          final action = AppAction.of(args['action'] as String? ?? '');
          if (action == null) return _l.commandUnknown;
          return run((action: action, name: '', minutes: args['minutes'] as int? ?? defaultPauseMinutes), id: args['id'] as String?);
        case 'status':
          return status();
        case 'servers':
          return [for (final s in await ref.read(serverRowsProvider.future)) {'id': s.id, 'name': s.name}];
        case 'profiles':
          return [for (final p in await ref.read(profileRowsProvider.future)) {'id': p.id, 'name': p.name}];
      }
      return null;
    });
    ref.onDispose(() => _channel.setMethodCallHandler(null));
    unawaited(_channel.invokeMethod<void>('ready').catchError((_) {}));
  }

  AppL10n get _l => l10nFor(ref.read(prefsProvider).get(K.locale));

  Map<String, Object> status() {
    final on = ref.read(connectionProvider).phase;
    return {
      'connected': on == Phase.on,
      'text': switch (on) {
        Phase.on => _l.trayConnectedTo(ref.read(serversProvider).selected?.name ?? ''),
        Phase.connecting => _l.trayConnecting,
        _ => _l.trayNotConnected,
      },
    };
  }

  /// Whether a link has to ask the person first: any web page can open one, and these take the protection away or move the traffic.
  bool asks(AppCommand c) {
    final p = ref.read(prefsProvider);
    return switch (c.action) {
      AppAction.disconnect => p.get(D.vpnOn) || p.get(D.pausedUntil) != 0,
      AppAction.toggle || AppAction.pause => p.get(D.vpnOn),
      AppAction.server || AppAction.profile => true,
      AppAction.open || AppAction.connect || AppAction.updateSubs || AppAction.test => false,
    };
  }

  /// The id and name of the server or profile that [c] names, whatever the case of its letters; null when there is none.
  Future<({String id, String name})?> target(AppCommand c, {String? id}) async {
    final all = c.action == AppAction.server
        ? [for (final s in await ref.read(serverRowsProvider.future)) (id: s.id, name: s.name)]
        : [for (final p in await ref.read(profileRowsProvider.future)) (id: p.id, name: p.name)];
    final name = c.name.toLowerCase();
    return all.where((x) => id != null ? x.id == id : cleanLinkName(x.name).toLowerCase() == name).firstOrNull;
  }

  /// Does it, and waits until it is done, half a minute at most (what the system gives a shortcut). Null when it worked, else why not.
  Future<String?> run(AppCommand c, {String? id}) async {
    final servers = ref.read(serversProvider.notifier);
    switch (c.action) {
      case AppAction.open:
        await ref.read(nativeProvider).showWindow();
        return null;
      case AppAction.connect:
        return _connect();
      case AppAction.disconnect:
        await ref.read(pauseProvider.notifier).end();
        await ref.read(connectionProvider.notifier).off();
        return null;
      case AppAction.toggle:
        return run((action: ref.read(prefsProvider).get(D.vpnOn) ? AppAction.disconnect : AppAction.connect, name: '', minutes: 0));
      case AppAction.pause:
        if (!ref.read(prefsProvider).get(D.vpnOn)) return _l.trayNotConnected;
        await ref.read(pauseProvider.notifier).pause(Duration(minutes: c.minutes.clamp(1, maxPauseMinutes)));
        return null;
      case AppAction.server:
        final s = await target(c, id: id);
        if (s == null) return _l.commandNoServer;
        await servers.select(s.id);
        return _asked;
      case AppAction.profile:
        final p = await target(c, id: id);
        if (p == null) return _l.commandNoProfile;
        await ref.read(prefsProvider.notifier).set(D.profile, p.id);
        return null;
      case AppAction.updateSubs:
        final subs = await ref.read(repoProvider).subscriptions();
        final failed = <String>[];
        await Future.wait([
          for (final s in subs) servers.updateSubscription(s.id).then((why) => why == null ? null : failed.add('${s.name}: $why')),
        ]).timeout(const Duration(seconds: 25), onTimeout: () => const []); // the rest goes on by itself
        return failed.isEmpty ? null : failed.join('\n');
      case AppAction.test:
        if (ref.read(connectionProvider).phase != Phase.on) return _l.trayNotConnected;
        unawaited(servers.test(all: true, connect: false)); // minutes, with many servers
        return null;
    }
  }

  /// The question in the app that what was asked for waits for.
  String? get _asked => ref.read(warpSetupProvider) != null ? _l.whyWarpSetup : (ref.read(unsafeServersProvider) != null ? _l.whyUnsafe : null);

  Future<String?> _connect() async {
    if ((await ref.read(serverRowsProvider.future)).isEmpty) return _l.whyNoServer;
    final phase = ref.read(connectionProvider).phase;
    final before = ref.read(syncProvider).pushes;
    if (phase == Phase.off || phase == Phase.failed) ref.read(connectionProvider.notifier).toggle();
    final watch = Stopwatch()..start();
    while (watch.elapsed < const Duration(seconds: 25)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      if (_asked case final why?) return why;
      final now = ref.read(connectionProvider);
      if (now.phase == Phase.on) return null;
      // A failure is this attempt's once the service has it. With no answer from the service (the app may just have started), after a while.
      if (now.phase == Phase.failed && (ref.read(syncProvider).pushes > before || watch.elapsed > const Duration(seconds: 5))) {
        return switch (now.error) {
          'service_down' => _l.whyServiceDown,
          'service_old' => _l.whyServiceOld,
          'no_server' => _l.whyNoServer,
          'needs_auth' => _l.whyNeedsAuth,
          'auth_refused' => _l.whyAuthRefused,
          _ => _l.pillFailed,
        };
      }
    }
    return _l.commandSlow;
  }
}

final commandsProvider = NotifierProvider<CommandsNotifier, void>(CommandsNotifier.new);
