package id.rakpenuh.rakpenuh

import android.content.ActivityNotFoundException
import android.content.Intent
import android.speech.RecognizerIntent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Membuka pengenal suara bawaan HP. Tidak perlu izin mikrofon,
// karena yang merekam adalah aplikasi pengenal suara itu sendiri.
class MainActivity : FlutterActivity() {
    private var tunggu: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rakpenuh/suara")
            .setMethodCallHandler { call, result ->
                if (call.method != "dengar") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                    putExtra(
                        RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                        RecognizerIntent.LANGUAGE_MODEL_FREE_FORM,
                    )
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE, "id-ID")
                    putExtra(RecognizerIntent.EXTRA_PROMPT, "Sebutkan nama barang")
                }
                tunggu?.success(null)
                tunggu = result
                try {
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, KODE)
                } catch (e: ActivityNotFoundException) {
                    tunggu = null
                    result.success(null)
                }
            }
    }

    @Deprecated("Masih dipakai untuk pengenal suara")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != KODE) return
        val teks = if (resultCode == RESULT_OK) {
            data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull()
        } else {
            null
        }
        tunggu?.success(teks)
        tunggu = null
    }

    companion object {
        private const val KODE = 4107
    }
}
