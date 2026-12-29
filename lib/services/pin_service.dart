import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinService {
  static const _storage = FlutterSecureStorage();

  static const String _pinKey = 'diary_app_pin';

  static Future<String?> getPin() async {
    return await _storage.read(key: _pinKey);
  }

  static Future<void> savePin(String pin) async {
    await _storage.write(key: _pinKey, value: pin);
  }

  static Future<bool> verifyPin(String pin) async {
    final savedPin = await getPin();
    return savedPin == pin;
  }

  static Future<void> removePin() async {
    await _storage.delete(key: _pinKey);
  }
}
