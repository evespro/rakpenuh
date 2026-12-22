import 'package:flutter/material.dart';

import '../gaya.dart';
import 'jualan.dart';
import 'stok.dart';

/// Dua menu utama. Pindah dengan menggeser layar atau mengetuk tombol di bawah.
/// Kredit dan Laporan ditambahkan di tahap berikutnya.
class LayarUtama extends StatefulWidget {
  const LayarUtama({super.key});

  @override
  State<LayarUtama> createState() => _LayarUtamaState();
}

class _LayarUtamaState extends State<LayarUtama> {
  final _halaman = PageController();
  int _menu = 0;

  @override
  void dispose() {
    _halaman.dispose();
    super.dispose();
  }

  void _pindah(int i) {
    _halaman.animateToPage(
      i,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _menu == 0,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) _pindah(0);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _halaman,
                  onPageChanged: (i) => setState(() => _menu = i),
                  children: const [
                    _TetapHidup(child: LayarJualan()),
                    _TetapHidup(child: LayarStok()),
                  ],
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
            onTap: () => _pindah(i),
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

/// Menjaga isi menu (misalnya tulisan pencarian) saat digeser ke menu lain.
class _TetapHidup extends StatefulWidget {
  const _TetapHidup({required this.child});

  final Widget child;

  @override
  State<_TetapHidup> createState() => _TetapHidupState();
}

class _TetapHidupState extends State<_TetapHidup>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
