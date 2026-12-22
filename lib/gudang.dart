import 'model.dart';

/// Tempat menyimpan catatan toko. Yang asli ada di gudang_sqlite.dart.
abstract class Gudang {
  Future<List<Barang>> semuaBarang();

  /// Menyimpan barang baru atau perubahan, lalu mengembalikan nomornya.
  Future<int> simpanBarang(Barang b);
  Future<void> hapusBarang(int id);
  Future<void> barangMasuk(int id, int jumlah);

  /// Menyimpan penjualan dan mengurangi stok sekaligus. Kalau salah satu gagal,
  /// keduanya tidak tersimpan.
  Future<int> catatJual(Penjualan p);

  /// Menandai penjualan batal dan mengembalikan stoknya. Aman dipanggil dua kali.
  Future<void> batalkan(int idJual);

  /// Penjualan di antara dua waktu, termasuk yang dibatalkan.
  Future<List<Penjualan>> penjualanAntara(DateTime dari, DateTime sampai);

  /// Semua penjualan yang ada kreditnya, termasuk yang dibatalkan.
  Future<List<Penjualan>> penjualanKredit();

  Future<List<Pelanggan>> semuaPelanggan();
  Future<int> tambahPelanggan(String nama);
  Future<void> bayarKredit(BayarKredit b);

  /// Bayaran kredit, boleh disaring per pelanggan atau per waktu.
  Future<List<BayarKredit>> bayaranKredit({
    int? idPelanggan,
    DateTime? dari,
    DateTime? sampai,
  });

  Future<List<Tagihan>> semuaTagihan();
  Future<int> simpanTagihan(Tagihan t);
  Future<void> hapusTagihan(int id);

  /// Mencatat uang yang dibayarkan ke sales dan menambah jumlah dibayar.
  Future<void> bayarTagihan(int id, int jumlah);
  Future<List<BayarSales>> bayaranSales(DateTime dari, DateTime sampai);

  Future<void> simpanTutup(TutupHari t);
  Future<TutupHari?> tutupTanggal(String tanggal);
  Future<TutupHari?> tutupTerakhir();

  Future<String?> baca(String kunci);
  Future<void> tulis(String kunci, String nilai);
}

/// Penyimpanan sementara di ingatan, dipakai untuk tes.
class GudangIngatan implements Gudang {
  final Map<int, Barang> _barang = {};
  final Map<int, Penjualan> _jual = {};
  final Set<int> _batal = {};
  final Map<int, Pelanggan> _pelanggan = {};
  final List<BayarKredit> _bayarKredit = [];
  final Map<int, Tagihan> _tagihan = {};
  final List<BayarSales> _bayarSales = [];
  final Map<String, TutupHari> _tutup = {};
  final Map<String, String> _setelan = {};
  int _nomor = 0;

  @override
  Future<List<Barang>> semuaBarang() async => _barang.values.toList();

  @override
  Future<int> simpanBarang(Barang b) async {
    final id = b.id ?? ++_nomor;
    _barang[id] = b.ubah(id: id);
    return id;
  }

  @override
  Future<void> hapusBarang(int id) async {
    _barang.remove(id);
  }

  @override
  Future<void> barangMasuk(int id, int jumlah) async => _geser(id, jumlah, 0);

  @override
  Future<int> catatJual(Penjualan p) async {
    final id = ++_nomor;
    _jual[id] = p.denganId(id);
    for (final b in p.baris) {
      final idBarang = b.idBarang;
      if (idBarang != null) _geser(idBarang, -b.jumlah, b.jumlah);
    }
    return id;
  }

  @override
  Future<void> batalkan(int idJual) async {
    final p = _jual[idJual];
    if (p == null || !_batal.add(idJual)) return;
    for (final b in p.baris) {
      final idBarang = b.idBarang;
      if (idBarang != null) _geser(idBarang, b.jumlah, -b.jumlah);
    }
  }

  Penjualan _denganBatal(Penjualan p) => Penjualan(
        id: p.id,
        waktu: p.waktu,
        baris: p.baris,
        diterima: p.diterima,
        idPelanggan: p.idPelanggan,
        batal: _batal.contains(p.id),
      );

  @override
  Future<List<Penjualan>> penjualanAntara(DateTime dari, DateTime sampai) async => [
        for (final p in _jual.values)
          if (!p.waktu.isBefore(dari) && p.waktu.isBefore(sampai)) _denganBatal(p),
      ];

  @override
  Future<List<Penjualan>> penjualanKredit() async => [
        for (final p in _jual.values)
          if (p.idPelanggan != null) _denganBatal(p),
      ];

  @override
  Future<List<Pelanggan>> semuaPelanggan() async => _pelanggan.values.toList();

  @override
  Future<int> tambahPelanggan(String nama) async {
    final id = ++_nomor;
    _pelanggan[id] = Pelanggan(id: id, nama: nama, dibuat: DateTime.now());
    return id;
  }

  @override
  Future<void> bayarKredit(BayarKredit b) async => _bayarKredit.add(b);

  @override
  Future<List<BayarKredit>> bayaranKredit({
    int? idPelanggan,
    DateTime? dari,
    DateTime? sampai,
  }) async =>
      [
        for (final b in _bayarKredit)
          if ((idPelanggan == null || b.idPelanggan == idPelanggan) &&
              (dari == null || !b.waktu.isBefore(dari)) &&
              (sampai == null || b.waktu.isBefore(sampai)))
            b,
      ];

  @override
  Future<List<Tagihan>> semuaTagihan() async => _tagihan.values.toList();

  @override
  Future<int> simpanTagihan(Tagihan t) async {
    final id = t.id ?? ++_nomor;
    _tagihan[id] = t.denganId(id);
    return id;
  }

  @override
  Future<void> hapusTagihan(int id) async {
    _tagihan.remove(id);
  }

  @override
  Future<void> bayarTagihan(int id, int jumlah) async {
    final t = _tagihan[id];
    if (t == null) return;
    _tagihan[id] = t.denganDibayar(t.dibayar + jumlah);
    _bayarSales.add(BayarSales(idTagihan: id, jumlah: jumlah, waktu: DateTime.now()));
  }

  @override
  Future<List<BayarSales>> bayaranSales(DateTime dari, DateTime sampai) async => [
        for (final b in _bayarSales)
          if (!b.waktu.isBefore(dari) && b.waktu.isBefore(sampai)) b,
      ];

  @override
  Future<void> simpanTutup(TutupHari t) async {
    _tutup[t.tanggal] = t;
  }

  @override
  Future<TutupHari?> tutupTanggal(String tanggal) async => _tutup[tanggal];

  @override
  Future<TutupHari?> tutupTerakhir() async {
    if (_tutup.isEmpty) return null;
    return (_tutup.values.toList()..sort((a, b) => a.waktu.compareTo(b.waktu))).last;
  }

  @override
  Future<String?> baca(String kunci) async => _setelan[kunci];

  @override
  Future<void> tulis(String kunci, String nilai) async {
    _setelan[kunci] = nilai;
  }

  void _geser(int id, int stok, int laku) {
    final b = _barang[id];
    if (b == null) return;
    _barang[id] = b.ubah(stok: b.stok + stok, laku: b.laku + laku);
  }
}
