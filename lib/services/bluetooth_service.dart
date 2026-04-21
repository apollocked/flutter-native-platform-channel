import 'package:flutter/services.dart';

class BluetoothService {
  static const MethodChannel _channel = MethodChannel(
    'com.example.practince/bluetooth',
  );

  static Future<String> getConnectedDeviceName() async {
    try {
      final String name = await _channel.invokeMethod('getConnectedDeviceName');
      return name;
    } on PlatformException {
      return "Error fetching device";
    }
  }

  static Future<bool> isBluetoothOn() async {
    try {
      return await _channel.invokeMethod('checkBluetooth');
    } on PlatformException {
      return false;
    }
  }
}
