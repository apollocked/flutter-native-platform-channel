import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/battery_service.dart';
import '../../services/biometric_service.dart';
import '../../services/bluetooth_service.dart';
import 'hardware_event.dart';
import 'hardware_state.dart';

class HardwareBloc extends Bloc<HardwareEvent, HardwareState> {
  StreamSubscription? _batterySubscription;

  HardwareBloc() : super(HardwareState.initial()) {
    on<InitializeHardware>((event, emit) {
      _batterySubscription?.cancel();
      _batterySubscription = BatteryService.batteryStream.listen(
        (level) => add(BatteryUpdated(level)),
      );
      add(BluetoothRefreshRequested());
    });

    on<BatteryUpdated>((event, emit) {
      emit(state.copyWith(batteryLevel: event.level));
    });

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
