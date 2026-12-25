import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';

const _files = MethodChannel('splitroute/files');

/// Files the system asked the app to open (a double click in Finder, "Open with" or a share on Android), by path, waiting for the shell
/// to offer them and clear them. Nothing is added from here. On Android they are copies in the app's cache, deleted after the import.
class OpenedFilesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    if (!isMacOS && !isAndroid) return const [];
    // Files that arrive while the app runs: the platform pings, and they are taken.
    _files.setMethodCallHandler((c) async {
      if (c.method == 'ping') await _take();
    });
    ref.onDispose(() => _files.setMethodCallHandler(null));
    // The files the app was started with.
    Future<void>.microtask(_take);
    return const [];
  }

  Future<void> _take() async {
    final List<String>? paths;
    try {
      paths = await _files.invokeListMethod<String>('take');
    } on Exception {
      return;
    }
    if (ref.mounted && paths != null && paths.isNotEmpty) add(paths);
  }

  void add(List<String> paths) => state = [...state, ...paths];

  void clear() => state = const [];
}

final openedFilesProvider = NotifierProvider<OpenedFilesNotifier, List<String>>(OpenedFilesNotifier.new);
