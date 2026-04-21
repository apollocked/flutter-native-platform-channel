import UIKit
import Flutter
import LocalAuthentication 

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    
    // --- Battery Channel ---
    let batteryChannel = FlutterMethodChannel(name: "samples.flutter.dev/battery",
                                              binaryMessenger: controller.binaryMessenger)
    batteryChannel.setMethodCallHandler({ [weak self] (call, result) in
      if call.method == "getBatteryLevel" {
        self?.receiveBatteryLevel(result: result)
      } else {
        result(FlutterMethodNotImplemented)
      }
    })

    // ---  Biometric Channel ---
    let biometricChannel = FlutterMethodChannel(name: "com.example.app/biometrics",
                                              binaryMessenger: controller.binaryMessenger)
    biometricChannel.setMethodCallHandler({ [weak self] (call, result) in
      if call.method == "authenticateUser" {
        self?.authenticateUser(result: result)
      } else {
        result(FlutterMethodNotImplemented)
      }
    })

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Helper function for Biometric Authentication
  private func authenticateUser(result: @escaping FlutterResult) {
    let context = LAContext()
    var error: NSError?

    // Check if the device is capable of biometric auth
    if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
        let reason = "Authenticate to access the app features."
        
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authenticationError in
            DispatchQueue.main.async {
                if success {
                    result(true)
                } else {
                    result(FlutterError(code: "AUTH_FAILED", message: "Authentication failed", details: nil))
                }
            }
        }
    } else {
        result(FlutterError(code: "UNAVAILABLE", message: "Biometrics not available", details: error?.localizedDescription))
    }
  }

  private func receiveBatteryLevel(result: FlutterResult) {
    let device = UIDevice.current
    device.isBatteryMonitoringEnabled = true
    if device.batteryState == .unknown {
      result(FlutterError(code: "UNAVAILABLE", message: "Battery level not available", details: nil))
    } else {
      result(Int(device.batteryLevel * 100))
    }
  }
}