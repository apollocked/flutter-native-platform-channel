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
import android.bluetooth.BluetoothDevice

class MainActivity: FlutterFragmentActivity() {
    private val BATTERY_CHANNEL = "samples.flutter.dev/battery"
    private val BATTERY_EVENT_CHANNEL = "samples.flutter.dev/batteryStream"
    private val BIOMETRIC_CHANNEL = "com.example.app/biometrics"
    private val BLUETOOTH_CHANNEL = "com.example.practince/bluetooth"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getBatteryLevel") result.success(getBatteryLevel()) else result.notImplemented()
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BIOMETRIC_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "authenticateUser") showBiometricPrompt(result) else result.notImplemented()
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLUETOOTH_CHANNEL).setMethodCallHandler { call, result ->
            val bluetoothManager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
            val adapter = bluetoothManager.adapter
            when (call.method) {
                "checkBluetooth" -> result.success(adapter?.isEnabled == true)
                "getConnectedDeviceName" -> {
                    val gattDevices = bluetoothManager.getConnectedDevices(BluetoothProfile.GATT)
                    if (gattDevices.isNotEmpty()) {
                        result.success(gattDevices[0].name ?: "Unknown BLE Device")
                    } else {
                        var activeName = "No Device Connected"
                        adapter?.bondedDevices?.forEach { device ->
                            try {
                                val isConnected = device.javaClass.getMethod("isConnected").invoke(device) as Boolean
                                if (isConnected) activeName = device.name ?: "Unknown Device"
                            } catch (e: Exception) {}
                        }
                        result.success(activeName)
                    }
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var handler: Handler? = Handler(Looper.getMainLooper())
                private var runnable: Runnable? = null
                override fun onListen(a: Any?, e: EventChannel.EventSink?) {
                    runnable = object : Runnable {
                        override fun run() { e?.success(getBatteryLevel()); handler?.postDelayed(this, 5000) }
                    }
                    handler?.post(runnable!!)
                }
                override fun onCancel(a: Any?) { handler?.removeCallbacks(runnable!!) }
            }
        )
    }

    private fun showBiometricPrompt(result: MethodChannel.Result) {
        val executor = ContextCompat.getMainExecutor(this)
        val prompt = BiometricPrompt(this, executor, object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(res: BiometricPrompt.AuthenticationResult) { result.success(true) }
            override fun onAuthenticationError(c: Int, s: CharSequence) { result.error("AUTH_ERROR", s.toString(), null) }
        })
        val info = BiometricPrompt.PromptInfo.Builder().setTitle("Security").setNegativeButtonText("Cancel").build()
        prompt.authenticate(info)
    }

    private fun getBatteryLevel(): Int {
        val bm = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        return bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }
}