import 'package:flutter/foundation.dart';

import 'app_colors.dart';

class AppLogger {
  static void success(String msg) => _log(LogColors.green, '✅ SUCCESS', msg);
  static void info(String msg) => _log(LogColors.blue, 'ℹ️ INFO', msg);
  static void warning(String msg) => _log(LogColors.yellow, '⚠️ WARNING', msg);
  static void error(String msg) => _log(LogColors.red, '❌ ERROR', msg);

  static void _log(String color, String tag, String msg) {
    if (kDebugMode) {
      debugPrint('$color$tag: $msg${LogColors.reset}');
    }
  }
}
