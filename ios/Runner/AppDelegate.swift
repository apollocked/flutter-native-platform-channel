import UIKit
import Flutter
import LocalAuthentication
import CoreBluetooth

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, CBCentralManagerDelegate {
  
  var centralManager: CBCentralManager?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    let controller = window?.rootViewController as! FlutterViewController
    
    let batteryChannel = FlutterMethodChannel(name: "samples.flutter.dev/battery", binaryMessenger: controller.binaryMessenger)
    batteryChannel.setMethodCallHandler({ [weak self] (call, result) in
      if call.method == "getBatteryLevel" {
        self?.receiveBatteryLevel(result: result)
      } else {
        result(FlutterMethodNotImplemented)
      }
    })

    let biometricChannel = FlutterMethodChannel(name: "com.example.app/biometrics", binaryMessenger: controller.binaryMessenger)
    biometricChannel.setMethodCallHandler({ [weak self] (call, result) in
      if call.method == "authenticateUser" {
        self?.authenticateUser(result: result)
      } else {
        result(FlutterMethodNotImplemented)
      }
    })

    let bluetoothChannel = FlutterMethodChannel(name: "com.example.practince/bluetooth", binaryMessenger: controller.binaryMessenger)
    bluetoothChannel.setMethodCallHandler({ [weak self] (call, result) in
      if self?.centralManager == nil { self?.centralManager = CBCentralManager(delegate: self, queue: nil) }
      if call.method == "checkBluetooth" {
        result(self?.centralManager?.state == .poweredOn)
      } else if call.method == "getConnectedDeviceName" {
        let peripherals = self?.centralManager?.retrieveConnectedPeripherals(withServices: [])
        result(peripherals?.first?.name ?? "No Device Connected")
      } else {
        result(FlutterMethodNotImplemented)
      }
    })

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func centralManagerDidUpdateState(_ central: CBCentralManager) {}

  private func authenticateUser(result: @escaping FlutterResult) {
    let context = LAContext()
    context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Security access") { success, _ in
      DispatchQueue.main.async { result(success) }
    }
  }

  private func receiveBatteryLevel(result: FlutterResult) {
    let device = UIDevice.current
    device.isBatteryMonitoringEnabled = true
    result(Int(device.batteryLevel * 100))
  }
}