import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_channel_methods/bloc/hardware_event.dart';
import 'package:flutter_native_channel_methods/bloc/hardware_state.dart';
import 'package:flutter_native_channel_methods/services/battery_service.dart';
import 'package:flutter_native_channel_methods/services/biometric_service.dart';
import 'package:flutter_native_channel_methods/services/bluetooth_service.dart';

class HardwareBloc extends Bloc<HardwareEvent, HardwareState> {
  StreamSubscription? _batterySubscription;

  HardwareBloc() : super(HardwareState.initial()) {
    // Handle Initialization & Battery Stream
    on<InitializeHardware>((event, emit) {
      _batterySubscription?.cancel();
      _batterySubscription = BatteryService.batteryStream.listen(
        (level) => add(BatteryUpdated(level)),
      );
      add(BluetoothRefreshRequested());
    });

    // Handle Battery Updates from the Stream
    on<BatteryUpdated>((event, emit) {
      emit(state.copyWith(batteryLevel: event.level));
    });

    // Handle Biometric Authentication
    on<AuthenticateRequested>((event, emit) async {
      emit(state.copyWith(isProcessing: true));
      final bool success = await BiometricService.authenticate();
      emit(
        state.copyWith(
          authStatus: success ? "Authenticated ✅" : "Failed ❌",
          isProcessing: false,
        ),
      );
    });

    // Handle Bluetooth Refresh
    on<BluetoothRefreshRequested>((event, emit) async {
      emit(state.copyWith(isProcessing: true));
      final String name = await BluetoothService.getConnectedDeviceName();
      emit(state.copyWith(bluetoothDevice: name, isProcessing: false));
    });
  }

  @override
  Future<void> close() {
    _batterySubscription?.cancel();
    return super.close();
  }
}
