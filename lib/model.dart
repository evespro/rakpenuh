// Bentuk data Rakpenuh dan hitungan sederhana. Tidak ada tampilan di sini.

/// 51500 menjadi "51.500".
String rp(int n) {
  final angka = n.abs().toString();
  final hasil = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < angka.length; i++) {
    if (i > 0 && (angka.length - i) % 3 == 0) hasil.write('.');
    hasil.write(angka[i]);
  }
  return hasil.toString();
}

/// Batas angka yang bisa ditulis: 999.999.999.
const int angkaTerbesar = 999999999;

/// Menambah angka dari papan angka. [tombol] berisi '0'-'9', '000', atau 'hapus'.
int tekanAngka(int sekarang, String tombol) {
  if (tombol == 'hapus') return sekarang ~/ 10;
  final baru = int.parse('$sekarang$tombol');
  return baru > angkaTerbesar ? sekarang : baru;
}

const List<String> semuaKelompok = [
  'Mi dan beras',
  'Dapur',
  'Minuman',
  'Jajanan',
  'Mandi',
  'Cuci',
  'Rokok',
  'Lainnya',
];

/// Gambar yang mewakili tiap kelompok.
const Map<String, String> simbolKelompok = {
  'Mi dan beras': 'Mi instan',
  'Dapur': 'Minyak',
  'Minuman': 'Air minum',
  'Jajanan': 'Snack',
  'Mandi': 'Sabun mandi',
  'Cuci': 'Deterjen',
  'Rokok': 'Rokok',
  'Lainnya': 'Lainnya',
};

const Map<String, String> _kelompokSimbol = {
  'Beras': 'Mi dan beras',
  'Mi instan': 'Mi dan beras',
  'Telur': 'Mi dan beras',
  'Tepung': 'Mi dan beras',
  'Minyak': 'Dapur',
  'Gula': 'Dapur',
  'Gas': 'Dapur',
  'Bumbu': 'Dapur',
  'Kecap': 'Dapur',
  'Kopi': 'Minuman',
  'Teh': 'Minuman',
  'Air minum': 'Minuman',
  'Susu': 'Minuman',
  'Snack': 'Jajanan',
  'Wafer': 'Jajanan',
  'Roti': 'Jajanan',
  'Permen': 'Jajanan',
  'Sabun mandi': 'Mandi',
  'Sampo': 'Mandi',
  'Deterjen': 'Cuci',
  'Rokok': 'Rokok',
};

String kelompokDari(String simbol) => _kelompokSimbol[simbol] ?? 'Lainnya';

class Barang {
  const Barang({
    this.id,
    required this.nama,
    this.ukuran = '',
    this.simbol = 'Lainnya',
    this.harga = 0,
    this.hargaBeli,
    this.stok = 0,
    this.laku = 0,
    this.dihitung = true,
    this.foto,
  });

  /// Kosong berarti belum disimpan.
  final int? id;
  final String nama;
  final String ukuran;
  final String simbol;
  final int harga;

  /// Kosong berarti belum diisi, jadi untungnya belum bisa dihitung.
  final int? hargaBeli;

  /// Boleh di bawah nol: barang tetap bisa dijual walau catatan stok keliru.
  final int stok;
  final int laku;

  /// False berarti jumlah di rak belum pernah dihitung, jadi sisa tidak
  /// ditampilkan dan tidak ada peringatan hampir habis.
  final bool dihitung;

  /// Nama berkas foto barang. Kosong berarti memakai simbol.
  final String? foto;

  String get kelompok => kelompokDari(simbol);

  Barang ubah({
    int? id,
    String? nama,
    String? ukuran,
    String? simbol,
    int? harga,
    int? stok,
    int? laku,
    bool? dihitung,
  }) {
    return Barang(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      ukuran: ukuran ?? this.ukuran,
      simbol: simbol ?? this.simbol,
      harga: harga ?? this.harga,
      hargaBeli: hargaBeli,
      stok: stok ?? this.stok,
      laku: laku ?? this.laku,
      dihitung: dihitung ?? this.dihitung,
      foto: foto,
    );
  }

  /// Terpisah dari [ubah] karena foto boleh dikosongkan lagi.
  Barang denganFoto(String? nilai) {
    return Barang(
      id: id,
      nama: nama,
      ukuran: ukuran,
      simbol: simbol,
      harga: harga,
      hargaBeli: hargaBeli,
      stok: stok,
      laku: laku,
      dihitung: dihitung,
      foto: nilai,
    );
  }

