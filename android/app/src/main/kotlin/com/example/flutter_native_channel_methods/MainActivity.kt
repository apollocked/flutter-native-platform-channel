package com.example.flutter_native_channel_methods

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import android.content.Context
import android.os.BatteryManager
import android.os.Handler
import android.os.Looper
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile

class MainActivity: FlutterFragmentActivity() {
    private val BATTERY_CHANNEL = "samples.flutter.dev/battery"
    private val BATTERY_EVENT_CHANNEL = "samples.flutter.dev/batteryStream"
    private val BIOMETRIC_CHANNEL = "com.example.app/biometrics"
    private val BLUETOOTH_CHANNEL = "com.example.practince/bluetooth"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getBatteryLevel") {
                result.success(getBatteryLevel())
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BIOMETRIC_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "authenticateUser") {
                showBiometricPrompt(result)
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLUETOOTH_CHANNEL).setMethodCallHandler { call, result ->
            val bluetoothManager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
            when (call.method) {
                "checkBluetooth" -> result.success(bluetoothManager.adapter?.isEnabled == true)
                "getConnectedDeviceName" -> {
                    val connectedDevices = bluetoothManager.getConnectedDevices(BluetoothProfile.GATT)
                    result.success(if (connectedDevices.isNotEmpty()) connectedDevices[0].name ?: "Unknown" else "No Device Connected")
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var handler: Handler? = Handler(Looper.getMainLooper())
                private var runnable: Runnable? = null
                override fun onListen(args: Any?, events: EventChannel.EventSink?) {
                    runnable = object : Runnable {
                        override fun run() {
                            events?.success(getBatteryLevel())
                            handler?.postDelayed(this, 5000)
                        }
                    }
                    handler?.post(runnable!!)
                }
                override fun onCancel(args: Any?) {
                    runnable?.let { handler?.removeCallbacks(it) }
                }
            }
        )
    }

    private fun showBiometricPrompt(result: MethodChannel.Result) {
        val executor = ContextCompat.getMainExecutor(this)
        val prompt = BiometricPrompt(this, executor, object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(res: BiometricPrompt.AuthenticationResult) {
                super.onAuthenticationSucceeded(res)
                result.success(true)
            }
            override fun onAuthenticationError(code: Int, str: CharSequence) {
                super.onAuthenticationError(code, str)
                result.error("AUTH_ERROR", str.toString(), null)
            }
        })
        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle("Authentication Required")
            .setNegativeButtonText("Cancel")
            .build()
        prompt.authenticate(info)
    }

    private fun getBatteryLevel(): Int {
        val bm = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        return bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }
}