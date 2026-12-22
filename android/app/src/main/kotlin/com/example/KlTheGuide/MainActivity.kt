package my.com.kltheguide

import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Opens the email app at its inbox (lib/data/services/mail_app_service.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kltheguide/mail_app")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canOpenMailApp" ->
                        result.success(mailAppIntent().resolveActivity(packageManager) != null)
                    "openMailApp" -> result.success(openMailApp())
                    else -> result.notImplemented()
                }
            }
    }

    /// The default email app's main screen (a chooser if there are several).
    private fun mailAppIntent(): Intent =
        Intent.makeMainSelectorActivity(Intent.ACTION_MAIN, Intent.CATEGORY_APP_EMAIL)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    private fun openMailApp(): Boolean =
        try {
            startActivity(mailAppIntent())
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
}