  /// Barang baru yang mirip: gambar, ukuran, dan harga sama; stok belum dihitung.
  Barang salinan() {
    return Barang(
      nama: nama,
      ukuran: ukuran,
      simbol: simbol,
      harga: harga,
      hargaBeli: hargaBeli,
      dihitung: false,
      foto: foto,
    );
  }

  /// Terpisah dari [ubah] karena harga beli boleh dikosongkan lagi.
  Barang denganHargaBeli(int? nilai) {
    return Barang(
      id: id,
      nama: nama,
      ukuran: ukuran,
      simbol: simbol,
      harga: harga,
      hargaBeli: nilai,
      stok: stok,
      laku: laku,
      dihitung: dihitung,
      foto: foto,
    );
  }
}

/// Satu baris belanjaan. [idBarang] kosong untuk barang yang belum terdaftar.
class BarisJual {
  const BarisJual({
    this.idBarang,
    required this.nama,
    this.ukuran = '',
    this.simbol = 'Lainnya',
    required this.harga,
    this.hargaBeli,
    this.jumlah = 1,
    this.foto,
  });

  factory BarisJual.dari(Barang b, {int jumlah = 1}) {
    return BarisJual(
      idBarang: b.id,
      nama: b.nama,
      ukuran: b.ukuran,
      simbol: b.simbol,
      harga: b.harga,
      hargaBeli: b.hargaBeli,
      jumlah: jumlah,
      foto: b.foto,
    );
  }

  factory BarisJual.dariJson(Map<String, dynamic> j) {
    return BarisJual(
      idBarang: j['idBarang'] as int?,
      nama: j['nama'] as String,
      ukuran: j['ukuran'] as String,
      simbol: j['simbol'] as String,
      harga: j['harga'] as int,
      hargaBeli: j['hargaBeli'] as int?,
      jumlah: j['jumlah'] as int,
      foto: j['foto'] as String?,
    );
  }

  final int? idBarang;
  final String nama;
  final String ukuran;
  final String simbol;
  final int harga;
  final int? hargaBeli;
  final int jumlah;
  final String? foto;

  int get total => harga * jumlah;

  BarisJual denganJumlah(int n) {
    return BarisJual(
      idBarang: idBarang,
      nama: nama,
      ukuran: ukuran,
      simbol: simbol,
      harga: harga,
      hargaBeli: hargaBeli,
      jumlah: n,
      foto: foto,
    );
  }

  Map<String, dynamic> keJson() => {
        'idBarang': idBarang,
        'nama': nama,
        'ukuran': ukuran,
        'simbol': simbol,
        'harga': harga,
        'hargaBeli': hargaBeli,
        'jumlah': jumlah,
        'foto': foto,
      };
}

class Penjualan {
  const Penjualan({
    this.id,
    required this.waktu,
    required this.baris,
    required this.diterima,
  });

  final int? id;
  final DateTime waktu;
  final List<BarisJual> baris;
  final int diterima;

  int get total => baris.fold(0, (jumlah, b) => jumlah + b.total);
  int get kembalian => diterima - total;

  Penjualan denganId(int nilai) => Penjualan(
        id: nilai,
        waktu: waktu,
        baris: baris,
        diterima: diterima,
      );
}

/// Pencarian yang memaafkan satu huruf salah ketik.
bool cocok(String ketikan, Barang b) {
  final cari = ketikan.toLowerCase().trim();
  if (cari.isEmpty) return true;
  final teks = '${b.nama} ${b.ukuran} ${b.kelompok}'.toLowerCase();
  if (teks.contains(cari)) return true;
  if (cari.length < 4) return false;
  for (final kata in teks.split(' ')) {
    for (var p = cari.length - 1; p <= cari.length + 1; p++) {
      if (p > kata.length) continue;
      if (_jarak(cari, kata.substring(0, p)) <= 1) return true;
    }
  }
  return false;
}

/// Berapa huruf yang perlu diganti, ditambah, atau dihapus.
int _jarak(String a, String b) {
  var lama = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final baru = <int>[i];
    for (var j = 1; j <= b.length; j++) {
      final ganti = lama[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
      final hapus = lama[j] + 1;
      final tambah = baru[j - 1] + 1;
      var kecil = ganti;
      if (hapus < kecil) kecil = hapus;
      if (tambah < kecil) kecil = tambah;
      baru.add(kecil);
    }
    lama = baru;
  }
  return lama[b.length];
}
