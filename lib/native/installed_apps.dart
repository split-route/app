import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';

/// An app the apps rule can name: [id] is what the rule stores (the bundle's path on macOS, the package name on Android).
class InstalledApp {
  const InstalledApp(this.id, this.name, this.icon);
  final String id, name;

  /// A PNG, or null when the system gave none.
  final Uint8List? icon;
}

/// The apps installed, sorted by name: read by the native side each time the picker opens (an app installed since shows up). Only
/// where the apps rule is offered (`BuiltinRule.apps.offered`).
final installedAppsProvider = FutureProvider.autoDispose<List<InstalledApp>>((ref) async {
  // macOS answers on the app's own channel, Android on the core's (the engine that runs the VPN).
  final channel = MethodChannel(isMacOS ? 'splitroute/native' : 'splitroute/core');
  final list = await channel.invokeListMethod<Map<Object?, Object?>>('apps.list');
  if (list == null) throw StateError('the installed apps could not be read');
  return [for (final m in list) InstalledApp(m['id']! as String, m['name']! as String, m['icon'] as Uint8List?)];
});
