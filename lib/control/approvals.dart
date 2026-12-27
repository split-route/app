import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/services.dart' show nativeProvider;
import 'action.dart';

/// What came of a question.
enum Answer { yes, no, late, closed, gone }

/// A question on the screen: which program asks, and what for.
class Approval {
  Approval(this.client, this.ask);

  /// The name the program gave itself: nothing proves it.
  final String client;
  final Ask ask;
  final _answer = Completer<Answer>();
  bool get open => !_answer.isCompleted;
}

/// The questions of other programs, one at a time; the shell shows the state. No answer is a no.
class ApprovalsNotifier extends Notifier<Approval?> {
  static const patience = Duration(minutes: 2);
  final _waiting = <Approval>[];

  @override
  Approval? build() {
    ref.onDispose(() {
      for (final a in _waiting) {
        if (a.open) a._answer.complete(Answer.gone);
      }
    });
    return null;
  }

  /// What the person says. [gone]: the program left, so there is nobody to do it for.
  Future<Answer> ask(String client, Ask ask, {Future<void>? gone}) async {
    final a = Approval(client, ask);
    _waiting.add(a);
    if (_waiting.length == 1) _show();
    unawaited(gone?.then((_) => _end(a, Answer.gone)));
    return a._answer.future;
  }

  void _show() {
    final a = _waiting.firstOrNull;
    state = a;
    if (a == null) return;
    unawaited(ref.read(nativeProvider).showWindow());
    // From when it is shown: one that waits behind another keeps its whole time.
    final timer = Timer(patience, () => _end(a, Answer.late));
    unawaited(a._answer.future.whenComplete(timer.cancel));
  }

  void answer(Approval a, bool yes) => _end(a, yes ? Answer.yes : Answer.no);

  void _end(Approval a, Answer answer) {
    if (!a.open) return;
    a._answer.complete(answer);
    final shown = _waiting.firstOrNull == a;
    _waiting.remove(a);
    if (shown && ref.mounted) _show();
  }
}

final approvalsProvider = NotifierProvider<ApprovalsNotifier, Approval?>(ApprovalsNotifier.new);
