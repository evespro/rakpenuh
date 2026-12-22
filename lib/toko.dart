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

  /// Kredit setiap pelanggan, yang terbaru di atas.
  List<SaldoPelanggan> pelanggan = [];

  /// Nota sales, yang belum lunas dan paling dekat jatuh temponya di atas.
  List<Tagihan> tagihan = [];

  /// Jam tutup dalam menit sejak tengah malam. 21.00 = 1260.
  int jamTutup = 21 * 60;

  /// Tanggal (kunciHari) yang ditandai tidak jualan.
  String? libur;

  /// Catatan tutup hari ini, kosong kalau toko belum ditutup.
  TutupHari? tutupHariIni;

  bool sudahTanyaPengingat = false;

  /// Dipanggil setiap ada perubahan yang memengaruhi pengingat.
  void Function(Toko toko)? saatJadwalBerubah;

  /// Layar yang perlu dibuka, misalnya dari pengingat: 'tutup' atau 'sales'.
  String? tujuan;

  void bukaLayar(String t) {
    tujuan = t;
    notifyListeners();
  }

  void tujuanSelesai() => tujuan = null;

  int get totalKreditPelanggan =>
      pelanggan.fold(0, (n, p) => n + (p.saldo > 0 ? p.saldo : 0));
  int get totalKeSales =>
      tagihan.fold(0, (n, t) => n + (t.lunas ? 0 : t.sisa));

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
    sudahTanyaPengingat = await _gudang.baca('tanya_pengingat') == 'sudah';
    jamTutup = int.tryParse(await _gudang.baca('jam_tutup') ?? '') ?? 21 * 60;
    libur = await _gudang.baca('libur');
    tutupHariIni = await _gudang.tutupTanggal(kunciHari(DateTime.now()));
    await _muatKredit();
    await _muatTagihan();
    _keranjang
      ..clear()
      ..addAll(_bacaKeranjang(await _gudang.baca('keranjang')));
    siap = true;
    notifyListeners();
    saatJadwalBerubah?.call(this);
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
  /// Dengan [idPelanggan], kekurangannya dicatat sebagai kredit.
  Future<Penjualan?> bayar(int diterima, {int? idPelanggan}) async {
    if (_sibuk || _keranjang.isEmpty) return null;
    if (idPelanggan == null && diterima < total) return null;
    _sibuk = true;
    try {
      final p = Penjualan(
        waktu: DateTime.now(),
        baris: List.of(_keranjang),
        // Kredit tidak memberi kembalian.
        diterima: idPelanggan != null && diterima > total ? total : diterima,
        idPelanggan: idPelanggan,
      );
      final id = await _gudang.catatJual(p);
      _keranjang.clear();
      await _simpanKeranjang();
      await _muat();
      if (idPelanggan != null) await _muatKredit();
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
      if (p.idPelanggan != null) await _muatKredit();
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

  // ---- kredit pelanggan

  SaldoPelanggan? saldoPelanggan(int id) {
    for (final p in pelanggan) {
      if (p.pelanggan.id == id) return p;
    }
    return null;
  }

  Future<int> tambahPelanggan(String nama) async {
    final id = await _gudang.tambahPelanggan(nama.trim());
    await _muatKredit();
    notifyListeners();
    return id;
  }

  Future<void> terimaBayaran(int idPelanggan, int jumlah) async {
    if (jumlah <= 0) return;
    await _gudang.bayarKredit(
      BayarKredit(idPelanggan: idPelanggan, jumlah: jumlah, waktu: DateTime.now()),
    );
    await _muatKredit();
    notifyListeners();
  }

  /// Kredit dan bayaran satu pelanggan, yang terbaru di atas.
  Future<List<Object>> riwayatPelanggan(int id) async {
    final jual = [
      for (final p in await _gudang.penjualanKredit())
        if (p.idPelanggan == id && !p.batal) p,
    ];
    final bayar = await _gudang.bayaranKredit(idPelanggan: id);
    DateTime waktu(Object o) => o is Penjualan ? o.waktu : (o as BayarKredit).waktu;
    return <Object>[...jual, ...bayar]..sort((a, b) => waktu(b).compareTo(waktu(a)));
  }

  // ---- kredit ke sales

  /// Nama sales yang pernah dicatat, yang terbaru di atas.
  List<String> get namaSales {
    final urut = List.of(tagihan)..sort((a, b) => b.dibuat.compareTo(a.dibuat));
    final hasil = <String>[];
    for (final t in urut) {
      if (!hasil.contains(t.sales)) hasil.add(t.sales);
    }
    return hasil;
  }

  /// [lunasSekarang] untuk nota yang langsung dibayar tunai.
  Future<void> catatTagihan(Tagihan t, {bool lunasSekarang = false}) async {
    final id = await _gudang.simpanTagihan(t);
    if (lunasSekarang) await _gudang.bayarTagihan(id, t.jumlah);
    await _muatTagihan();
    notifyListeners();
    saatJadwalBerubah?.call(this);
  }

  Future<void> bayarTagihan(int id, int jumlah) async {
    if (jumlah <= 0) return;
    await _gudang.bayarTagihan(id, jumlah);
    await _muatTagihan();
    notifyListeners();
    saatJadwalBerubah?.call(this);
  }

  Future<void> hapusTagihan(int id) async {
    await _gudang.hapusTagihan(id);
    await _muatTagihan();
    notifyListeners();
    saatJadwalBerubah?.call(this);
  }

  Tagihan? cariTagihan(int id) {
    for (final t in tagihan) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ---- hasil jualan dan tutup toko

  Future<Ringkasan> ringkasan(DateTime hari) async {
    final dari = awalHari(hari);
    final sampai = DateTime(dari.year, dari.month, dari.day + 1);
    return hitungRingkasan(
      await _gudang.penjualanAntara(dari, sampai),
      await _gudang.bayaranKredit(dari: dari, sampai: sampai),
      await _gudang.bayaranSales(dari, sampai),
    );
  }

  Future<TutupHari?> tutupTanggal(DateTime hari) =>
      _gudang.tutupTanggal(kunciHari(hari));

  /// Modal laci yang dipakai terakhir kali, untuk mengisi otomatis.
  Future<int?> modalTerakhir() async => (await _gudang.tutupTerakhir())?.modal;

  Future<void> tutupToko(TutupHari t) async {
    await _gudang.simpanTutup(t);
    if (t.tanggal == kunciHari(DateTime.now())) tutupHariIni = t;
    notifyListeners();
    saatJadwalBerubah?.call(this);
  }

  Future<void> ubahJamTutup(int menit) async {
    jamTutup = menit;
    await _gudang.tulis('jam_tutup', '$menit');
    notifyListeners();
    saatJadwalBerubah?.call(this);
  }

  bool get liburHariIni => libur == kunciHari(DateTime.now());

  Future<void> aturLiburHariIni(bool ya) async {
    libur = ya ? kunciHari(DateTime.now()) : '';
    await _gudang.tulis('libur', libur!);
    notifyListeners();
    saatJadwalBerubah?.call(this);
  }

  Future<void> sudahDitanyaPengingat() async {
    sudahTanyaPengingat = true;
    await _gudang.tulis('tanya_pengingat', 'sudah');
  }

  // ---- dalam

  Future<void> _muatKredit() async {
    pelanggan = hitungSaldo(
      await _gudang.semuaPelanggan(),
      await _gudang.penjualanKredit(),
      await _gudang.bayaranKredit(),
    );
  }

  Future<void> _muatTagihan() async {
    tagihan = (await _gudang.semuaTagihan())
      ..sort((a, b) {
        if (a.lunas != b.lunas) return a.lunas ? 1 : -1;
        if (a.lunas) return b.dibuat.compareTo(a.dibuat);
        final ja = a.jatuhTempo ?? a.dibuat, jb = b.jatuhTempo ?? b.dibuat;
        return ja.compareTo(jb);
      });
  }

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
