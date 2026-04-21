import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_channel_methods/bloc/hardware_bloc.dart';
import 'package:flutter_native_channel_methods/bloc/hardware_event.dart';
import 'package:flutter_native_channel_methods/bloc/hardware_state.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HardwareBloc()..add(InitializeHardware()),
      child: const MainView(),
    );
  }
}

class MainView extends StatelessWidget {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Hardware Manager"), centerTitle: true),
      body: BlocBuilder<HardwareBloc, HardwareState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                if (state.isProcessing)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16.0),
                    child: LinearProgressIndicator(),
                  ),

                // Battery Status
                _buildHardwareTile(
                  title: "Battery Level",
                  value: "${state.batteryLevel}%",
                  icon: Icons.battery_charging_full,
                  color: Colors.green,
                ),

                // Biometric Status
                _buildHardwareTile(
                  title: "Biometrics",
                  value: state.authStatus,
                  icon: Icons.fingerprint,
                  color: Colors.blue,
                  onAction: () =>
                      context.read<HardwareBloc>().add(AuthenticateRequested()),
                  actionIcon: Icons.lock_open,
                ),

                // Bluetooth Status
                _buildHardwareTile(
                  title: "Bluetooth Device",
                  value: state.bluetoothDevice,
                  icon: Icons.bluetooth,
                  color: Colors.indigo,
                  onAction: () => context.read<HardwareBloc>().add(
                    BluetoothRefreshRequested(),
                  ),
                  actionIcon: Icons.refresh,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHardwareTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onAction,
    IconData? actionIcon,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
        trailing: onAction != null
            ? IconButton(
                icon: Icon(actionIcon ?? Icons.arrow_forward),
                onPressed: onAction,
              )
            : null,
      ),
    );
  }
}
