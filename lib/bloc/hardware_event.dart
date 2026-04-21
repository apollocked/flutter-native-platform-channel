abstract class HardwareEvent {}

class InitializeHardware extends HardwareEvent {}

class BatteryUpdated extends HardwareEvent {
  final int level;
  BatteryUpdated(this.level);
}

class AuthenticateRequested extends HardwareEvent {}

class BluetoothRefreshRequested extends HardwareEvent {}
