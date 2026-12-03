import 'dart:developer' as developer;

/// لاگر ساده و ساخت‌یافته برای RYVN
class RyvnLogger {
  static void info(String message, {String? tag}) {
    developer.log(message, name: tag ?? 'RYVN', level: 800);
  }

  static void warn(String message, {String? tag}) {
    developer.log(message, name: tag ?? 'RYVN', level: 900);
  }

  static void error(String message, {Object? error, StackTrace? stack, String? tag}) {
    developer.log(
      message,
      name: tag ?? 'RYVN',
      level: 1000,
      error: error,
      stackTrace: stack,
    );
  }

  static void debug(String message, {String? tag}) {
    developer.log(message, name: tag ?? 'RYVN', level: 500);
  }
}
