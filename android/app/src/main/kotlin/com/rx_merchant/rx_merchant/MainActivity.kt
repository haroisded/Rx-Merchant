package com.rx_merchant.rx_merchant

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // D-1, D-6: Flutter takes every Back (app.dart). Where nothing in the
    // app goes back, keep Android's own behaviour for a launcher's root:
    // move the app behind instead of finishing it, so an open cart stays.
    override fun popSystemNavigator(): Boolean = moveTaskToBack(true)

    // Opens an Android settings screen for the receipt printer section
    // (05-invoices-and-receipts section 5, States): "bluetooth" or "app".
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rx_merchant/settings")
            .setMethodCallHandler { call, result ->
                val intent = when (call.method) {
                    "bluetooth" -> Intent(Settings.ACTION_BLUETOOTH_SETTINGS)
                    "app" -> Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null),
                    )
                    else -> null
                }
                if (intent == null) {
                    result.notImplemented()
                } else {
                    startActivity(intent)
                    result.success(null)
                }
            }
    }
}
