package id.rakpenuh.rakpenuh

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

/// Menampilkan pengingat saat waktunya tiba.
class Pengingat : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        val id = intent.getIntExtra(ID, 0)
        val manajer = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) {
            manajer.createNotificationChannel(
                NotificationChannel(SALURAN, "Pengingat toko", NotificationManager.IMPORTANCE_DEFAULT),
            )
        }
        val buka = Intent(context, MainActivity::class.java).apply {
            putExtra(TUJUAN, intent.getStringExtra(TUJUAN))
            addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        }
        val ketuk = PendingIntent.getActivity(
            context,
            id,
            buka,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val pembuat = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(context, SALURAN)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val catatan = pembuat
            .setSmallIcon(context.applicationInfo.icon)
            .setContentTitle(intent.getStringExtra(JUDUL))
            .setContentText(intent.getStringExtra(ISI))
            .setContentIntent(ketuk)
            .setAutoCancel(true)
            .build()
        manajer.notify(id, catatan)
    }

    companion object {
        const val ID = "id"
        const val JUDUL = "judul"
        const val ISI = "isi"
        const val TUJUAN = "tujuan"
        private const val SALURAN = "pengingat"
    }
}
