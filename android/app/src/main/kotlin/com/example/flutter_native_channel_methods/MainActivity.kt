package com.example.flutter_native_channel_methods 

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import android.content.Context
import android.os.BatteryManager
import android.os.Build
import android.os.Handler
import android.os.Looper

import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat

class MainActivity: FlutterFragmentActivity() {
    private val BATTERY_CHANNEL = "samples.flutter.dev/battery"
    private val EVENT_CHANNEL = "samples.flutter.dev/batteryStream"
    private val BIOMETRIC_CHANNEL = "com.example.app/biometrics" // NEW CHANNEL

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // 1. Battery Level Method Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getBatteryLevel") {
                val batteryLevel = getBatteryLevel()
                if (batteryLevel != -1) result.success(batteryLevel) 
                else result.error("UNAVAILABLE", "Battery level not available.", null)
            } else {
                result.notImplemented()
            }
        }

        // 2. Biometric Method Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BIOMETRIC_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "authenticateUser") {
                showBiometricPrompt(result)
            } else {
                result.notImplemented()
            }
        }

        // 3. Continuous Battery Stream Event Channel
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var handler: Handler? = Handler(Looper.getMainLooper())
                private var runnable: Runnable? = null

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    runnable = object : Runnable {
                        override fun run() {
                            events?.success(getBatteryLevel())
                            handler?.postDelayed(this, 5000)
                        }
                    }
                    handler?.post(runnable!!)
                }

                override fun onCancel(arguments: Any?) {
                    runnable?.let { handler?.removeCallbacks(it) }
                    runnable = null
                }
            }
        )
    }

    // Helper function for Biometrics
    private fun showBiometricPrompt(result: MethodChannel.Result) {
        val executor = ContextCompat.getMainExecutor(this)
        val biometricPrompt = BiometricPrompt(this, executor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                    super.onAuthenticationSucceeded(authResult)
                    result.success(true)
                }
                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    super.onAuthenticationError(errorCode, errString)
                    result.error("AUTH_ERROR", errString.toString(), null)
                }
                override fun onAuthenticationFailed() {
                    super.onAuthenticationFailed()
                    // We don't necessarily need to return a result on failure 
                    // as the user can try again immediately.
                }
            })

        val promptInfo = BiometricPrompt.PromptInfo.Builder()
            .setTitle("Biometric Login")
            .setSubtitle("Authenticate to continue")
            .setNegativeButtonText("Cancel")
            .build()

        biometricPrompt.authenticate(promptInfo)
    }

    private fun getBatteryLevel(): Int {
        val batteryManager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        return batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }
}