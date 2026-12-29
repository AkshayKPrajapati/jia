class AppLogger {
  static const String reset = '\x1B[0m';

  static const String green = '\x1B[32m';
  static const String red = '\x1B[31m';
  static const String yellow = '\x1B[33m';
  static const String blue = '\x1B[34m';
  static const String cyan = '\x1B[36m';

  static void success(String message) {
    print('$green[ SUCCESS ] $message$reset');
  }

  static void error(String message) {
    print('$red[ ERROR ] $message$reset');
  }

  static void warning(String message) {
    print('$yellow[ WARNING ] $message$reset');
  }

  static void info(String message) {
    print('$blue[ INFO ] $message$reset');
  }

  static void debug(String message) {
    print('$cyan[ DEBUG ] $message$reset');
  }
}
