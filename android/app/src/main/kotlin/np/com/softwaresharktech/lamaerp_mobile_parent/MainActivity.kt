package np.com.softwaresharktech.lamaerp_mobile_parent

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

// The fingerprint box needs a fragment activity.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        PdfPages(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }
}
