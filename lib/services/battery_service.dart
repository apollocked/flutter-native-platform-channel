import 'package:flutter/services.dart';

class BatteryService {
  static const MethodChannel _methodChannel = MethodChannel(
    'samples.flutter.dev/battery',
  );
  static const EventChannel _eventChannel = EventChannel(
    'samples.flutter.dev/batteryStream',
  );

  static Future<int> getBatteryLevel() async {
    try {
      final int result = await _methodChannel.invokeMethod('getBatteryLevel');
      return result;
    } on PlatformException {
      return -1;
    }
  }

  static Stream<int> get batteryStream {
    return _eventChannel.receiveBroadcastStream().map((data) => data as int);
  }
}
