import 'dart:async';

import 'package:flutter/services.dart';
import '../core/platform.dart';
import '../domain/auto_connect.dart' show NetworkNow;
import '../domain/hotkey.dart';

/// One item of the menu bar item's menu, or a separator. [id] comes back when it is chosen.
class TrayItem {
  const TrayItem(this.id, this.title, {this.enabled = true, this.checked = false, this.submenu, this.key = '', this.badge = ''})
      : separator = false,
        header = false;
  const TrayItem.separator()
      : id = '',
        title = '',
        enabled = false,
        checked = false,
        submenu = null,
        key = '',
        badge = '',
        separator = true,
        header = false;

  /// A title over the items that follow (a group's name); it cannot be chosen.
  const TrayItem.header(this.title)
      : id = '',
        enabled = false,
        checked = false,
        submenu = null,
        key = '',
        badge = '',
        separator = false,
        header = true;
  final String id, title, key;

  /// A short text at the item's far end (a server's delay).
  final String badge;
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
        'badge': badge,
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

  /// The Mac is on another network ([networkNow]). On Android it comes with the tile's taps, so that it can start the app.
  Stream<String> get network;

  /// The app is being quit (⌘Q, the menu, the dock); it must answer with [replyQuit].
  Stream<void> get quitRequests;

  /// [since] is when the connection came up (null while not connected): the menu's `stat.time` item counts from it, written into
  /// [timeTitle] at `{time}`. [speedView] puts the speeds beside the icon while connected, [timeView] the time.
  Future<void> setTray({required String icon, required String tooltip, required List<TrayItem> items, DateTime? since, DateTime? until, String timeTitle, bool speedView, bool timeView});

  /// The current speeds, already written out: [line] for the menu's `stat.speed` item, [up] and [down] for beside the icon.
  Future<void> setTraySpeed({required String line, required String up, required String down});
  Future<void> showWindow();
  Future<void> replyQuit(bool allow);

  /// Asks the system to quit the app (the menu's Quit): it comes back as a [quitRequests] event, like ⌘Q.
  Future<void> terminateApp();
  Future<bool> launchAtLogin();

  /// Null when it worked, else why not.
  Future<String?> setLaunchAtLogin(bool on);

  /// With an [id] it takes the place of the last one with that id, and [cancelNotice] can take it away.
  Future<void> notify(String title, String body, {String? id, String? link});
  Future<void> cancelNotice(String id);
  Future<void> requestNotifications();

  /// Android: whether another app's VPN is up. Connecting would end it.
  Future<bool> otherVpn();

  /// Whether the system looks every hour, with the app closed, for a subscription that is due (`D.subDue`) and starts the app for it.
  Future<void> setBackgroundUpdates(bool on);

  /// macOS: whether the system starts the app out of sight when the service blocks a threat with the app closed.
  Future<void> setThreatWake(bool on);

  /// The update the system started the app for is done: the app closes again, unless the person has opened it meanwhile.
  Future<void> endBackground();

  /// Has the system ask who is there, by fingerprint or face, with the device's password as the other way. True when it is its owner, and
  /// where the device has none of those set up (nothing is asked). [title] is what it asks with: on macOS, the end of "Split Route is
  /// trying to ..."; [detail] is a line under it, on Android.
  Future<bool> confirmOwner({required String title, required String detail});

  /// Copies a secret: clipboard histories and previews are told to leave it out.
  Future<void> copySecret(String text);

  /// Android: keeps the app's window out of screenshots, recordings and the list of recent apps. No other system here can promise it.
  Future<void> secureScreen(bool on);

  /// The text of every QR code in the image file at [path], or in the image on the clipboard when [path] is null. Null when there is
  /// no image to read (or no way to read one here); empty when the image holds no QR code.
  Future<List<String>?> readQr({String? path});

  /// Lets the person select a part of the screen (the app's window steps aside) and returns the text of every QR code in it: null when
  /// they cancelled. Throws [ScreenCaptureDenied] when the system does not let the app read the screen, a [PlatformException] when the
  /// capture failed.
  Future<List<String>?> readScreenQr();

  /// The network the device is on now, by what a rule can name it by here: its router (macOS), or its Wi-Fi's name and access point
  /// (Android, which first asks for the location permission it takes). Empty when there is none, null when it was refused.
  Future<NetworkHere?> currentNetwork();

  /// The network the device is on now, never asking the person anything.
  Future<NetworkNow> networkNow();

  /// Auto-connect or the pause was changed (saved in the preferences, which the system side reads): it tells of another network, and of
  /// the end of a pause, with the app closed too (Android; a Mac's app sees to both while it runs).
  Future<void> watchChanged();

  /// Replaces the system-wide shortcuts, by action: a press comes back as a [trayActions] event with the action's id. Returns the
  /// actions whose shortcut the system refused (another app has it).
  Future<Set<String>> setHotkeys(Map<String, Hotkey> keys);
}

typedef NetworkHere = ({String router, String ssid, String bssid});

