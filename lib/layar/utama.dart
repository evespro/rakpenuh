import 'package:flutter/material.dart';

import '../gaya.dart';
import '../pengingat.dart';
import '../toko.dart';
import 'jualan.dart';
import 'kredit.dart';
import 'laporan.dart';
import 'stok.dart';

/// Empat menu utama. Pindah dengan menggeser layar atau mengetuk tombol di bawah.
class LayarUtama extends StatefulWidget {
  const LayarUtama({super.key});

  @override
  State<LayarUtama> createState() => _LayarUtamaState();
}

class _LayarUtamaState extends State<LayarUtama> {
  final _halaman = PageController();
  final _kredit = GlobalKey<LayarKreditState>();
  int _menu = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pengingat diketuk: langsung ke layar yang dimaksud.
    final toko = LingkupToko.lihat(context);
    final tujuan = toko.tujuan;
    if (tujuan == null) return;
    toko.tujuanSelesai();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      if (tujuan == 'sales') {
        _pindah(2);
        _kredit.currentState?.bukaSales();
      } else {
        _pindah(3);
      }
    });
  }

  /// Sekali saja, saat pertama membuka Laporan.
  Future<void> _tawarkanPengingat() async {
    final toko = LingkupToko.pakai(context);
    if (toko.sudahTanyaPengingat || !mounted) return;
    await toko.sudahDitanyaPengingat();
    if (!mounted) return;
    final mau = await tanya(
      context,
      judul: 'Boleh kami ingatkan?',
      isi: 'Saat jam tutup toko, dan saat nota sales harus dibayar.',
      ya: 'Boleh',
      tidak: 'Nanti saja',
      bahaya: false,
    );
    if (!mau) return;
    await Pengingat.mintaIzin();
    await Pengingat.jadwalkan(toko);
  }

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
                  onPageChanged: (i) {
                    setState(() => _menu = i);
                    if (i == 3) _tawarkanPengingat();
                  },
                  children: [
                    const _TetapHidup(child: LayarJualan()),
                    const _TetapHidup(child: LayarStok()),
                    _TetapHidup(child: LayarKredit(key: _kredit)),
                    const _TetapHidup(child: LayarLaporan()),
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
                      const SizedBox(width: 4),
                      _tombol(1, 'box', 'Stok'),
                      const SizedBox(width: 4),
                      _tombol(2, 'book', 'Kredit'),
                      const SizedBox(width: 4),
                      _tombol(3, 'chart', 'Laporan'),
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
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      teks,
                      maxLines: 1,
                      style: tulisan(16, tebal: FontWeight.w600, warna: warna),
                    ),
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
