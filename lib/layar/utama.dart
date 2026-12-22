import 'package:flutter/material.dart';

import '../gaya.dart';
import 'jualan.dart';
import 'stok.dart';

/// Dua menu utama. Kredit dan Laporan ditambahkan di tahap berikutnya.
class LayarUtama extends StatefulWidget {
  const LayarUtama({super.key});

  @override
  State<LayarUtama> createState() => _LayarUtamaState();
}

class _LayarUtamaState extends State<LayarUtama> {
  int _menu = 0;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _menu == 0,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) setState(() => _menu = 0);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: _menu,
                  children: const [LayarJualan(), LayarStok()],
                ),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Warna.garis)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Row(
                    children: [
                      _tombol(0, 'cart', 'Jualan'),
                      const SizedBox(width: 6),
                      _tombol(1, 'box', 'Stok'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tombol(int i, String ikon, String teks) {
    final aktif = _menu == i;
    final warna = aktif ? Warna.hijau : Warna.redup;
    return Expanded(
      child: Semantics(
        button: true,
        selected: aktif,
        child: Material(
          color: aktif ? Warna.hijauMuda : Colors.white,
          borderRadius: BorderRadius.circular(lengkung),
          child: InkWell(
            borderRadius: BorderRadius.circular(lengkung),
            onTap: () => setState(() => _menu = i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  Ikon(ikon, ukuran: 28, warna: warna),
                  Text(
                    teks,
                    style: tulisan(16, tebal: FontWeight.w600, warna: warna),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
