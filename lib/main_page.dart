import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  static const batteryChannel = MethodChannel('samples.flutter.dev/battery');
  static const batteryEventChannel = EventChannel(
    'samples.flutter.dev/batteryStream',
  );
  static const biometricChannel = MethodChannel('com.example.app/biometrics');
  static const bluetoothChannel = MethodChannel(
    'com.example.practince/bluetooth',
  );

  String _authStatus = "Not Authenticated";
  String _bluetoothDevice = "No Device Connected";

  Stream<int> get batteryStream {
    return batteryEventChannel.receiveBroadcastStream().map(
      (data) => data as int,
    );
  }

  Future<void> _authenticate() async {
    try {
      final bool success = await biometricChannel.invokeMethod(
        'authenticateUser',
      );
      setState(() {
        _authStatus = success ? "Authenticated ✅" : "Failed ❌";
      });
    } on PlatformException catch (e) {
      setState(() => _authStatus = "Error: ${e.message}");
    }
  }

  Future<void> _refreshBluetooth() async {
    try {
      final String name = await bluetoothChannel.invokeMethod(
        'getConnectedDeviceName',
      );
      setState(() => _bluetoothDevice = name);
    } catch (e) {
      setState(() => _bluetoothDevice = "Error fetching device");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Native System Methods")),
      body: Center(
        child: StreamBuilder<int>(
          stream: batteryStream,
          builder: (context, snapshot) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Battery Level: ${snapshot.data ?? "--"}%',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),

                const Divider(),
                const SizedBox(height: 20),

                Text(_authStatus, style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _authenticate,
                  child: const Text('Unlock Biometrics'),
                ),

                const SizedBox(height: 40),
                const Divider(),
                const SizedBox(height: 20),

                Text(
                  "Bluetooth: $_bluetoothDevice",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _refreshBluetooth,
                  child: const Text('Refresh Bluetooth'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
