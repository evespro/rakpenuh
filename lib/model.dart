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
    this.idPelanggan,
    this.batal = false,
  });

  final int? id;
  final DateTime waktu;
  final List<BarisJual> baris;
  final int diterima;

  /// Terisi kalau sebagian atau seluruhnya dicatat sebagai kredit.
  final int? idPelanggan;
  final bool batal;

  int get total => baris.fold(0, (jumlah, b) => jumlah + b.total);

  /// Bagian yang belum dibayar pelanggan.
  int get kredit {
    if (idPelanggan == null) return 0;
    final sisa = total - diterima;
    return sisa > 0 ? sisa : 0;
  }

  int get kembalian => idPelanggan != null ? 0 : diterima - total;

  /// Uang tunai yang benar-benar masuk laci dari penjualan ini.
  int get tunai => total - kredit;

  Penjualan denganId(int nilai) => Penjualan(
        id: nilai,
        waktu: waktu,
        baris: baris,
        diterima: diterima,
        idPelanggan: idPelanggan,
        batal: batal,
      );
}

/// 2026-12-22 dari sebuah waktu, untuk mengelompokkan per hari.
String kunciHari(DateTime w) =>
    '${w.year}-${w.month.toString().padLeft(2, '0')}-${w.day.toString().padLeft(2, '0')}';

DateTime awalHari(DateTime w) => DateTime(w.year, w.month, w.day);

const List<String> _namaHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const List<String> _namaBulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// "Senin, 22 Des".
String tanggalPendek(DateTime w) =>
    '${_namaHari[w.weekday - 1]}, ${w.day} ${_namaBulan[w.month - 1]}';

/// "21.00".
String jamTeks(int menit) =>
    '${(menit ~/ 60).toString().padLeft(2, '0')}.${(menit % 60).toString().padLeft(2, '0')}';

/// "hari ini", "kemarin", "3 hari lalu", "besok", "2 hari lagi".
String jarakHari(DateTime w, DateTime sekarang) {
  final beda = awalHari(w).difference(awalHari(sekarang)).inDays;
  if (beda == 0) return 'hari ini';
  if (beda == -1) return 'kemarin';
  if (beda == 1) return 'besok';
  return beda < 0 ? '${-beda} hari lalu' : '$beda hari lagi';
}

/// Pelanggan yang pernah kredit.
class Pelanggan {
  const Pelanggan({this.id, required this.nama, required this.dibuat});

  final int? id;
  final String nama;
  final DateTime dibuat;
}

/// Uang yang dibayarkan pelanggan untuk kreditnya.
class BayarKredit {
  const BayarKredit({
    this.id,
    required this.idPelanggan,
    required this.jumlah,
    required this.waktu,
  });

  final int? id;
  final int idPelanggan;
  final int jumlah;
  final DateTime waktu;
}

/// Ringkasan kredit satu pelanggan.
class SaldoPelanggan {
  const SaldoPelanggan(this.pelanggan, this.saldo, this.terakhir);

  final Pelanggan pelanggan;

  /// Sisa kredit yang belum dibayar.
  final int saldo;

  /// Kapan terakhir kredit atau membayar.
  final DateTime terakhir;
}

/// Menghitung sisa kredit setiap pelanggan. Yang terbaru di atas.
List<SaldoPelanggan> hitungSaldo(
  List<Pelanggan> pelanggan,
  List<Penjualan> penjualan,
  List<BayarKredit> bayaran,
) {
  final saldo = <int, int>{};
  final terakhir = <int, DateTime>{};
  void catat(int id, int n, DateTime w) {
    saldo[id] = (saldo[id] ?? 0) + n;
    final t = terakhir[id];
    if (t == null || w.isAfter(t)) terakhir[id] = w;
  }

  for (final p in penjualan) {
    final id = p.idPelanggan;
    if (id != null && !p.batal) catat(id, p.kredit, p.waktu);
  }
  for (final b in bayaran) {
    catat(b.idPelanggan, -b.jumlah, b.waktu);
  }
  return [
    for (final p in pelanggan)
      SaldoPelanggan(p, saldo[p.id] ?? 0, terakhir[p.id] ?? p.dibuat),
  ]..sort((a, b) => b.terakhir.compareTo(a.terakhir));
}

