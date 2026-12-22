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

void main() {
  testWidgets('lewati pengisian barang', _lewati);
  testWidgets('bayar dengan beberapa lembar', _bayarBanyakLembar);
  testWidgets('HP biasa', (t) => _alur(t, const Size(390, 844), 1));
  testWidgets('HP kecil', (t) => _alur(t, const Size(360, 640), 1));
  testWidgets('HP kecil, tulisan besar',
      (t) => _alur(t, const Size(360, 640), 1.3));
}
