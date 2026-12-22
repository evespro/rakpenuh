import 'package:flutter_test/flutter_test.dart';
import 'package:rakpenuh/gudang.dart';
import 'package:rakpenuh/model.dart';
import 'package:rakpenuh/toko.dart';

void main() {
  late GudangIngatan gudang;
  late Toko toko;

  Barang cari(String nama) => toko.barang.firstWhere((b) => b.nama == nama);

  setUp(() async {
    gudang = GudangIngatan();
    toko = Toko(gudang);
    await toko.buka();
    await toko.simpanBarang(const Barang(
      nama: 'Mi goreng',
      simbol: 'Mi instan',
      harga: 3500,
      stok: 40,
    ));
    await toko.simpanBarang(const Barang(
      nama: 'Kopi susu',
      simbol: 'Kopi',
      harga: 15000,
      stok: 2,
    ));
  });

  test('angka ditulis dengan titik', () {
    expect(rp(0), '0');
    expect(rp(500), '500');
    expect(rp(1000), '1.000');
    expect(rp(51500), '51.500');
    expect(rp(1284000), '1.284.000');
    expect(rp(-4000), '-4.000');
  });

  test('papan angka', () {
    expect(tekanAngka(0, '5'), 5);
    expect(tekanAngka(5, '000'), 5000);
    expect(tekanAngka(0, '000'), 0);
    expect(tekanAngka(5000, 'hapus'), 500);
    expect(tekanAngka(5, 'hapus'), 0);
    expect(tekanAngka(angkaTerbesar, '9'), angkaTerbesar);
  });

  test('total dan kembalian', () async {
    for (var i = 0; i < 3; i++) {
      toko.tambah(cari('Mi goreng'));
    }
    toko.tambah(cari('Kopi susu'));
    expect(toko.jumlahBarang, 4);
    expect(toko.total, 25500);
    final p = await toko.bayar(50000);
    expect(p!.total, 25500);
    expect(p.kembalian, 24500);
    expect(toko.keranjang, isEmpty);
  });

  test('stok berkurang setelah dibayar, bukan saat diketuk', () async {
    toko.tambah(cari('Mi goreng'));
    expect(cari('Mi goreng').stok, 40);
    await toko.bayar(3500);
    expect(cari('Mi goreng').stok, 39);
    expect(cari('Mi goreng').laku, 1);
  });

  test('uang kurang tidak tersimpan', () async {
    toko.tambah(cari('Mi goreng'));
    expect(await toko.bayar(3000), isNull);
    expect(toko.keranjang, hasLength(1));
    expect(cari('Mi goreng').stok, 40);
  });

  test('tombol terketuk dua kali hanya mencatat sekali', () async {
    toko.tambah(cari('Mi goreng'));
    final hasil = await Future.wait([toko.bayar(3500), toko.bayar(3500)]);
    expect(hasil.where((p) => p != null), hasLength(1));
    expect(cari('Mi goreng').stok, 39);
  });

  test('batal mengembalikan stok dan belanjaan, sekali saja', () async {
    toko.tambah(cari('Mi goreng'));
    toko.tambah(cari('Mi goreng'));
    final p = await toko.bayar(10000);
    expect(cari('Mi goreng').stok, 38);
    await toko.batalkan(p!);
    expect(cari('Mi goreng').stok, 40);
    expect(toko.total, 7000);
    await toko.batalkan(p);
    expect(cari('Mi goreng').stok, 40);
    expect(toko.total, 7000);
  });

  test('tetap bisa menjual walau catatan stok habis', () async {
    for (var i = 0; i < 3; i++) {
      toko.tambah(cari('Kopi susu'));
    }
    await toko.bayar(45000);
    expect(cari('Kopi susu').stok, -1);
  });

  test('kurangi sampai nol menghapus dari belanjaan', () {
    toko.tambah(cari('Mi goreng'));
    toko.kurangi(cari('Mi goreng'));
    expect(toko.keranjang, isEmpty);
    toko.kurangi(cari('Mi goreng'));
    expect(toko.keranjang, isEmpty);
  });

  test('barang lain ikut dihitung tanpa mengubah stok', () async {
    toko.tambahBarangLain(5000);
    toko.tambahBarangLain(5000);
    expect(toko.keranjang, hasLength(2));
    final p = await toko.bayar(10000);
    expect(p!.kembalian, 0);
    expect(cari('Mi goreng').stok, 40);
  });

  test('barang masuk menambah stok', () async {
    await toko.barangMasuk(cari('Kopi susu').id!, 24);
    expect(cari('Kopi susu').stok, 26);
    await toko.barangMasuk(cari('Kopi susu').id!, 0);
    expect(cari('Kopi susu').stok, 26);
  });

  test('ganti harga ikut mengubah belanjaan yang belum dibayar', () async {
    toko.tambah(cari('Mi goreng'));
    toko.tambah(cari('Mi goreng'));
    await toko.simpanBarang(cari('Mi goreng').ubah(harga: 4000));
    expect(toko.total, 8000);
  });

  test('hapus barang juga mengeluarkannya dari belanjaan', () async {
    toko.tambah(cari('Mi goreng'));
    await toko.hapusBarang(cari('Mi goreng').id!);
    expect(toko.keranjang, isEmpty);
    expect(toko.barang.map((b) => b.nama), ['Kopi susu']);
  });

  test('belanjaan tidak hilang saat aplikasi dibuka lagi', () async {
    toko.tambah(cari('Mi goreng'));
    toko.tambahBarangLain(2000);
    await Future<void>.delayed(Duration.zero);
    final lagi = Toko(gudang);
    await lagi.buka();
    expect(lagi.total, 5500);
  });

  test('yang paling laku naik ke atas saat dibuka lagi', () async {
    toko.tambah(cari('Kopi susu'));
    await toko.bayar(15000);
    expect(toko.barang.first.nama, 'Mi goreng');
    final lagi = Toko(gudang);
    await lagi.buka();
    expect(lagi.barang.first.nama, 'Kopi susu');
  });

  test('harga beli boleh dikosongkan lagi', () {
    const b = Barang(nama: 'A', hargaBeli: 1000);
    expect(b.ubah(harga: 5).hargaBeli, 1000);
    expect(b.denganHargaBeli(null).hargaBeli, isNull);
  });

  test('buat yang mirip: gambar dan harga sama, stok belum dihitung', () async {
    final asal = cari('Mi goreng');
    final mirip = asal.salinan().ubah(nama: 'Mi goreng rendang');
    expect(mirip.id, isNull);
    expect(mirip.harga, 3500);
    expect(mirip.simbol, 'Mi instan');
    expect(mirip.dihitung, isFalse);
    await toko.simpanBarang(mirip);
    expect(toko.barang, hasLength(3));
    expect(cari('Mi goreng').stok, 40);
  });

  test('stok belum dihitung tetap tersimpan, dan foto bisa dihapus', () async {
    await toko.simpanBarang(
      const Barang(nama: 'Teh', simbol: 'Teh', harga: 7500, dihitung: false)
          .denganFoto('teh.jpg'),
    );
    expect(cari('Teh').dihitung, isFalse);
    expect(cari('Teh').foto, 'teh.jpg');
    expect(cari('Teh').ubah(harga: 8000).foto, 'teh.jpg');
    expect(cari('Teh').denganFoto(null).foto, isNull);
    expect(cari('Teh').denganHargaBeli(5000).dihitung, isFalse);
  });

  test('foto ikut ke belanjaan dan tidak hilang saat dibuka lagi', () async {
    await toko.simpanBarang(cari('Mi goreng').denganFoto('mi.jpg'));
    toko.tambah(cari('Mi goreng'));
    expect(toko.keranjang.first.foto, 'mi.jpg');
    await Future<void>.delayed(Duration.zero);
    final lagi = Toko(gudang);
    await lagi.buka();
    expect(lagi.keranjang.first.foto, 'mi.jpg');
  });

  test('petunjuk tahan gambar hanya sampai dimengerti', () async {
    expect(toko.perluPetunjukTahan, isTrue);
    await toko.sudahPahamTahan();
    final lagi = Toko(gudang);
    await lagi.buka();
    expect(lagi.perluPetunjukTahan, isFalse);
  });

  test('pencarian memaafkan satu huruf salah', () {
    const minyak = Barang(nama: 'Minyak goreng', ukuran: '1 L', simbol: 'Minyak');
    expect(cocok('min', minyak), isTrue);
    expect(cocok('minyk', minyak), isTrue);
    expect(cocok('gorenk', minyak), isTrue);
    expect(cocok('dapur', minyak), isTrue);
    expect(cocok('kopi', minyak), isFalse);
    expect(cocok('zzz', minyak), isFalse);
  });
}
