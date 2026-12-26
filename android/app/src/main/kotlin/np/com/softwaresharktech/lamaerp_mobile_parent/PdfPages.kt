package np.com.softwaresharktech.lamaerp_mobile_parent

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.Executors

/** Draws PDF pages with Android's own PdfRenderer, for lib/core/files/pdf_screen.dart. */
class PdfPages(context: Context, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val cacheDir = context.cacheDir

    // PdfRenderer works on one page at a time, so everything runs on one background thread.
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val open = HashMap<Int, PdfRenderer>()
    private var lastId = 0

    init {
        MethodChannel(messenger, "lamaerp/pdf").setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "open" -> run(result) { openFile(call.arguments as ByteArray) }
            "draw" -> run(result) { draw(call.argument<Int>("id")!!, call.argument<Int>("page")!!, call.argument<Int>("width")!!) }
            "close" -> run(result) {
                open.remove(call.arguments as Int)?.close()
                null
            }
            else -> result.notImplemented()
        }
    }

    private fun run(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            try {
                val answer = work()
                main.post { result.success(answer) }
            } catch (e: Throwable) {
                // Also a password (SecurityException), and a page too big for the memory left.
                main.post { result.error("pdf", e.message, null) }
            }
        }
    }

    private fun openFile(bytes: ByteArray): Map<String, Any> {
        // PdfRenderer only reads from a file. Deleted straight away: it stays readable while open.
        val file = File.createTempFile("page", ".pdf", cacheDir)
        val descriptor = try {
            file.writeBytes(bytes)
            ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
        } finally {
            file.delete()
        }
        val renderer = try {
            PdfRenderer(descriptor)
        } catch (e: Throwable) {
            descriptor.close()
            throw e
        }
        val shapes = (0 until renderer.pageCount).map { i ->
            val page = renderer.openPage(i)
            val shape = page.height.toDouble() / page.width
            page.close()
            shape
        }
        lastId++
        open[lastId] = renderer
        return mapOf("id" to lastId, "shapes" to shapes)
    }

    private fun draw(id: Int, index: Int, width: Int): ByteArray {
        val page = open.getValue(id).openPage(index)
        try {
            val height = (width.toLong() * page.height / page.width).coerceIn(1, 6000).toInt()
            val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
            bitmap.eraseColor(Color.WHITE)
            page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
            val out = ByteArrayOutputStream()
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
            bitmap.recycle()
            return out.toByteArray()
        } finally {
            page.close()
        }
    }
}
