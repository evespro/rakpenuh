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

  Future<String?> baca(String kunci);
  Future<void> tulis(String kunci, String nilai);
}

/// Penyimpanan sementara di ingatan, dipakai untuk tes.
class GudangIngatan implements Gudang {
  final Map<int, Barang> _barang = {};
  final Map<int, Penjualan> _jual = {};
  final Set<int> _batal = {};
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
