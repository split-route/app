import 'dart:io';

import 'package:flutter/services.dart';

import '../core/app_version.dart';
import '../core/platform.dart';
import 'daemon_link.dart' show androidSocketDir, defaultSocketPath;

/// Installs and removes the system service. The service is the Go program `splitrouted`, which does the work itself
/// (`splitrouted install` copies itself to a root-owned place and registers with launchd or systemd); this class only asks the OS for
/// the administrator's approval to run it.
class ServiceInstaller {
  ServiceInstaller({String? binary}) : _binary = binary;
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

  static const _engine = MethodChannel('splitroute/engine');

  /// Android: starts the engine inside the app (asking for the VPN permission when `ask`). Whether it started.
  static Future<bool> startEngine({bool ask = true}) async {
    if (androidSocketDir == null) return false;
    return await _engine.invokeMethod<bool>('start', {
          'ask': ask,
          'socket': defaultSocketPath(),
          'version': kAppVersion,
        }) ??
        false;
  }

  /// Runs `splitrouted <verb>` as root, after the OS asks the person. Returns why it failed, or null.
  Future<String?> _run(String verb) async {
    final bin = binary;
    if (bin == null) return 'missing';
    try {
      final ProcessResult r;
      if (isMacOS) {
        // AppleScript's own quoting: the path is ours and only a backslash or a quote needs escaping.
        String q(String s) => s.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
        r = await Process.run('/usr/bin/osascript', [
          '-e',
          'do shell script "\\"${q(bin)}\\" $verb" with administrator privileges',
        ]);
      } else if (isLinux) {
        r = await Process.run('pkexec', [bin, verb]);
      } else {
        return 'The service can not be installed on this system yet.';
      }
      if (r.exitCode == 0) return null;
      final err = '${r.stderr}'.trim();
      if (err.contains('User canceled') || err.contains('-128'))
        return 'canceled';
      return err.isEmpty ? 'exit ${r.exitCode}' : err.split('\n').last;
    } on ProcessException catch (e) {
      return e.message;
    }
  }

  /// Android has no service to install: this is the VPN permission and the engine's start (the engine lives and dies with the app).
  Future<String?> install() async {
    if (!isAndroid) return _run('install');
    try {
      return await startEngine() ? null : 'canceled';
    } on PlatformException catch (e) {
      return e.message ?? e.code;
    }
  }

  Future<String?> uninstall() async {
    if (!isAndroid) return _run('uninstall');
    await _engine.invokeMethod<void>('stop');
    return null;
  }
}
