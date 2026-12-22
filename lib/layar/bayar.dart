import 'package:flutter/material.dart';

import '../gaya.dart';
import '../model.dart';
import '../toko.dart';

class LayarBayar extends StatefulWidget {
  const LayarBayar({super.key});

  @override
  State<LayarBayar> createState() => _LayarBayarState();
}

class _LayarBayarState extends State<LayarBayar> {
  int _diterima = 0;
  bool _pakaiAngka = false;

  /// Total tetap ditampilkan saat belanjaan dikosongkan sesudah tersimpan.
  late final int _total = LingkupToko.pakai(context).total;

  void _tambahUang(int nilai) {
    setState(() => _diterima += nilai);
    // Uang sudah cukup, jadi langsung ke kembalian.
    if (_diterima >= _total) _selesai(_diterima);
  }

  Future<void> _selesai(int diterima) async {
    final navigator = Navigator.of(context);
    try {
      final p = await LingkupToko.pakai(context).bayar(diterima);
      if (p == null) return;
      await navigator.pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => LayarSelesai(penjualan: p)),
        (r) => r.isFirst,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _diterima = 0);
      kabarGagal(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kurang = _total - _diterima;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Kepala('Terima uang'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                children: [
                  Text(
                    'Total belanja',
                    textAlign: TextAlign.center,
                    style: tulisan(18),
                  ),
                  SizedBox(
                    height: 56,
                    child: FittedBox(
                      child: Text(
                        'Rp${rp(_total)}',
                        style: tulisan(44, tebal: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Kartu(
                    garis: _pakaiAngka ? Warna.hijau : Warna.garis,
                    tebalGaris: _pakaiAngka ? 2.5 : 1,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('Uang diterima', style: tulisan(18)),
                        ),
                        Text(
                          rp(_diterima),
                          style: tulisan(26, tebal: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  if (_diterima > 0 && kurang > 0) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Catatan(
                            'Kurang ${rp(kurang)}',
                            ikon: 'warn',
                            warna: Warna.jingga,
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 126,
                          child: Tombol(
                            'Ulangi',
                            ikon: 'undo',
                            jenis: Jenis.putih,
                            tinggi: 52,
                            huruf: 18,
                            onTap: () => setState(() => _diterima = 0),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_pakaiAngka && kurang <= 0 && _diterima > 0) ...[
                    const SizedBox(height: 10),
                    Catatan('Kembalian ${rp(-kurang)}', ikon: 'check'),
                  ],
                  if (!_pakaiAngka) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Ketuk uang dari pembeli',
                      style: tulisan(18, tebal: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    _barisUang(const [10000, 20000]),
                    const SizedBox(height: 12),
                    _barisUang(const [50000, 100000]),
                    const SizedBox(height: 12),
                    _barisUang(const [1000, 2000, 5000], kecil: true),
                  ],
                ],
              ),
            ),
            if (_pakaiAngka)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: tepi),
                child: PapanAngka(
                  onTekan: (t) =>
                      setState(() => _diterima = tekanAngka(_diterima, t)),
                ),
              ),
            Kaki(anak: [
              Tombol(
                _pakaiAngka ? 'Pakai gambar uang' : 'Tekan angka',
                ikon: _pakaiAngka ? 'cash' : 'keys',
                jenis: Jenis.putih,
                huruf: 18,
                tinggi: 54,
                onTap: () => setState(() {
                  _pakaiAngka = !_pakaiAngka;
                  _diterima = 0;
                }),
              ),
              if (_pakaiAngka)
                Tombol(
                  'Selesai',
                  ikon: 'check',
                  tinggi: 68,
                  huruf: 24,
                  onTap: _diterima >= _total ? () => _selesai(_diterima) : null,
                )
              else
                Tombol(
                  'Uang pas',
                  ikon: 'check',
                  tinggi: 68,
                  huruf: 24,
                  onTap: () => _selesai(_total),
                ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _barisUang(List<int> nilai, {bool kecil = false}) {
    return Row(
      children: [
        for (var i = 0; i < nilai.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: TombolUang(
              nilai[i],
              kecil: kecil,
              onTap: () => _tambahUang(nilai[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class LayarSelesai extends StatelessWidget {
  const LayarSelesai({super.key, required this.penjualan});

  final Penjualan penjualan;

  Future<void> _batalkan(BuildContext context) async {
    final toko = LingkupToko.pakai(context);
    final navigator = Navigator.of(context);
    final yakin = await tanya(
      context,
      judul: 'Batalkan penjualan ini?',
      isi: 'Stok dikembalikan, dan belanjaannya muncul lagi.',
      ya: 'Ya, batalkan',
    );
    if (!yakin) return;
    try {
      await toko.batalkan(penjualan);
      navigator.popUntil((r) => r.isFirst);
    } catch (_) {
      if (context.mounted) kabarGagal(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final putih = tulisan(18, warna: Colors.white);
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: Warna.gradasiHijau,
                      borderRadius:
                          BorderRadius.vertical(bottom: Radius.circular(20)),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 36, 20, 30),
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Ikon(
                                'check',
                                ukuran: 52,
                                warna: Warna.hijau,
                                tebal: 3,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Kembalian',
                              style: tulisan(22, warna: Colors.white),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Rp${rp(penjualan.kembalian)}',
                                style: tulisan(
                                  56,
                                  tebal: FontWeight.w700,
                                  warna: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              'Total ${rp(penjualan.total)}, '
                              'diterima ${rp(penjualan.diterima)}',
                              textAlign: TextAlign.center,
                              style: putih,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(tepi),
                    child: Catatan(
                      'Sudah tersimpan. Stok ikut berkurang.',
                      ikon: 'check',
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Kaki(anak: [
              Tombol(
                'Salah? Batalkan',
                ikon: 'undo',
                jenis: Jenis.merah,
                huruf: 18,
                onTap: () => _batalkan(context),
              ),
              Tombol(
                'Jualan lagi',
                ikon: 'cart',
                tinggi: 72,
                huruf: 24,
                onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
