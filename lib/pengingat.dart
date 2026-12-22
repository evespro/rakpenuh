import 'package:flutter/services.dart';

import 'model.dart';
import 'toko.dart';

/// Pengingat tutup toko dan jatuh tempo sales, memakai alarm bawaan Android.
/// Dijadwalkan ulang untuk 7 hari ke depan setiap aplikasi dibuka atau
/// ada perubahan, jadi tidak perlu berjalan terus di belakang.
abstract final class Pengingat {
  static const _saluran = MethodChannel('rakpenuh/pengingat');

  /// Meminta izin notifikasi (Android 13 ke atas). True kalau boleh.
  static Future<bool> mintaIzin() async {
    try {
      return await _saluran.invokeMethod<bool>('izin') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Daftar pengingat yang seharusnya ada, mulai [sekarang].
  static List<Map<String, Object>> daftar(Toko toko, DateTime sekarang) {
    final hasil = <Map<String, Object>>[];
    for (var d = 0; d < 7; d++) {
      final hari = DateTime(sekarang.year, sekarang.month, sekarang.day + d);
      final waktu = hari.add(Duration(minutes: toko.jamTutup));
      if (!waktu.isAfter(sekarang)) continue;
      if (kunciHari(hari) == toko.libur) continue;
      if (d == 0 && toko.tutupHariIni != null) continue;
      hasil.add({
        'id': 100 + d,
        'waktu': waktu.millisecondsSinceEpoch,
        'judul': 'Sudah jam ${jamTeks(toko.jamTutup)}',
        'isi': 'Saatnya tutup toko. Lihat hasil jualan hari ini.',
        'tujuan': 'tutup',
      });
    }
    for (final t in toko.tagihan) {
      final tempo = t.jatuhTempo;
      final id = t.id;
      if (t.lunas || tempo == null || id == null) continue;
      final waktu = DateTime(tempo.year, tempo.month, tempo.day, 8);
      if (!waktu.isAfter(sekarang)) continue;
      hasil.add({
        'id': 1000 + id,
        'waktu': waktu.millisecondsSinceEpoch,
        'judul': 'Bayar sales hari ini',
        'isi': '${t.sales}, Rp${rp(t.sisa)}',
        'tujuan': 'sales',
      });
    }
    return hasil;
  }

  static Future<void> jadwalkan(Toko toko) async {
    try {
      await _saluran.invokeMethod<void>('jadwal', daftar(toko, DateTime.now()));
    } on MissingPluginException {
      // Tes dan HP tanpa Android: tidak ada pengingat.
    } on PlatformException {
      // Gagal menjadwalkan tidak boleh mengganggu jualan.
    }
  }

  /// Layar yang diminta pengingat yang dipakai untuk membuka aplikasi.
  static Future<String?> tujuanAwal() async {
    try {
      return await _saluran.invokeMethod<String>('tujuan');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Pengingat diketuk saat aplikasi sudah terbuka.
  static void saatDiketuk(void Function(String tujuan) aksi) {
    _saluran.setMethodCallHandler((panggilan) async {
      if (panggilan.method == 'buka' && panggilan.arguments is String) {
        aksi(panggilan.arguments as String);
      }
    });
  }
}
