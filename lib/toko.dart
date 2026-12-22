import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'gudang.dart';
import 'model.dart';

/// Isi toko yang sedang terbuka: barang, belanjaan, dan semua tindakan.
class Toko extends ChangeNotifier {
  Toko(this._gudang);

  final Gudang _gudang;
  final Map<int, Barang> _barang = {};
  final List<int> _urutan = [];
  final List<BarisJual> _keranjang = [];
  bool _sibuk = false;

  bool siap = false;
  bool sudahMulai = false;

  /// Petunjuk "tahan gambar" hanya muncul sampai pemilik mengetuk Mengerti.
  bool perluPetunjukTahan = true;

  /// Urutannya tetap selama aplikasi terbuka, supaya letak barang tidak
  /// berpindah-pindah saat jualan. Yang paling laku naik saat dibuka lagi.
  List<Barang> get barang => [
        for (final id in _urutan)
          if (_barang[id] != null) _barang[id]!,
      ];

  List<BarisJual> get keranjang => List.unmodifiable(_keranjang);
  int get total => _keranjang.fold(0, (n, b) => n + b.total);
  int get jumlahBarang => _keranjang.fold(0, (n, b) => n + b.jumlah);

  int jumlahDi(int? idBarang) {
    for (final b in _keranjang) {
      if (b.idBarang == idBarang && idBarang != null) return b.jumlah;
    }
    return 0;
  }

  Barang? cariId(int? id) => _barang[id];

  Future<void> buka() async {
    await _muat();
    _urutan.sort((a, b) {
      final beda = _barang[b]!.laku.compareTo(_barang[a]!.laku);
      return beda != 0 ? beda : a.compareTo(b);
    });
    sudahMulai = await _gudang.baca('sudah_mulai') == 'ya';
    perluPetunjukTahan = await _gudang.baca('petunjuk_tahan') != 'sudah';
    _keranjang
      ..clear()
      ..addAll(_bacaKeranjang(await _gudang.baca('keranjang')));
    siap = true;
    notifyListeners();
  }

  Future<void> selesaiMulai() async {
    await _gudang.tulis('sudah_mulai', 'ya');
    sudahMulai = true;
    notifyListeners();
  }

  Future<void> sudahPahamTahan() async {
    perluPetunjukTahan = false;
    notifyListeners();
    await _gudang.tulis('petunjuk_tahan', 'sudah');
  }

  // ---- belanjaan

  void tambah(Barang b) {
    final i = _keranjang.indexWhere((x) => x.idBarang == b.id);
    if (i < 0) {
      _keranjang.add(BarisJual.dari(b));
    } else {
      _keranjang[i] = _keranjang[i].denganJumlah(_keranjang[i].jumlah + 1);
    }
    _keranjangBerubah();
  }

  void kurangi(Barang b) {
    final i = _keranjang.indexWhere((x) => x.idBarang == b.id);
    if (i >= 0) ubahJumlah(i, _keranjang[i].jumlah - 1);
  }

  /// Jumlah nol berarti barisnya dihapus.
  void ubahJumlah(int baris, int jumlah) {
    if (baris < 0 || baris >= _keranjang.length) return;
    if (jumlah <= 0) {
      _keranjang.removeAt(baris);
    } else {
      _keranjang[baris] = _keranjang[baris].denganJumlah(jumlah);
    }
    _keranjangBerubah();
  }

  void tambahBarangLain(int harga) {
    _keranjang.add(BarisJual(nama: 'Barang lain', harga: harga));
    _keranjangBerubah();
  }

  void kosongkan() {
    _keranjang.clear();
    _keranjangBerubah();
  }

  /// Mengembalikan null kalau uangnya kurang, belanjaan kosong, atau
  /// penjualan yang sama sedang disimpan (tombol terketuk dua kali).
  Future<Penjualan?> bayar(int diterima) async {
    if (_sibuk || _keranjang.isEmpty || diterima < total) return null;
    _sibuk = true;
    try {
      final p = Penjualan(
        waktu: DateTime.now(),
        baris: List.of(_keranjang),
        diterima: diterima,
      );
      final id = await _gudang.catatJual(p);
      _keranjang.clear();
      await _simpanKeranjang();
      await _muat();
      notifyListeners();
      return p.denganId(id);
    } finally {
      _sibuk = false;
    }
  }

  /// Stok kembali seperti semula dan belanjaannya muncul lagi.
  Future<void> batalkan(Penjualan p) async {
    final id = p.id;
    if (id == null || _sibuk) return;
    _sibuk = true;
    try {
      await _gudang.batalkan(id);
      if (_keranjang.isEmpty) _keranjang.addAll(p.baris);
      await _simpanKeranjang();
      await _muat();
      notifyListeners();
    } finally {
      _sibuk = false;
    }
  }

  // ---- barang dan stok

  Future<void> simpanBarang(Barang b) async {
    final id = await _gudang.simpanBarang(b);
    await _muat();
    final baru = _barang[id];
    final i = _keranjang.indexWhere((x) => x.idBarang == id);
    if (i >= 0 && baru != null) {
      _keranjang[i] = BarisJual.dari(baru, jumlah: _keranjang[i].jumlah);
      await _simpanKeranjang();
    }
    notifyListeners();
  }

  Future<void> hapusBarang(int id) async {
    await _gudang.hapusBarang(id);
    _keranjang.removeWhere((x) => x.idBarang == id);
    await _simpanKeranjang();
    await _muat();
    notifyListeners();
  }

  Future<void> barangMasuk(int id, int jumlah) async {
    if (jumlah <= 0) return;
    await _gudang.barangMasuk(id, jumlah);
    await _muat();
    notifyListeners();
  }

  // ---- dalam

  Future<void> _muat() async {
    final semua = await _gudang.semuaBarang();
    _barang
      ..clear()
      ..addEntries([for (final b in semua) MapEntry(b.id!, b)]);
    _urutan.removeWhere((id) => !_barang.containsKey(id));
    for (final b in semua) {
      if (!_urutan.contains(b.id)) _urutan.add(b.id!);
    }
  }

  void _keranjangBerubah() {
    notifyListeners();
    // Disimpan supaya belanjaan tidak hilang kalau aplikasi tertutup sendiri.
    _simpanKeranjang().ignore();
  }

  Future<void> _simpanKeranjang() {
    return _gudang.tulis(
      'keranjang',
      jsonEncode([for (final b in _keranjang) b.keJson()]),
    );
  }

  List<BarisJual> _bacaKeranjang(String? teks) {
    if (teks == null) return [];
    try {
      return [
        for (final j in jsonDecode(teks) as List<dynamic>)
          BarisJual.dariJson(j as Map<String, dynamic>),
      ];
    } catch (_) {
      return [];
    }
  }
}

/// Membagikan [Toko] ke semua layar.
class LingkupToko extends InheritedNotifier<Toko> {
  const LingkupToko({super.key, required Toko toko, required super.child})
      : super(notifier: toko);

  /// Layar ikut digambar ulang saat isi toko berubah.
  static Toko lihat(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LingkupToko>()!.notifier!;

  /// Hanya untuk tindakan saat tombol diketuk.
  static Toko pakai(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LingkupToko>()!.notifier!;
}
