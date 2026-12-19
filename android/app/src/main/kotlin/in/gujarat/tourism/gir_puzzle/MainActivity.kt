package `in`.gujarat.tourism.gir_puzzle

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Test rebuild only: the original kiosk lock (boot start, watchdog, device
// owner, home screen) is not included.
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gir_puzzle/kiosk")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isDeviceOwner" -> result.success(false)
                    "release" -> result.success(null)
                    "quit" -> { finishAndRemoveTask(); result.success(null) }
                    else -> result.notImplemented()
                }
            }
    }
}
