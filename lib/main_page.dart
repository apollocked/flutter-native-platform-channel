import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // Channels must match the native side strings exactly
  static const batteryChannel = MethodChannel('samples.flutter.dev/battery');
  static const EventChannel eventChannel = EventChannel(
    'samples.flutter.dev/batteryStream',
  );

  Stream<int> get eventStream {
    return eventChannel.receiveBroadcastStream().map((data) => data as int);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Battery Tracker")),
      body: Center(
        child: StreamBuilder<int>(
          stream: eventStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text("Error: ${snapshot.error}");
            if (!snapshot.hasData) return const CircularProgressIndicator();

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Current Battery Level:",
                  style: TextStyle(color: Colors.grey),
                ),
                Text(
                  '${snapshot.data}%',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      await batteryChannel.invokeMethod('getBatteryLevel');
                    } on PlatformException catch (e) {
                      debugPrint("Failed to get battery: ${e.message}");
                    }
                  },
                  child: const Text('Manual Refresh'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
