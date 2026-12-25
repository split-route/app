import 'dart:io';

import 'package:flutter/services.dart';

import '../core/app_version.dart';
import '../core/platform.dart';
import 'daemon_link.dart' show androidSocketDir, defaultSocketPath;

/// Installs and removes the system service. The service is the Go program `splitrouted`, which does the work itself
/// (`splitrouted install` copies itself to a root-owned place and registers with launchd or systemd); this class only asks the OS for
/// the administrator's approval to run it.
class ServiceInstaller {
  ServiceInstaller({this._binary});
  final String? _binary;

  /// The program shipped with the app: next to the executable in `Resources` (macOS) or `lib` (Linux), or `SPLITROUTED` for a
  /// build run from source.
  String? get binary {
    final given = _binary ?? Platform.environment['SPLITROUTED'];
    if (given != null && File(given).existsSync()) return given;
    final exe = File(Platform.resolvedExecutable).parent.path;
    for (final c in [
      '$exe/../Resources/splitrouted', // macOS bundle
      '$exe/lib/splitrouted', // Linux bundle
      '$exe/splitrouted',
    ]) {
      if (File(c).existsSync()) return File(c).resolveSymbolicLinksSync();
    }
    return null;
  }

  bool get available => isAndroid || binary != null;

  /// The version of the program shipped with the app; null without one.
  Future<String?> version() async {
    final bin = isAndroid ? null : binary;
    if (bin == null) return null;
    try {
      final r = await Process.run(bin, ['version']);
      final v = '${r.stdout}'.trim();
      return r.exitCode == 0 && v.isNotEmpty ? v : null;
    } on ProcessException {
      return null;
    }
  }

  static const _core = MethodChannel('splitroute/core');

  /// Android: starts the core inside the app (asking for the VPN permission when `ask`). Whether it started.
  ///
  /// [vpn] false is proxy mode: no tunnel, so no VPN permission to ask for; the core runs as a foreground service all the same.
  static Future<bool> startCore({bool ask = true, bool apiOnly = false, bool vpn = true}) async {
    if (androidSocketDir == null) return false;
    return await _core.invokeMethod<bool>('start', {'ask': ask, 'api_only': apiOnly, 'vpn': vpn, 'socket': defaultSocketPath(), 'version': kAppVersion}) ?? false;
  }

  /// Android: starts the core again after the system ended it, and waits for its socket. Whether it is there.
  ///
  /// Before the VPN permission the core is a plain background service (no notification: there is no connection to show), and Android
  /// ends those once the app has been in the background a while, behind a file picker, say. The next call would find no socket.
  static Future<bool> reviveCore({required bool vpnOn, required bool vpn}) async {
    if (!await startCore(ask: false, apiOnly: !vpnOn, vpn: vpn)) return false;
    final socket = defaultSocketPath();
    for (var i = 0; i < 30; i++) {
      if (FileSystemEntity.typeSync(socket) != FileSystemEntityType.notFound) return true;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return false;
  }

  /// Android: whether a connection is up or coming up in the running core (false when the core is not running, or only serves its API).
  static Future<bool> vpnActive() async => await _core.invokeMethod<bool>('vpnActive') ?? false;

  /// Android: whether the VPN can start with no question (the permission is there, and no other VPN app has taken it).
  static Future<bool> vpnAllowed() async => await _core.invokeMethod<bool>('vpnAllowed') ?? false;

  /// Runs `splitrouted <verb>` as root, after the OS asks the person. Returns why it failed, or null.
  Future<String?> _run(String verb) async {
    final bin = binary;
    if (bin == null) return 'missing';
    try {
      final ProcessResult r;
      if (isMacOS) {
        // AppleScript's own quoting: the path is ours and only a backslash or a quote needs escaping.
        String q(String s) => s.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
        r = await Process.run('/usr/bin/osascript', ['-e', 'do shell script "\\"${q(bin)}\\" $verb" with administrator privileges']);
      } else if (isLinux) {
        r = await Process.run('pkexec', [bin, verb]);
      } else {
        return 'The service can not be installed on this system yet.';
      }
      if (r.exitCode == 0) return null;
      final err = '${r.stderr}'.trim();
      if (err.contains('User canceled') || err.contains('-128')) return 'canceled';
      return err.isEmpty ? 'exit ${r.exitCode}' : err.split('\n').last;
    } on ProcessException catch (e) {
      return e.message;
    }
  }

  /// Android: the system's own switches for this VPN, or null when they can't be read (the service isn't running). `alwaysOn` is
  /// Always-on VPN; `lockdown` is "Block connections without VPN", the only block that holds if Android ends the app.
  static Future<({bool alwaysOn, bool lockdown})?> systemVpnState() async {
    if (!isAndroid) return null;
    try {
      final m = await _core.invokeMapMethod<String, bool>('vpnState');
      if (m == null) return null;
      return (alwaysOn: m['alwaysOn'] ?? false, lockdown: m['lockdown'] ?? false);
    } on PlatformException {
      return null;
    }
  }

  /// Android: whether the system leaves this app out of battery optimization; null when it can't be read.
  static Future<bool?> batteryUnrestricted() async {
    if (!isAndroid) return null;
    try {
      return await _core.invokeMethod<bool>('batteryUnrestricted');
    } on PlatformException {
      return null;
    }
  }

  /// Android: opens the system's battery optimization list.
  static Future<void> openBatterySettings() async {
    if (!isAndroid) return;
    try {
      await _core.invokeMethod<void>('openBatterySettings');
    } on PlatformException {
      // No such screen on this phone: nothing to report.
    }
  }

  /// Android: opens the system's VPN settings.
  static Future<void> openSystemVpnSettings() async {
    if (!isAndroid) return;
    try {
      await _core.invokeMethod<void>('openVpnSettings');
    } on PlatformException {
      // No settings screen to open: nothing to report.
    }
  }

  /// Android has no service to install: this is the VPN permission and the core's start (the core lives and dies with the app).
  Future<String?> install() async {
    if (!isAndroid) return _run('install');
    try {
      return await startCore() ? null : 'canceled';
    } on PlatformException catch (e) {
      return e.message ?? e.code;
    }
  }

  Future<String?> uninstall() async {
    if (!isAndroid) return _run('uninstall');
    await _core.invokeMethod<void>('stop');
    return null;
  }
}
