package `in`.aadha.shared_living

import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "in.aadha/share")
            .setMethodCallHandler { call, result ->
                if (call.method != "shareInvite") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val url = call.argument<String>("url")
                val message = call.argument<String>("message")
                if (url.isNullOrBlank()) {
                    result.error("INVALID_INVITE", "Invite URL is missing", null)
                    return@setMethodCallHandler
                }
                val sendIntent = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_TEXT, listOfNotNull(message, url).joinToString("\n"))
                }
                startActivity(Intent.createChooser(sendIntent, "Share private invite"))
                result.success(null)
            }
    }
}
