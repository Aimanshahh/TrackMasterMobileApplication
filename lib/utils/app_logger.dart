import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Centralized logger for the entire app.
///
/// Rules:
///  - Use [AppLogger] everywhere instead of print() or debugPrint().
///  - All log output is automatically silenced in release builds.
///  - Never call logger methods directly from Services — logging in
///    the network layer is handled by [ApiService]'s Dio interceptor.
class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    filter: _DebugOnlyFilter(),
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 80,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  /// Informational message — normal flow.
  static void i(String message) => _logger.i(message);

  /// Debug message — detailed internal state.
  static void d(String message) => _logger.d(message);

  /// Warning — something unexpected but recoverable.
  static void w(String message) => _logger.w(message);

  /// Error — with optional [error] object and [stackTrace].
  static void e(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}

/// Custom [LogFilter] that only allows log output in debug mode.
/// In release builds every log call is a no-op.
class _DebugOnlyFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) => kDebugMode;
}
