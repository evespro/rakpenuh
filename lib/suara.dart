import 'package:flutter/services.dart';

const _saluran = MethodChannel('rakpenuh/suara');

/// Membuka pengenal suara bawaan HP dan mengembalikan kata-kata yang terdengar.
/// Kosong kalau dibatalkan atau HP tidak punya pengenal suara.
Future<String?> dengarkan() async {
  try {
    final hasil = await _saluran.invokeMethod<String>('dengar');
    final teks = hasil?.trim() ?? '';
    if (teks.isEmpty) return null;
    return teks[0].toUpperCase() + teks.substring(1);
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}