/// Nota dari sales yang belum atau sudah dibayar toko.
class Tagihan {
  const Tagihan({
    this.id,
    required this.sales,
    required this.jumlah,
    this.dibayar = 0,
    this.jatuhTempo,
    this.foto,
    required this.dibuat,
  });

  final int? id;
  final String sales;
  final int jumlah;
  final int dibayar;

  /// Kosong berarti dibayar tunai saat barang datang.
  final DateTime? jatuhTempo;
  final String? foto;
  final DateTime dibuat;

  int get sisa => jumlah - dibayar;
  bool get lunas => sisa <= 0;

  Tagihan denganId(int nilai) => Tagihan(
        id: nilai,
        sales: sales,
        jumlah: jumlah,
        dibayar: dibayar,
        jatuhTempo: jatuhTempo,
        foto: foto,
        dibuat: dibuat,
      );

  Tagihan denganDibayar(int nilai) => Tagihan(
        id: id,
        sales: sales,
        jumlah: jumlah,
        dibayar: nilai,
        jatuhTempo: jatuhTempo,
        foto: foto,
        dibuat: dibuat,
      );
}

/// Uang yang dibayarkan toko ke sales.
class BayarSales {
  const BayarSales({
    required this.idTagihan,
    required this.jumlah,
    required this.waktu,
  });

  final int idTagihan;
  final int jumlah;
  final DateTime waktu;
}

/// Hasil jualan satu hari.
class Ringkasan {
  const Ringkasan({
    required this.totalJual,
    required this.transaksi,
    required this.kreditBaru,
    required this.bayaranKredit,
    required this.bayarSales,
    required this.untung,
    required this.adaTanpaHargaBeli,
    required this.laris,
  });

  final int totalJual;
  final int transaksi;
  final int kreditBaru;
  final int bayaranKredit;
  final int bayarSales;
  final int untung;

  /// Ada barang terjual yang harga belinya belum diisi, jadi untung belum lengkap.
  final bool adaTanpaHargaBeli;

  /// Barang paling laku: nama dan jumlahnya.
  final List<(String, int)> laris;

  int get tunaiJual => totalJual - kreditBaru;

  /// Uang yang seharusnya bertambah di laci hari itu, di luar modal.
  int get uangMasuk => tunaiJual + bayaranKredit - bayarSales;
}

Ringkasan hitungRingkasan(
  List<Penjualan> penjualan,
  List<BayarKredit> bayaranKredit,
  List<BayarSales> bayarSales,
) {
  var total = 0, transaksi = 0, kredit = 0, untung = 0;
  var tanpaHargaBeli = false;
  final laku = <String, int>{};
  for (final p in penjualan) {
    if (p.batal) continue;
    total += p.total;
    transaksi++;
    kredit += p.kredit;
    for (final b in p.baris) {
      laku[b.nama] = (laku[b.nama] ?? 0) + b.jumlah;
      final beli = b.hargaBeli;
      if (beli == null) {
        tanpaHargaBeli = true;
      } else {
        untung += (b.harga - beli) * b.jumlah;
      }
    }
  }
  final urut = laku.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return Ringkasan(
    totalJual: total,
    transaksi: transaksi,
    kreditBaru: kredit,
    bayaranKredit: bayaranKredit.fold(0, (n, b) => n + b.jumlah),
    bayarSales: bayarSales.fold(0, (n, b) => n + b.jumlah),
    untung: untung,
    adaTanpaHargaBeli: tanpaHargaBeli,
    laris: [for (final e in urut.take(3)) (e.key, e.value)],
  );
}

/// Catatan saat toko ditutup. Hitungan laci boleh kosong.
class TutupHari {
  const TutupHari({
    required this.tanggal,
    required this.waktu,
    this.modal,
    this.laci,
    this.seharusnya,
    this.alasan,
  });

  /// kunciHari.
  final String tanggal;
  final DateTime waktu;
  final int? modal;
  final int? laci;
  final int? seharusnya;
  final String? alasan;

  int? get selisih {
    final l = laci, s = seharusnya;
    return l == null || s == null ? null : l - s;
  }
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
