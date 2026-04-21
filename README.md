# Flutter Native Channel Methods

A professional Flutter project demonstrating communication between Dart and Native platforms (Android/Kotlin & iOS/Swift). This repository showcases how to access hardware-level information using **Method Channels** and **Event Channels** with a structured **BLoC** state management approach.

## 🚀 Features

- **Battery Tracking**: Real-time battery level monitoring using an `EventChannel` (Stream).
- **Biometric Authentication**: Secure system-level login using FaceID, TouchID, or Fingerprint sensors.
- **Bluetooth Status**: Retrieves the name of currently connected Bluetooth devices using native APIs.

## 🏗️ Architecture

The project follows a modular architecture to ensure separation of concerns:

- **Services Layer**: Pure Dart classes handling `MethodChannel` logic.
- **BLoC Layer**: Manages the application state and business logic.
- **UI Layer**: Reactive components that respond to state changes.

## 📱 Native Implementation

- **Android**: Implemented in `Kotlin` using `FlutterFragmentActivity` to support biometric prompts.
- **iOS**: Implemented in `Swift` using `LocalAuthentication` and `CoreBluetooth` frameworks.

## 🛠️ Setup & Permissions

### Android

Ensure the following permissions are in your `AndroidManifest.xml`:

- `USE_BIOMETRIC`
- `BLUETOOTH_CONNECT`
- `BLUETOOTH_SCAN`

### iOS

Add these keys to your `Info.plist`:

- `NSFaceIDUsageDescription`
- `NSBluetoothAlwaysUsageDescription`

## 💻 Getting Started

1. Clone the repository.
2. Run `flutter pub get`.
3. Ensure a physical device is connected (Bluetooth and Biometrics may not work on all emulators).
4. Run `flutter run`.

---

Built with ❤️ using Flutter & BLoC.

- Mohammed jammel - April 2026
