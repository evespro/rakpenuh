import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rakpenuh/gaya.dart';
import 'package:rakpenuh/gudang.dart';
import 'package:rakpenuh/layar/jualan.dart';
import 'package:rakpenuh/main.dart';
import 'package:rakpenuh/model.dart';
import 'package:rakpenuh/toko.dart';

/// Menggulir daftar sampai [f] terlihat. Tidak menggeser halaman Jualan/Stok.
Future<void> _tampakkan(WidgetTester tester, Finder f) async {
  // Daftar panjang hanya membuat isi yang dekat layar, jadi digulir dulu.
  final daftar = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  if (f.evaluate().isEmpty && daftar.evaluate().isNotEmpty) {
    await tester.scrollUntilVisible(f, 120, scrollable: daftar.last);
    await tester.pumpAndSettle();
  }
  final gulir = find.ancestor(of: f.first, matching: find.byType(Scrollable));
  if (gulir.evaluate().isEmpty) return;
  if (tester.widget<Scrollable>(gulir.first).axisDirection == AxisDirection.down) {
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
  }
}

/// Menjalankan alur lengkap. Tulisan yang tidak muat akan menggagalkan tes.
Future<void> _alur(WidgetTester tester, Size layar, double skala) async {
  tester.view.physicalSize = layar;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = skala;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final toko = Toko(GudangIngatan());
  await toko.buka();
  await tester.pumpWidget(AplikasiRakpenuh(toko: toko));
  await tester.pumpAndSettle();

  Future<void> ketuk(String teks) async {
    await _tampakkan(tester, find.text(teks));
    await tester.tap(find.text(teks));
    await tester.pumpAndSettle();
  }

  Future<void> angka(String tombol) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PapanAngka),
        matching: find.text(tombol),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> uang(int nilai) async {
    final f = find.byKey(ValueKey('uang-$nilai'));
    await _tampakkan(tester, f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  await ketuk('Mulai');
  await ketuk('Mi goreng');
  await ketuk('Isi harganya');
  expect(find.text('Mi goreng apa?'), findsOneWidget);
  await tester.enterText(find.byType(TextField).first, 'Mi goreng rendang');
  await tester.pumpAndSettle();
  await ketuk('Pakai nama ini');
  for (final a in ['3', '5', '0', '0']) {
    await angka(a);
  }
  await ketuk('Simpan, lanjut');
  await ketuk('Mengerti');
  expect(find.text('Mengerti'), findsNothing);

  final kartu = find.byType(KartuBarang).first;
  await _tampakkan(tester, kartu);
  await tester.tap(kartu);
  await tester.pumpAndSettle();
  await _tampakkan(tester, kartu);
  await tester.tap(kartu);
  await tester.pumpAndSettle();
  expect(find.text('Lihat belanjaan (2)'), findsOneWidget);
  await ketuk('Batal');
  expect(find.text('Lihat belanjaan (1)'), findsOneWidget);

  await ketuk('Lihat belanjaan (1)');
  expect(find.text('Rp3.500'), findsOneWidget);
  await ketuk('Bayar');
  await uang(10000);
  expect(find.text('Kembalian 6.500'), findsOneWidget);
  await ketuk('Selesai');
  expect(find.text('Rp6.500'), findsOneWidget);
  await ketuk('Jualan lagi');
  await ketuk('Stok');
  expect(find.text('Mi goreng rendang'), findsOneWidget);
  expect(find.text('Belum dihitung'), findsOneWidget);
}

/// Pembeli membayar 50.000 + 2.000, kasir sempat salah ketuk 5.000.
Future<void> _bayarBanyakLembar(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final toko = Toko(GudangIngatan());
  await toko.buka();
  await toko.simpanBarang(const Barang(nama: 'Gula', simbol: 'Gula', harga: 51500, stok: 5));
  await toko.selesaiMulai();
  await tester.pumpWidget(AplikasiRakpenuh(toko: toko));
  await tester.pumpAndSettle();

  Future<void> tekan(Finder f) async {
    await _tampakkan(tester, f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Finder uang(int n) => find.byKey(ValueKey('uang-$n'));
  Finder lembar(int n) => find.byKey(ValueKey('lembar-$n'));

  // Geser ke Stok lalu kembali ke Jualan.
  await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
  await tester.pumpAndSettle();
  expect(find.text('Sisa 5'), findsOneWidget);
  await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
  await tester.pumpAndSettle();

  await tekan(find.byType(KartuBarang));
  await tekan(find.text('Bayar'));
  await tekan(uang(50000));
  expect(find.text('Kurang 1.500'), findsOneWidget);
  await tekan(uang(5000));
  expect(find.text('Kembalian 3.500'), findsOneWidget);
  await tekan(lembar(5000));
  expect(lembar(5000), findsNothing);
  await tekan(uang(1000));
  await tekan(uang(1000));
  expect(find.text('×2'), findsOneWidget);
  expect(find.text('Kembalian 500'), findsOneWidget);
  await tester.drag(find.byType(ListView).last, const Offset(0, 600));
  await tester.pumpAndSettle();
  expect(find.text('1.000 ×2'), findsOneWidget);
  expect(find.text('Kembalian 500'), findsOneWidget);
  expect(toko.barang.first.stok, 5);
  await tekan(find.text('Selesai'));
  expect(find.text('Rp500'), findsOneWidget);
  expect(toko.barang.first.stok, 4);

  await tekan(find.text('Salah? Batalkan'));
  await tekan(find.text('Ya, batalkan'));
  expect(find.text('Terima uang'), findsOneWidget);
  expect(toko.barang.first.stok, 5);
  expect(toko.total, 51500);
  // Menunggu pemberitahuan Batal hilang sendiri.
  await tester.pump(const Duration(seconds: 7));
}

/// Pemilik toko melewati pengisian barang dan langsung berjualan.
Future<void> _lewati(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final toko = Toko(GudangIngatan());
  await toko.buka();
  await tester.pumpWidget(AplikasiRakpenuh(toko: toko));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Mulai'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Lewati dulu'));
  await tester.pumpAndSettle();
  expect(find.text('Rak masih kosong'), findsOneWidget);
  await _tampakkan(tester, find.text('Jual tanpa daftar'));
  await tester.tap(find.text('Jual tanpa daftar'));
  await tester.pumpAndSettle();
  for (final a in ['5', '000']) {
    await tester.tap(
      find.descendant(of: find.byType(PapanAngka), matching: find.text(a)),
    );
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Masukkan'));
  await tester.pumpAndSettle();
  expect(find.text('Rp5.000'), findsOneWidget);
  expect(toko.sudahMulai, isTrue);
}

Future<Toko> _siapkan(WidgetTester tester, {double skala = 1.3}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = skala;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final toko = Toko(GudangIngatan());
  await toko.buka();
  await toko.simpanBarang(
    const Barang(nama: 'Gula', simbol: 'Gula', harga: 18000, stok: 10),
  );
  await toko.selesaiMulai();
  await toko.sudahPahamTahan();
  await tester.pumpWidget(AplikasiRakpenuh(toko: toko));
  await tester.pumpAndSettle();
  return toko;
}

/// Menampilkan semua tulisan di layar, untuk mencari penyebab tes gagal.
void _tulisan(WidgetTester tester, String tanda) {
  final semua = [
    for (final t in tester.widgetList<Text>(find.byType(Text)))
      t.data ?? t.textSpan?.toPlainText() ?? '',
  ];
  // ignore: avoid_print
  print('TULISAN $tanda: ${semua.join(' | ')}');
}

Future<void> _ketuk(WidgetTester tester, Finder f) async {
  await _tampakkan(tester, f);
  await tester.tap(f.first);
  await tester.pumpAndSettle();
}

Future<void> _angka(WidgetTester tester, String angka) async {
  for (final a in angka.split(' ')) {
    await tester.tap(
      find.descendant(of: find.byType(PapanAngka), matching: find.text(a)),
    );
    await tester.pumpAndSettle();
  }
}

/// Jual secara kredit ke orang baru, lalu dia melunasi.
Future<void> _kredit(WidgetTester tester) async {
  final toko = await _siapkan(tester);
  await _ketuk(tester, find.byType(KartuBarang));
  await _ketuk(tester, find.text('Bayar'));
  await _ketuk(tester, find.text('Kredit'));
  expect(find.text('Siapa yang kredit?'), findsOneWidget);
  await _ketuk(tester, find.text('Orang baru'));
  await tester.enterText(find.byType(TextField), 'Bu Rina');
  await tester.pumpAndSettle();
  await _ketuk(tester, find.text('Lanjut'));
  expect(find.text('Kredit untuk Bu Rina?'), findsOneWidget);
  await _ketuk(tester, find.text('Ya, catat'));
  expect(find.text('Kredit tercatat'), findsOneWidget);
  expect(find.text('Rp18.000'), findsOneWidget);
  expect(toko.totalKreditPelanggan, 18000);

  await _ketuk(tester, find.text('Jualan lagi'));
  await _ketuk(tester, find.text('Kredit'));
  await _ketuk(tester, find.text('Bu Rina'));
  await _ketuk(tester, find.text('Terima bayaran'));
  await _angka(tester, '5 000');
  _tulisan(tester, 'terima bayaran');
  expect(find.text('Sisa kredit jadi 13.000.'), findsOneWidget);
  await _ketuk(tester, find.text('Simpan'));
  expect(toko.totalKreditPelanggan, 13000);
  await _ketuk(tester, find.text('Terima bayaran'));
  await _ketuk(tester, find.text('Lunas, Rp13.000'));
  expect(find.text('Sudah lunas'), findsOneWidget);
  expect(toko.totalKreditPelanggan, 0);
  await tester.pump(const Duration(seconds: 7));
}

/// Mencatat nota sales yang dibayar 7 hari lagi, lalu membayarnya.
Future<void> _notaSales(WidgetTester tester) async {
  final toko = await _siapkan(tester);
  await _ketuk(tester, find.text('Kredit'));
  await _ketuk(tester, find.text('Ke sales'));
  await _ketuk(tester, find.text('Catat nota sales'));
  await _ketuk(tester, find.text('Lewati foto'));
  await _ketuk(tester, find.text('Sales baru'));
  await tester.enterText(find.byType(TextField), 'Pak Budi');
  await tester.pumpAndSettle();
  await _ketuk(tester, find.text('Lanjut'));
  await _angka(tester, '2 5 0 000');
  await _ketuk(tester, find.text('Lanjut'));
  await _ketuk(tester, find.textContaining('7 hari lagi'));
  expect(toko.totalKeSales, 250000);
  expect(find.text('Bayar 7 hari lagi'), findsOneWidget);
  await _ketuk(tester, find.text('Pak Budi'));
  await _ketuk(tester, find.text('Bayar sales'));
  await _ketuk(tester, find.text('Lunas, Rp250.000'));
  expect(toko.totalKeSales, 0);
  await tester.pump(const Duration(seconds: 5));
}

/// Membuka laporan lalu menutup toko dengan menghitung laci.
Future<void> _tutupToko(WidgetTester tester) async {
  final toko = await _siapkan(tester);
  await _ketuk(tester, find.byType(KartuBarang));
  await _ketuk(tester, find.text('Bayar'));
  await _ketuk(tester, find.text('Uang pas'));
  await _ketuk(tester, find.text('Jualan lagi'));
  await _ketuk(tester, find.text('Laporan'));
  expect(find.text('Boleh kami ingatkan?'), findsOneWidget);
  await _ketuk(tester, find.text('Nanti saja'));
  expect(find.text('Rp18.000'), findsOneWidget);
  await _ketuk(tester, find.widgetWithText(Tombol, 'Tutup toko'));
  await _ketuk(tester, find.text('Hitung laci'));
  await _angka(tester, '1 0 0 000');
  await _ketuk(tester, find.text('Lanjut'));
  await _angka(tester, '1 1 5 000');
  await _ketuk(tester, find.text('Lihat hasilnya'));
  _tulisan(tester, 'hasil laci');
  expect(find.text('Laci kurang 3.000.'), findsOneWidget);
  await _ketuk(tester, find.text('Salah kembalian'));
  await _ketuk(tester, find.widgetWithText(Tombol, 'Tutup toko'));
  expect(toko.tutupHariIni!.selisih, -3000);
  expect(toko.tutupHariIni!.alasan, 'Salah kembalian');
  await _ketuk(tester, find.text('Jualan'));
  expect(find.text('Sudah tutup hari ini'), findsOneWidget);
  await tester.pump(const Duration(seconds: 7));
}

void main() {
  testWidgets('jual kredit lalu lunas', _kredit);
  testWidgets('catat dan bayar nota sales', _notaSales);
  testWidgets('tutup toko dan hitung laci', _tutupToko);
  testWidgets('lewati pengisian barang', _lewati);
  testWidgets('bayar dengan beberapa lembar', _bayarBanyakLembar);
  testWidgets('HP biasa', (t) => _alur(t, const Size(390, 844), 1));
  testWidgets('HP kecil', (t) => _alur(t, const Size(360, 640), 1));
  testWidgets('HP kecil, tulisan besar',
      (t) => _alur(t, const Size(360, 640), 1.3));
}
