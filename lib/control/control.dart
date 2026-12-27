import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:grpc/grpc.dart' show GrpcError;

import '../l10n/app_localizations.dart';
import '../link/daemon_link.dart' show LinkState;
import '../net/http.dart' show FetchError;
import '../state/app_state.dart';
import '../state/prefs.dart';
import '../state/services.dart';
import '../store/repository.dart' show StoreError;
import 'action.dart';
import 'approvals.dart';
import 'changes.dart';
import 'lookup.dart';
import 'routing_actions.dart';
import 'server_actions.dart';
import 'tool_actions.dart';
import 'undo.dart';

/// Everything another program can have the app do.
final controlActions = <ControlAction>[...serverActions, ...routingActions, ...toolActions];

/// Does what other programs ask for: checks it, asks the person when it is risky, does it, and waits for the service to take it.
class Control {
  Control(this._ref) {
    // Held for as long as this is: what the actions read is then up to date, with no page open to watch it.
    for (final p in <ProviderListenable<Object?>>[serverRowsProvider, subscriptionRowsProvider, profileRowsProvider, ruleRowsProvider, serversProvider, rulesProvider, connectionProvider]) {
      _ref.listen<Object?>(p, (_, _) {});
    }
    for (final p in <ProviderListenable<Object?>>[serverRowsProvider, subscriptionRowsProvider, profileRowsProvider, ruleRowsProvider, prefsProvider.select((p) => (p.get(D.vpnOn), p.get(D.selectedServer), p.get(D.autoGroup), p.get(D.profile)))]) {
      // After a change that runs: that one notes its own.
      _ref.listen<Object?>(p, (_, _) => unawaited(_alone(() => _look(_app))));
    }
    _ref.listen(undoProvider, (was, now) {
      if (now.undone != null && now.undone != was?.undone) _log.note(_app, 'undid the changes that keep_changes was not called for');
    });
    unawaited(_alone(() => _look(_app)));
  }
  final Ref _ref;

  /// Who did what no program asked for: the person, or the app by itself (a subscription's update).
  static const _app = 'the person or the app';
  ChangeLog get _log => _ref.read(changeLogProvider);
  Future<void> _look(String by) async {
    if (_ref.mounted) await _log.look(_ref, by);
  }

  static const undoAfter = Duration(seconds: 60);
  static final _byName = {for (final a in controlActions) a.name: a};

  Future<void> _last = Future.value();

  /// One change at a time: what each one changed is what is undone.
  Future<T> _alone<T>(Future<T> Function() work) {
    final done = _last.then((_) => work());
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }

  /// The language a question is asked in outside the app: the app's, or [english] as the command line is.
  AppL10n words({required bool english}) => lookupAppL10n(Locale(english ? 'en' : languageOf(_ref.pref(K.locale))));

  /// The answer, a text or JSON. Throws [ControlError] with why not. [gone] completes when the program that asks has left.
  /// [askThere] asks the person where they are, in that program; null when it can't, and then the app asks.
  Future<Object?> call(String name, Args args, {required String client, Future<void>? gone, Future<Answer?> Function(Ask ask)? askThere}) async {
    final action = _byName[name];
    if (action == null) throw ControlError('There is no action "$name".');
    try {
      if (action.private && !_ref.pref(K.controlPrivate)) {
        throw const ControlError('This shows which sites were visited. The person can allow it in the app: More > Agents and command line > Private activity.');
      }
      final plan = await action.prepare(_ref, args);
      if (plan.ask case final ask?) {
        final said = await askThere?.call(ask) ?? await _ref.read(approvalsProvider.notifier).ask(client, ask, gone: gone);
        if (said != Answer.yes) {
          _log.note(shownName(client), '$name: ${said == Answer.no ? 'declined by the person' : 'not answered'}');
          throw ControlError(switch (said) {
            Answer.late => 'timed_out: nobody answered within ${ApprovalsNotifier.patience.inMinutes} minutes, so nothing was changed. This is not a no: tell the person, and call it again when they are there.',
            Answer.closed => 'dismissed: the question was closed without an answer, so nothing was changed. Ask the person whether to try again.',
            Answer.gone => 'The program left before the person answered.',
            _ => 'declined: the person said no, so nothing was changed. Do not try again unless they ask for it.',
          });
        }
      }
      return action.reads ? await plan.run() : await _alone(() async {
        await _look(_app);
        try {
          return await _change(action, plan, args, approved: plan.ask != null);
        } finally {
          await _look('${shownName(client)}, $name');
        }
      });
    } on StoreError catch (e) {
      throw ControlError(e.message);
    } on FetchError catch (e) {
      throw ControlError(e.message);
    } on GrpcError catch (e) {
      throw ControlError(e.message ?? 'The service did not answer.');
    }
  }

  Future<Object?> _change(ControlAction action, Plan plan, Args args, {required bool approved}) async {
    final undo = _ref.read(undoProvider.notifier), sync = _ref.read(syncProvider.notifier).sync;
    final before = action.cuts ? await Checkpoint.take(_ref) : null;
    final worked = sync.state.error == null;
    final Object? answer;
    try {
      answer = await plan.run();
    } catch (_) {
      // Half done is not left behind.
      if (before != null && await undo.note(before)) undo.arm(Duration.zero);
      rethrow;
    }
    final changed = before != null && await undo.note(before);
    final up = _ref.read(syncProvider).link == LinkState.up;
    final refused = up ? await sync.flush() : null;
    if (refused != null) {
      if (changed && worked) {
        await undo.undo();
        throw ControlError('The service refused it, so it was undone: $refused');
      }
      throw ControlError('Saved, but the service refused it: $refused');
    }
    // The person who said yes is there to see what it did: only what nobody was asked about has to prove itself.
    final seconds = args['revert_after'] as int? ?? (approved ? 0 : undoAfter.inSeconds);
    if (changed && seconds == 0) undo.keep();
    if (changed && seconds > 0) undo.arm(Duration(seconds: seconds));
    return {
      'result': answer,
      if (changed && seconds > 0) 'undone_unless_kept': 'In $seconds seconds this is undone. Check that you still get through, then call keep_changes.',
      if (!up) 'note': 'Saved. The service is not running: it takes effect when it is.',
    };
  }
}

final controlProvider = Provider<Control>(Control.new);