/// The app has no permission to read the screen; the system has been asked for it.
class ScreenCaptureDenied implements Exception {
  const ScreenCaptureDenied();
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
  Future<void> setTray({required String icon, required String tooltip, required List<TrayItem> items, DateTime? since, DateTime? until, String timeTitle = '{time}', bool speedView = false, bool timeView = false}) =>
      _ch.invokeMethod('tray.set', {
        'icon': icon,
        'tooltip': tooltip,
        'items': [for (final i in items) i.toJson()],
        'sinceMs': since?.millisecondsSinceEpoch ?? 0,
        'untilMs': until?.millisecondsSinceEpoch ?? 0,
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
  Future<void> notify(String title, String body, {String? id, String? link}) => _ch.invokeMethod('notify', {'title': title, 'body': body, 'id': id, 'link': link});
  @override
  Future<void> cancelNotice(String id) => _ch.invokeMethod('notify.cancel', id);
  @override
  Future<void> requestNotifications() => _ch.invokeMethod('notify.request');
  @override
  Future<bool> otherVpn() async => false;
  @override
  Future<void> setBackgroundUpdates(bool on) => _ch.invokeMethod('background.set', on);
  @override
  Future<void> setThreatWake(bool on) => _ch.invokeMethod('background.threats', on);
  @override
  Future<void> endBackground() => _ch.invokeMethod('background.end');
  @override
  Future<bool> confirmOwner({required String title, required String detail}) async => await _ch.invokeMethod<bool>('owner.confirm', {'title': title}) ?? false;
  @override
  Future<void> copySecret(String text) => _ch.invokeMethod('clipboard.secret', text);
  @override
  Future<void> secureScreen(bool on) async {}
  @override
  Future<List<String>?> readQr({String? path}) async => (await _ch.invokeMethod<List<Object?>>('qr.read', {'path': ?path}))?.cast<String>();
  @override
  Future<List<String>?> readScreenQr() async {
    try {
      return (await _ch.invokeMethod<List<Object?>>('qr.screen'))?.cast<String>();
    } on PlatformException catch (e) {
      if (e.code == 'denied') throw const ScreenCaptureDenied();
      rethrow;
    }
  }

  @override
  Future<NetworkHere?> currentNetwork() async => (router: await _ch.invokeMethod<String>('network.router') ?? '', ssid: '', bssid: '');

  @override
  Future<NetworkNow> networkNow() async => _networkNow(await _ch.invokeMapMethod<String, String>('network.now'));
  @override
  Future<void> watchChanged() async {}

  @override
  Future<Set<String>> setHotkeys(Map<String, Hotkey> keys) async => {
        ...?(await _ch.invokeMethod<List<Object?>>('hotkeys.set', [
          for (final e in keys.entries) {'id': e.key, 'key': e.value.key, 'mods': e.value.mods},
        ]))?.cast<String>(),
      };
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
  Future<void> setTray({required String icon, required String tooltip, required List<TrayItem> items, DateTime? since, DateTime? until, String timeTitle = '{time}', bool speedView = false, bool timeView = false}) async {}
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
  Future<void> notify(String title, String body, {String? id, String? link}) async {}
  @override
  Future<void> cancelNotice(String id) async {}
  @override
  Future<void> requestNotifications() async {}
  @override
  Future<bool> otherVpn() async => false;
  @override
  Future<void> setBackgroundUpdates(bool on) async {}
  @override
  Future<void> setThreatWake(bool on) async {}
  @override
  Future<void> endBackground() async {}
  @override
  Future<bool> confirmOwner({required String title, required String detail}) async => true;
  @override
  Future<void> copySecret(String text) => Clipboard.setData(ClipboardData(text: text));
  @override
  Future<void> secureScreen(bool on) async {}
  @override
  Future<List<String>?> readQr({String? path}) async => null;
  @override
  Future<List<String>?> readScreenQr() async => null;
  @override
  Future<NetworkHere?> currentNetwork() async => (router: '', ssid: '', bssid: '');
  @override
  Future<NetworkNow> networkNow() async => _networkNow(null);
  @override
  Future<void> watchChanged() async {}
  @override
  Future<Set<String>> setHotkeys(Map<String, Hotkey> keys) async => const {};
}

/// Android: the one-off notifications (the VPN's own is android_notification.dart's; the permission is asked when it connects).
class AndroidNative extends NoNative {
  static const _ch = MethodChannel('splitroute/core');

  @override
  Future<void> notify(String title, String body, {String? id, String? link}) async {
    try {
      await _ch.invokeMethod<void>('alert', {'title': title, 'text': body, 'id': id, 'link': link});
    } catch (_) {} // a notice is never worth an error
  }

  @override
  Future<void> cancelNotice(String id) async {
    try {
      await _ch.invokeMethod<void>('alert.cancel', id);
    } catch (_) {}
  }

  @override
  Future<void> setBackgroundUpdates(bool on) => _ch.invokeMethod('background.set', on);
  @override
  Future<void> setThreatWake(bool on) async {}
  @override
  Future<void> endBackground() => _ch.invokeMethod('background.end');
  @override
  Future<bool> confirmOwner({required String title, required String detail}) async => await _ch.invokeMethod<bool>('owner.confirm', {'title': title, 'detail': detail}) ?? false;
  @override
  Future<void> copySecret(String text) => _ch.invokeMethod('clipboard.secret', text);
  @override
  Future<void> secureScreen(bool on) => _ch.invokeMethod('screen.secure', on);

  @override
  Future<bool> otherVpn() async => await _ch.invokeMethod<bool>('vpnOther') ?? false;
  @override
  Future<NetworkNow> networkNow() async => _networkNow(await _ch.invokeMapMethod<String, String>('network.now'));
  @override
  Future<void> watchChanged() => _ch.invokeMethod('network.watch');

  @override
  Future<NetworkHere?> currentNetwork() async {
    final r = await _ch.invokeMapMethod<String, String>('wifi.current');
    return r == null ? null : (router: '', ssid: r['ssid'] ?? '', bssid: r['bssid'] ?? '');
  }
}

NetworkNow _networkNow(Map<String, String>? m) => (kind: m?['kind'] ?? '', key: m?['key'] ?? '', name: m?['name'] ?? '', id: m?['id'] ?? '');

NativeApi defaultNative() => isMacOS
    ? MethodChannelNative()
    : isAndroid
        ? AndroidNative()
        : NoNative();
