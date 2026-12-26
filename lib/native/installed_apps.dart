import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';
import '../state/connections.dart' show bundleOf;

/// An app the apps rule can name: [id] is what the rule stores (the bundle's path on macOS, the package name on Android).
class InstalledApp {
  const InstalledApp(this.id, this.name, this.icon);
  final String id, name;

  /// A PNG, or null when the system gave none.
  final Uint8List? icon;
}

/// The installed app [program] (a path, or an Android package) belongs to.
InstalledApp? appOfProgram(List<InstalledApp> apps, String program) => apps.where((a) => program == a.id || program.startsWith('${a.id}/')).firstOrNull;

/// The apps installed, sorted by name: read by the native side each time the picker opens (an app installed since shows up). Only
/// where the apps rule is offered (`BuiltinRule.apps.offered`).
final installedAppsProvider = FutureProvider.autoDispose<List<InstalledApp>>((ref) async {
  // macOS answers on the app's own channel, Android on the core's (the engine that runs the VPN).
  final channel = MethodChannel(isMacOS ? 'splitroute/native' : 'splitroute/core');
  final list = await channel.invokeListMethod<Map<Object?, Object?>>('apps.list');
  if (list == null) throw StateError('the installed apps could not be read');
  return [for (final m in list) InstalledApp(m['id']! as String, m['name']! as String, m['icon'] as Uint8List?)];
});

/// This app: its package on Android (the `applicationId`), its bundle's path on macOS; null when it runs outside one.
final ownAppIdProvider = Provider<String?>((_) => isMacOS ? bundleOf(Platform.resolvedExecutable) : 'io.splitroute.app');

/// The apps traffic can come from, for their names and icons: the installed ones, and this one. The systems' lists leave this one out,
/// as no rule can name it.
final trafficAppsProvider = FutureProvider.autoDispose<List<InstalledApp>>((ref) async {
  final id = ref.watch(ownAppIdProvider);
  final own = id == null ? null : InstalledApp(id, 'Split Route', Uint8List.sublistView(await rootBundle.load('assets/app_icon.png')));
  if (!ref.mounted) return const [];
  // Its own row has its name even when the others can't be read.
  final others = await ref.watch(installedAppsProvider.future).catchError((_) => const <InstalledApp>[]);
  return [?own, ...others];
});
