import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'background.dart' show backgroundProvider;
import 'services.dart' show nativeProvider;

/// Something wrong with the connection that the person wants to be told of, and [page], what a tap on it opens (see `noticePages`).
enum Notice {
  leak('leak', 'leak-test'),
  unsafeServer('unsafe_server', 'security'),
  serverDown('server_down', 'why'); // ConnectTile.kt has the id too

  const Notice(this.id, this.page);
  final String id, page;
}

typedef NoticeText = ({Notice notice, String title, String body});

/// Tells the person once, where they are: with the app on screen the shell shows what is held here in a dialog; else the system shows a
/// notification.
class NoticesNotifier extends Notifier<List<NoticeText>> {
  final _sent = <Notice>{}; // whose notification may still be there

  @override
  List<NoticeText> build() => const [];

  /// Whether the person has the app before them.
  bool get here {
    final life = WidgetsBinding.instance.lifecycleState;
    return !ref.read(backgroundProvider) && (life == null || life == AppLifecycleState.resumed);
  }

  void tell(Notice n, String title, String body) {
    if (here) {
      state = [for (final x in state) if (x.notice != n) x, (notice: n, title: title, body: body)];
      return;
    }
    _sent.add(n);
    unawaited(ref.read(nativeProvider).notify(title, body, id: n.id, link: 'splitroute://open?page=${n.page}'));
  }

  /// It is over, or no longer wanted.
  void takeBack(Notice n) {
    shown(n);
    if (_sent.remove(n)) unawaited(ref.read(nativeProvider).cancelNotice(n.id));
  }

  /// The dialog has it.
  void shown(Notice n) {
    if (state.any((x) => x.notice == n)) state = [for (final x in state) if (x.notice != n) x];
  }
}

final noticesProvider = NotifierProvider<NoticesNotifier, List<NoticeText>>(NoticesNotifier.new);
