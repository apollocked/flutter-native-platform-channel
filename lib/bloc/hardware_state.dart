class HardwareState {
  final int batteryLevel;
  final String authStatus;
  final String bluetoothDevice;
  final bool isProcessing;

  HardwareState({
    required this.batteryLevel,
    required this.authStatus,
    required this.bluetoothDevice,
    required this.isProcessing,
  });

  factory HardwareState.initial() {
    return HardwareState(
      batteryLevel: 0,
      authStatus: "Not Authenticated",
      bluetoothDevice: "No Device Connected",
      isProcessing: false,
    );
  }

  HardwareState copyWith({
    int? batteryLevel,
    String? authStatus,
    String? bluetoothDevice,
    bool? isProcessing,
  }) {
    return HardwareState(
      batteryLevel: batteryLevel ?? this.batteryLevel,
      authStatus: authStatus ?? this.authStatus,
      bluetoothDevice: bluetoothDevice ?? this.bluetoothDevice,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}
