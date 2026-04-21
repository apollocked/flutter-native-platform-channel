import 'package:flutter/material.dart';
import 'package:flutter_native_channel_methods/services/battery_service.dart';
import 'package:flutter_native_channel_methods/services/biometric_service.dart';
import 'package:flutter_native_channel_methods/services/bluetooth_service.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  String _authStatus = "Not Authenticated";
  String _bluetoothDevice = "No Device Connected";

  Future<void> _handleAuth() async {
    final success = await BiometricService.authenticate();
    setState(() {
      _authStatus = success ? "Authenticated ✅" : "Failed ❌";
    });
  }

  Future<void> _handleBluetoothRefresh() async {
    final name = await BluetoothService.getConnectedDeviceName();
    setState(() {
      _bluetoothDevice = name;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Hardware Services")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Battery Section
            StreamBuilder<int>(
              stream: BatteryService.batteryStream,
              builder: (context, snapshot) {
                final level = snapshot.data ?? 0;
                return Card(
                  child: ListTile(
                    leading: Icon(
                      level > 20 ? Icons.battery_full : Icons.battery_alert,
                    ),
                    title: const Text("Battery Level"),
                    trailing: Text(
                      "$level%",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Biometric Section
            Card(
              child: ListTile(
                leading: const Icon(Icons.fingerprint),
                title: Text(_authStatus),
                trailing: IconButton(
                  icon: const Icon(Icons.lock_open),
                  onPressed: _handleAuth,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Bluetooth Section
            Card(
              child: ListTile(
                leading: const Icon(Icons.bluetooth),
                title: const Text("Connected Device"),
                subtitle: Text(_bluetoothDevice),
                trailing: IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _handleBluetoothRefresh,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
