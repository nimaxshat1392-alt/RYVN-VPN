import 'package:flutter/foundation.dart';
import 'logger.dart';

/// مدیریت مرکزی خطاها و جلوگیری از کرش کردن اپ
class GlobalErrorHandler {
  static void initialize() {
    FlutterError.onError = (FlutterErrorDetails details) {
      RyvnLogger.error(
        'FlutterError: ${details.exceptionAsString()}',
        error: details.exception,
        stack: details.stack,
      );
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      RyvnLogger.error('PlatformError: $error', error: error, stack: stack);
      return true; // جلوگیری از کرش
    };
  }
}
