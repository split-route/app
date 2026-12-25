import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the system started the app only to update the subscriptions, with nothing on screen. False for good once a window or
/// screen shows. Set by main().
class BackgroundNotifier extends Notifier<bool> {
  BackgroundNotifier([this._start = false]);
  final bool _start;

  @override
  bool build() => _start;
  void shown() => state = false;
}

final backgroundProvider = NotifierProvider<BackgroundNotifier, bool>(BackgroundNotifier.new);
