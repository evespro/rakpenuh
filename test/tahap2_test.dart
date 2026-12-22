import 'package:flutter_test/flutter_test.dart';
import 'package:rakpenuh/gudang.dart';
import 'package:rakpenuh/layar/sales.dart';
import 'package:rakpenuh/model.dart';
import 'package:rakpenuh/pengingat.dart';
import 'package:rakpenuh/toko.dart';

void main() {
  late Toko toko;

  Barang cari(String nama) => toko.barang.firstWhere((b) => b.nama == nama);

  setUp(() async {
    toko = Toko(GudangIngatan());
    await toko.buka();
    await toko.simpanBarang(const Barang(
      nama: 'Gula',
      simbol: 'Gula',
      harga: 18000,
      hargaBeli: 16000,
      stok: 10,
    ));
    await toko.simpanBarang(const Barang(nama: 'Kerupuk', simbol: 'Snack', harga: 2000, stok: 50));
  });

  test('kredit penuh: stok berkurang, sisa kredit tercatat', () async {
    final id = await toko.tambahPelanggan('Bu Rina');
    toko.tambah(cari('Gula'));
    final p = await toko.bayar(0, idPelanggan: id);
    expect(p!.kredit, 18000);
    expect(p.kembalian, 0);
    expect(p.tunai, 0);
    expect(cari('Gula').stok, 9);
    expect(toko.saldoPelanggan(id)!.saldo, 18000);
    expect(toko.totalKreditPelanggan, 18000);
  });

  test('bayar sebagian, sisanya kredit', () async {
    final id = await toko.tambahPelanggan('Pak Joko');
    toko.tambah(cari('Gula'));
    toko.tambah(cari('Kerupuk'));
    final p = await toko.bayar(5000, idPelanggan: id);
    expect(p!.kredit, 15000);
    expect(p.tunai, 5000);
    expect(toko.saldoPelanggan(id)!.saldo, 15000);
  });

  test('uang lebih saat kredit tidak menjadi kredit minus', () async {
    final id = await toko.tambahPelanggan('Bu Ani');
    toko.tambah(cari('Kerupuk'));
    final p = await toko.bayar(5000, idPelanggan: id);
    expect(p!.kredit, 0);
    expect(p.diterima, 2000);
    expect(toko.saldoPelanggan(id)!.saldo, 0);
  });

  test('terima bayaran sebagian lalu lunas', () async {
    final id = await toko.tambahPelanggan('Bu Rina');
    toko.tambah(cari('Gula'));
    await toko.bayar(0, idPelanggan: id);
    await toko.terimaBayaran(id, 8000);
    expect(toko.saldoPelanggan(id)!.saldo, 10000);
    await toko.terimaBayaran(id, 10000);
    expect(toko.saldoPelanggan(id)!.saldo, 0);
    expect(toko.totalKreditPelanggan, 0);
    final riwayat = await toko.riwayatPelanggan(id);
    expect(riwayat, hasLength(3));
    expect(riwayat.first, isA<BayarKredit>());
  });

  test('membatalkan penjualan kredit menghapus kreditnya', () async {
    final id = await toko.tambahPelanggan('Bu Rina');
    toko.tambah(cari('Gula'));
    final p = await toko.bayar(0, idPelanggan: id);
    await toko.batalkan(p!);
    expect(toko.saldoPelanggan(id)!.saldo, 0);
    expect(cari('Gula').stok, 10);
  });

  test('nota sales: jatuh tempo, bayar sebagian, lunas', () async {
    final tempo = DateTime.now().add(const Duration(days: 7));
    await toko.catatTagihan(
      Tagihan(sales: 'Pak Budi', jumlah: 500000, jatuhTempo: tempo, dibuat: DateTime.now()),
    );
    expect(toko.totalKeSales, 500000);
    final id = toko.tagihan.first.id!;
    await toko.bayarTagihan(id, 200000);
    expect(toko.cariTagihan(id)!.sisa, 300000);
    await toko.bayarTagihan(id, 300000);
    expect(toko.cariTagihan(id)!.lunas, isTrue);
    expect(toko.totalKeSales, 0);
    expect(toko.namaSales, ['Pak Budi']);
  });

  test('nota yang langsung dibayar tunai ikut mengurangi uang laci', () async {
    await toko.catatTagihan(
      Tagihan(sales: 'Bu Sri', jumlah: 100000, dibuat: DateTime.now()),
      lunasSekarang: true,
    );
    expect(toko.tagihan.first.lunas, isTrue);
    final r = await toko.ringkasan(DateTime.now());
    expect(r.bayarSales, 100000);
  });

  test('ringkasan hari ini: tunai, kredit, bayaran, untung', () async {
    final id = await toko.tambahPelanggan('Bu Rina');
    toko.tambah(cari('Gula'));
    await toko.bayar(20000); // tunai 18.000
    toko.tambah(cari('Gula'));
    toko.tambah(cari('Kerupuk'));
    await toko.bayar(5000, idPelanggan: id); // kredit 15.000, tunai 5.000
    await toko.terimaBayaran(id, 3000);
    toko.tambah(cari('Kerupuk'));
    final batal = await toko.bayar(2000);
    await toko.batalkan(batal!);
    toko.kosongkan();
    final r = await toko.ringkasan(DateTime.now());
    expect(r.totalJual, 38000);
    expect(r.transaksi, 2);
    expect(r.kreditBaru, 15000);
    expect(r.tunaiJual, 23000);
    expect(r.bayaranKredit, 3000);
    expect(r.uangMasuk, 26000);
    expect(r.untung, 4000);
    expect(r.adaTanpaHargaBeli, isTrue);
    expect(r.laris.first, ('Gula', 2));
  });

  test('ringkasan hari lain kosong', () async {
    toko.tambah(cari('Gula'));
    await toko.bayar(18000);
    final kemarin = DateTime.now().subtract(const Duration(days: 1));
    expect((await toko.ringkasan(kemarin)).totalJual, 0);
  });

  test('tutup toko dan selisih laci', () async {
    final sekarang = DateTime.now();
    await toko.tutupToko(TutupHari(
      tanggal: kunciHari(sekarang),
      waktu: sekarang,
      modal: 100000,
      laci: 95000,
      seharusnya: 100000,
      alasan: 'Salah kembalian',
    ));
    expect(toko.tutupHariIni!.selisih, -5000);
    expect(await toko.modalTerakhir(), 100000);
    final tanpaHitung = TutupHari(tanggal: '2026-01-01', waktu: DateTime(2026));
    expect(tanpaHitung.selisih, isNull);
  });

  test('pengingat: 7 hari ke depan, lewati libur dan hari yang sudah tutup', () async {
    final pagi = DateTime(2026, 12, 22, 9);
    var daftar = Pengingat.daftar(toko, pagi);
    expect(daftar.where((p) => p['tujuan'] == 'tutup'), hasLength(7));
    expect(daftar.first['waktu'], DateTime(2026, 12, 22, 21).millisecondsSinceEpoch);

    await toko.ubahJamTutup(20 * 60 + 30);
    toko.libur = '2026-12-23';
    daftar = Pengingat.daftar(toko, pagi);
    expect(daftar, hasLength(6));
    expect(daftar.first['judul'], 'Sudah jam 20.30');

    final malam = DateTime(2026, 12, 22, 22);
    daftar = Pengingat.daftar(toko, malam);
    expect(daftar.first['waktu'], DateTime(2026, 12, 24, 20, 30).millisecondsSinceEpoch);
  });

  test('pengingat jatuh tempo sales jam 8 pagi', () async {
    final sekarang = DateTime.now();
    final besok = DateTime(sekarang.year, sekarang.month, sekarang.day + 1);
    await toko.catatTagihan(
      Tagihan(sales: 'Pak Budi', jumlah: 50000, jatuhTempo: besok, dibuat: sekarang),
    );
    final sales = [
      for (final p in Pengingat.daftar(toko, sekarang))
        if (p['tujuan'] == 'sales') p,
    ];
    expect(sales, hasLength(1));
    expect(sales.first['waktu'], besok.add(const Duration(hours: 8)).millisecondsSinceEpoch);
    expect(sales.first['isi'], 'Pak Budi, Rp50.000');
  });

  test('keterangan jatuh tempo', () {
    final hari = DateTime(2026, 12, 22, 10);
    Tagihan t(DateTime? tempo, {int dibayar = 0}) => Tagihan(
          sales: 'A',
          jumlah: 1000,
          dibayar: dibayar,
          jatuhTempo: tempo,
          dibuat: hari,
        );
    expect(keteranganTempo(t(DateTime(2026, 12, 22)), hari), ('Bayar hari ini', true));
    expect(keteranganTempo(t(DateTime(2026, 12, 23)), hari), ('Bayar besok', false));
    expect(keteranganTempo(t(DateTime(2026, 12, 29)), hari), ('Bayar 7 hari lagi', false));
    expect(keteranganTempo(t(DateTime(2026, 12, 20)), hari), ('Lewat 2 hari', true));
    expect(keteranganTempo(t(DateTime(2026, 12, 20), dibayar: 1000), hari), ('Lunas', false));
  });

  test('tulisan tanggal dan jam', () {
    expect(jamTeks(21 * 60), '21.00');
    expect(jamTeks(8 * 60 + 5), '08.05');
    expect(tanggalPendek(DateTime(2026, 12, 22)), 'Selasa, 22 Des');
    expect(kunciHari(DateTime(2026, 1, 5, 23)), '2026-01-05');
    final kini = DateTime(2026, 12, 22, 10);
    expect(jarakHari(DateTime(2026, 12, 21, 23), kini), 'kemarin');
    expect(jarakHari(DateTime(2026, 12, 19), kini), '3 hari lalu');
  });
}

