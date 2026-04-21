import 'package:flutter/services.dart';

class BiometricService {
  static const MethodChannel _channel = MethodChannel(
    'com.example.app/biometrics',
  );

  static Future<bool> authenticate() async {
    try {
      final bool success = await _channel.invokeMethod('authenticateUser');
      return success;
    } on PlatformException {
      return false;
    }
  }
}
