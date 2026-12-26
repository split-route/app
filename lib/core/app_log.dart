import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/log_line.dart';

/// What the app itself printed and what broke in it, for the Logs page. Only in memory: it is gone when the app closes.
class AppLog extends ChangeNotifier {
  AppLog._();
  static final instance = AppLog._();
  static const _most = 200;

  final _lines = <LogLine>[];
  List<LogLine> get lines => List.unmodifiable(_lines);
  var _quiet = false;

  void add(String text, {LogLevel level = LogLevel.info}) {
    if (_quiet || text.trim().isEmpty) return;
    // The same again (a poll that fails every second) is one line, with its last time.
    if (_lines.lastOrNull?.text == text) _lines.removeLast();
    _lines.add(LogLine(text, level: level, at: DateTime.now()));
    if (_lines.length > _most) _lines.removeAt(0);
    scheduleMicrotask(notifyListeners); // something may be printed during a build
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }

  /// Starts keeping them; what was done with them before still is.
  void install() {
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      add(message ?? '');
      print(message, wrapWidth: wrapWidth);
    };
    final report = FlutterError.onError;
    FlutterError.onError = (details) {
      add('${details.exceptionAsString()}${_place(details.stack)}', level: LogLevel.error);
      _quiet = true; // the report is printed too, many lines of it
      try {
        report?.call(details);
      } finally {
        _quiet = false;
      }
    };
    final uncaught = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      add('$error${_place(stack)}', level: LogLevel.error);
      return uncaught?.call(error, stack) ?? false;
    };
  }

  static String _place(StackTrace? s) {
    final own = '${s ?? ''}'.split('\n').where((f) => f.contains('package:splitroute/')).firstOrNull;
    return own == null ? '' : '\n${own.trim()}';
  }
}
