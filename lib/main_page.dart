import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  static const batteryChannel = MethodChannel('samples.flutter.dev/battery');
  static const eventChannel = EventChannel('samples.flutter.dev/batteryStream');

  // NEW: Biometric Channel
  static const biometricChannel = MethodChannel('com.example.app/biometrics');
  String _authStatus = "Not Authenticated";

  Stream<int> get eventStream {
    return eventChannel.receiveBroadcastStream().map((data) => data as int);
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
      setState(() {
        _authStatus = "Error: ${e.message}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Native Methods")),
      body: Center(
        child: StreamBuilder<int>(
          stream: eventStream,
          builder: (context, snapshot) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Battery Section
                Text(
                  'Battery: ${snapshot.data ?? "--"}%',
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 20),

                const Divider(),

                // Biometric Section
                const SizedBox(height: 20),
                Text(
                  _authStatus,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _authenticate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Check Biometrics'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
