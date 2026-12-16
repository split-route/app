import 'dart:async';

import 'package:flutter/services.dart';
import '../core/platform.dart';

/// One item of the menu bar item's menu, or a separator. [id] comes back when it is chosen.
class TrayItem {
  const TrayItem(this.id, this.title, {this.enabled = true, this.checked = false, this.submenu, this.key = ''})
      : separator = false,
        header = false;
  const TrayItem.separator()
      : id = '',
        title = '',
        enabled = false,
        checked = false,
        submenu = null,
        key = '',
        separator = true,
        header = false;

  /// A title over the items that follow (a group's name); it cannot be chosen.
  const TrayItem.header(this.title)
      : id = '',
        enabled = false,
        checked = false,
        submenu = null,
        key = '',
        separator = false,
        header = true;
  final String id, title, key;
  final bool enabled, checked, separator, header;
  final List<TrayItem>? submenu;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'enabled': enabled,
        'checked': checked,
        'separator': separator,
        'header': header,
        'key': key,
        if (submenu != null) 'submenu': [for (final s in submenu!) s.toJson()],
      };
}

/// What only the operating system can do or say: the menu bar item, launch at login, notifications, sleep and wake, a change of
/// network, and the question of quitting. The macOS implementation is `NativeBridge` in Runner/AppDelegate.swift; elsewhere
/// nothing happens yet. Tests give a fake.
abstract interface class NativeApi {
  /// The id of a chosen menu item.
  Stream<String> get trayActions;

  /// `sleep` or `wake`.
  Stream<String> get power;

  /// The network the Mac is on changed (a new set of interfaces).
  Stream<String> get network;

  /// The app is being quit (⌘Q, the menu, the dock); it must answer with [replyQuit].
  Stream<void> get quitRequests;

  /// [since] is when the connection came up (null while not connected): the menu's `stat.time` item counts from it, written into
  /// [timeTitle] at `{time}`. [speedView] puts the speeds beside the icon while connected, [timeView] the time.
  Future<void> setTray({required String icon, required String tooltip, required List<TrayItem> items, DateTime? since, String timeTitle, bool speedView, bool timeView});

  /// The current speeds, already written out: [line] for the menu's `stat.speed` item, [up] and [down] for beside the icon.
  Future<void> setTraySpeed({required String line, required String up, required String down});
  Future<void> showWindow();
  Future<void> replyQuit(bool allow);

  /// Asks the system to quit the app (the menu's Quit): it comes back as a [quitRequests] event, like ⌘Q.
  Future<void> terminateApp();
  Future<bool> launchAtLogin();

  /// Null when it worked, else why not.
  Future<String?> setLaunchAtLogin(bool on);
  Future<void> notify(String title, String body);
  Future<void> requestNotifications();

  /// The text of every QR code in the image file at [path], or in the image on the clipboard when [path] is null. Null when there is
  /// no image to read (or no way to read one here); empty when the image holds no QR code.
  Future<List<String>?> readQr({String? path});
}

class MethodChannelNative implements NativeApi {
  MethodChannelNative() {
    _ch.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'tray.action':
          _tray.add(call.arguments as String);
        case 'power':
          _power.add(call.arguments as String);
        case 'network':
          _network.add(call.arguments as String);
        case 'quit.request':
          _quit.add(null);
      }
      return null;
    });
  }

  static const _ch = MethodChannel('splitroute/native');
  final _tray = StreamController<String>.broadcast();
  final _power = StreamController<String>.broadcast();
  final _network = StreamController<String>.broadcast();
  final _quit = StreamController<void>.broadcast();

  @override
  Stream<String> get trayActions => _tray.stream;
  @override
  Stream<String> get power => _power.stream;
  @override
  Stream<String> get network => _network.stream;
  @override
  Stream<void> get quitRequests => _quit.stream;

  @override
  Future<void> setTray({required String icon, required String tooltip, required List<TrayItem> items, DateTime? since, String timeTitle = '{time}', bool speedView = false, bool timeView = false}) =>
      _ch.invokeMethod('tray.set', {
        'icon': icon,
        'tooltip': tooltip,
        'items': [for (final i in items) i.toJson()],
        'sinceMs': since?.millisecondsSinceEpoch ?? 0,
        'timeTitle': timeTitle,
        'speedView': speedView,
        'timeView': timeView,
      });
  @override
  Future<void> setTraySpeed({required String line, required String up, required String down}) =>
      _ch.invokeMethod('tray.speed', {'line': line, 'up': up, 'down': down});
  @override
  Future<void> showWindow() => _ch.invokeMethod('window.show');
  @override
  Future<void> replyQuit(bool allow) => _ch.invokeMethod('quit.reply', allow);
  @override
  Future<void> terminateApp() => _ch.invokeMethod('quit.terminate');
  @override
  Future<bool> launchAtLogin() async => (await _ch.invokeMethod<bool>('login.get')) ?? false;
  @override
  Future<String?> setLaunchAtLogin(bool on) => _ch.invokeMethod<String>('login.set', on);
  @override
  Future<void> notify(String title, String body) => _ch.invokeMethod('notify', {'title': title, 'body': body});
  @override
  Future<void> requestNotifications() => _ch.invokeMethod('notify.request');
  @override
  Future<List<String>?> readQr({String? path}) async => (await _ch.invokeMethod<List<Object?>>('qr.read', {'path': ?path}))?.cast<String>();
}

/// Platforms with no native side yet (and tests): everything is a quiet no-op, and quitting needs no answer.
class NoNative implements NativeApi {
  @override
  Stream<String> get trayActions => const Stream.empty();
  @override
  Stream<String> get power => const Stream.empty();
  @override
  Stream<String> get network => const Stream.empty();
  @override
  Stream<void> get quitRequests => const Stream.empty();
  @override
  Future<void> setTray({required String icon, required String tooltip, required List<TrayItem> items, DateTime? since, String timeTitle = '{time}', bool speedView = false, bool timeView = false}) async {}
  @override
  Future<void> setTraySpeed({required String line, required String up, required String down}) async {}
  @override
  Future<void> showWindow() async {}
  @override
  Future<void> replyQuit(bool allow) async {}
  @override
  Future<void> terminateApp() async {}
  @override
  Future<bool> launchAtLogin() async => false;
  @override
  Future<String?> setLaunchAtLogin(bool on) async => null;
  @override
  Future<void> notify(String title, String body) async {}
  @override
  Future<void> requestNotifications() async {}
  @override
  Future<List<String>?> readQr({String? path}) async => null;
}

NativeApi defaultNative() => isMacOS ? MethodChannelNative() : NoNative();
