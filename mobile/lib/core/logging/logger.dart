import 'package:flutter/foundation.dart';

/// App logger. Silent in release builds so user financial data can never reach
/// the device console. Never pass amounts or balances, even in debug.
class AppLogger {
  new({bool? enabled, void Function(String line)? sink})
    : _enabled = enabled ?? !kReleaseMode,
      _sink = sink ?? debugPrint;

  final bool _enabled;
  final void Function(String line) _sink;

  void debug(String message) => _write('D', message);

  void warn(String message) => _write('W', message);

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    _write('E', error == null ? message : '$message: $error');
    if (stackTrace != null) _write('E', stackTrace.toString());
  }

  void _write(String level, String message) {
    if (_enabled) _sink('[PACE/$level] $message');
  }
}

final AppLogger log = AppLogger();
