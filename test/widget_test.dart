import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rakpenuh/gaya.dart';
import 'package:rakpenuh/gudang.dart';
import 'package:rakpenuh/layar/jualan.dart';
import 'package:rakpenuh/main.dart';
import 'package:rakpenuh/toko.dart';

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
    await tester.ensureVisible(find.text(teks));
    await tester.pumpAndSettle();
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

  await ketuk('Mulai, 10 barang dulu');
  await ketuk('Mi goreng');
  await ketuk('Isi harganya');
  for (final a in ['3', '5', '0', '0']) {
    await angka(a);
  }
  await ketuk('Simpan, lanjut');

  await tester.tap(find.byType(KartuBarang));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(KartuBarang));
  await tester.pumpAndSettle();
  expect(find.text('Lihat belanjaan (2)'), findsOneWidget);
  await ketuk('Batal');
  expect(find.text('Lihat belanjaan (1)'), findsOneWidget);

  await ketuk('Lihat belanjaan (1)');
  expect(find.text('Rp3.500'), findsOneWidget);
  await ketuk('Bayar');
  await ketuk('10.000');
  expect(find.text('Rp6.500'), findsOneWidget);
  await ketuk('Jualan lagi');
  await ketuk('Stok');
  expect(find.text('Habis'), findsOneWidget);
}

void main() {
  testWidgets('HP biasa', (t) => _alur(t, const Size(390, 844), 1));
  testWidgets('HP kecil', (t) => _alur(t, const Size(360, 640), 1));
  testWidgets('HP kecil, tulisan besar',
      (t) => _alur(t, const Size(360, 640), 1.3));
}
