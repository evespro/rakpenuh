package id.rakpenuh.rakpenuh

import android.Manifest
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.speech.RecognizerIntent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var tungguSuara: MethodChannel.Result? = null
    private var tungguIzin: MethodChannel.Result? = null
    private var saluranPengingat: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val pesan = flutterEngine.dartExecutor.binaryMessenger

        // Pengenal suara bawaan HP. Tidak perlu izin mikrofon,
        // karena yang merekam adalah aplikasi pengenal suara itu sendiri.
        MethodChannel(pesan, "rakpenuh/suara").setMethodCallHandler { call, result ->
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
                putExtra(RecognizerIntent.EXTRA_PROMPT, "Sebutkan nama")
            }
            tungguSuara?.success(null)
            tungguSuara = result
            try {
                @Suppress("DEPRECATION")
                startActivityForResult(intent, KODE_SUARA)
            } catch (e: ActivityNotFoundException) {
                tungguSuara = null
                result.success(null)
            }
        }

        val pengingat = MethodChannel(pesan, "rakpenuh/pengingat")
        saluranPengingat = pengingat
        pengingat.setMethodCallHandler { call, result ->
            when (call.method) {
                "izin" -> mintaIzin(result)
                "jadwal" -> {
                    @Suppress("UNCHECKED_CAST")
                    val daftar = call.arguments as? List<Map<String, Any>> ?: emptyList()
                    jadwalkan(daftar)
                    result.success(null)
                }
                "tujuan" -> {
                    val tujuan = intent?.getStringExtra(Pengingat.TUJUAN)
                    intent?.removeExtra(Pengingat.TUJUAN)
                    result.success(tujuan)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val tujuan = intent.getStringExtra(Pengingat.TUJUAN) ?: return
        saluranPengingat?.invokeMethod("buka", tujuan)
    }

    private fun mintaIzin(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33 ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(true)
            return
        }
        tungguIzin?.success(false)
        tungguIzin = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), KODE_IZIN)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != KODE_IZIN) return
        val boleh = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        tungguIzin?.success(boleh)
        tungguIzin = null
    }

    /// Menghapus semua pengingat lama, lalu memasang yang baru.
    private fun jadwalkan(daftar: List<Map<String, Any>>) {
        val alarm = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val simpanan = getSharedPreferences("pengingat", Context.MODE_PRIVATE)
        val lama = simpanan.getStringSet("id", emptySet()) ?: emptySet()
        for (id in lama) {
            val pi = PendingIntent.getBroadcast(
                this,
                id.toInt(),
                Intent(this, Pengingat::class.java),
                PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
            )
            if (pi != null) {
                alarm.cancel(pi)
                pi.cancel()
            }
        }
        val baru = mutableSetOf<String>()
        for (p in daftar) {
            val id = (p["id"] as Number).toInt()
            val waktu = (p["waktu"] as Number).toLong()
            val isi = Intent(this, Pengingat::class.java).apply {
                putExtra(Pengingat.ID, id)
                putExtra(Pengingat.JUDUL, p["judul"] as String)
                putExtra(Pengingat.ISI, p["isi"] as String)
                putExtra(Pengingat.TUJUAN, p["tujuan"] as String)
            }
            val pi = PendingIntent.getBroadcast(
                this,
                id,
                isi,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            // Tidak harus tepat menit, supaya tidak perlu izin alarm khusus.
            alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, waktu, pi)
            baru.add(id.toString())
        }
        simpanan.edit().putStringSet("id", baru).apply()
    }

    @Deprecated("Masih dipakai untuk pengenal suara")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != KODE_SUARA) return
        val teks = if (resultCode == RESULT_OK) {
            data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull()
        } else {
            null
        }
        tungguSuara?.success(teks)
        tungguSuara = null
    }

    companion object {
        private const val KODE_SUARA = 4107
        private const val KODE_IZIN = 4108
    }
}
