import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';
import '../domain/deep_link.dart';

const _links = MethodChannel('splitroute/links');

/// A link the app was opened with (Android: the manifest's filters hand it over; macOS: Info.plist's URL type), waiting for the person to say yes. Holds one at a
/// time; the shell shows what it asks for and clears it. Nothing is added from here: a link only asks.
class DeepLinkNotifier extends Notifier<LinkImport?> {
  @override
  LinkImport? build() {
    if (!isAndroid && !isMacOS) return null;
    // A link that arrives while the app runs: the platform pings, and the link is taken.
    _links.setMethodCallHandler((c) async {
      if (c.method == 'ping') await _take();
    });
    ref.onDispose(() => _links.setMethodCallHandler(null));
    // The link the app was started with.
    Future<void>.microtask(_take);
    return null;
  }

  Future<void> _take() async {
    final String? raw;
    try {
      raw = await _links.invokeMethod<String>('take');
    } on Exception {
      return;
    }
    if (raw == null || !ref.mounted) return;
    if (parseCommandLink(raw) case final cmd?) return ref.read(linkCommandProvider.notifier).set(cmd);
    final link = parseDeepLink(raw);
    if (link != null) state = link;
  }

  void clear() => state = null;
}

/// A command a link asked for ([parseCommandLink]), waiting for the shell to take it.
class LinkCommandNotifier extends Notifier<AppCommand?> {
  @override
  AppCommand? build() => null;
  void set(AppCommand c) => state = c;
  void clear() => state = null;
}

final linkCommandProvider = NotifierProvider<LinkCommandNotifier, AppCommand?>(LinkCommandNotifier.new);

final deepLinkProvider = NotifierProvider<DeepLinkNotifier, LinkImport?>(DeepLinkNotifier.new);
