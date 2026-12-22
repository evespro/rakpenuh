import 'package:flutter/material.dart';

import '../gaya.dart';
import '../model.dart';
import '../toko.dart';
import 'kredit.dart';

/// Uang besar di atas, uang kecil dan receh di bawah.
const List<List<int>> _susunanUang = [
  [10000, 20000],
  [50000, 100000],
  [500, 1000, 2000, 5000],
];

class LayarBayar extends StatefulWidget {
  const LayarBayar({super.key});

  @override
  State<LayarBayar> createState() => _LayarBayarState();
}

class _LayarBayarState extends State<LayarBayar> {
  /// Lembar uang yang sudah diketuk, misalnya {50000: 1, 2000: 2}.
  final Map<int, int> _lembar = {};
  int _diketik = 0;
  bool _pakaiAngka = false;
  bool _menyimpan = false;

  /// Total tetap ditampilkan saat belanjaan dikosongkan sesudah tersimpan.
  late final int _total = LingkupToko.pakai(context).total;

  int get _diterima => _pakaiAngka
      ? _diketik
      : _lembar.entries.fold(0, (n, e) => n + e.key * e.value);

  void _tambahLembar(int nilai) {
    if (_diterima + nilai > angkaTerbesar) return;
    setState(() => _lembar[nilai] = (_lembar[nilai] ?? 0) + 1);
  }

  void _kurangiLembar(int nilai) {
    setState(() {
      final sisa = (_lembar[nilai] ?? 0) - 1;
      if (sisa <= 0) {
        _lembar.remove(nilai);
      } else {
        _lembar[nilai] = sisa;
      }
    });
  }

  void _ulangi() => setState(() {
        _lembar.clear();
        _diketik = 0;
      });

  /// Kekurangannya (atau semuanya) dicatat sebagai kredit.
  Future<void> _kredit() async {
    if (_menyimpan) return;
    final diterima = _diterima > _total ? _total : _diterima;
    final id = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (_) => LayarSiapaKredit(jumlah: _total - diterima),
      ),
    );
    if (id != null && mounted) await _selesai(diterima, idPelanggan: id);
  }

  Future<void> _selesai(int diterima, {int? idPelanggan}) async {
    if (_menyimpan) return;
    final navigator = Navigator.of(context);
    setState(() => _menyimpan = true);
    try {
      final p = await LingkupToko.pakai(context)
          .bayar(diterima, idPelanggan: idPelanggan);
      if (p == null) {
        if (mounted) setState(() => _menyimpan = false);
        return;
      }
      await navigator.pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => LayarSelesai(penjualan: p)),
        (r) => r.isFirst,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      kabarGagal(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final diterima = _diterima;
    final kurang = _total - diterima;
    final lembar = _lembar.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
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
                  _kotakDiterima(diterima, lembar),
                  if (!_pakaiAngka) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Ketuk setiap lembar dari pembeli',
                      style: tulisan(18, tebal: FontWeight.w600),
                    ),
                    for (final baris in _susunanUang) ...[
                      const SizedBox(height: 14),
                      _barisUang(baris),
                    ],
                  ],
                ],
              ),
            ),
            if (_pakaiAngka)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: tepi),
                child: PapanAngka(
                  onTekan: (t) =>
                      setState(() => _diketik = tekanAngka(_diketik, t)),
                ),
              ),
            Kaki(anak: [
              // Selalu terlihat di bawah, walau daftar uang sedang digulir.
              if (diterima > 0)
                Semantics(
                  liveRegion: true,
                  child: kurang > 0
                      ? Catatan(
                          'Kurang ${rp(kurang)}',
                          ikon: 'warn',
                          warna: Warna.jingga,
                        )
                      : Catatan('Kembalian ${rp(-kurang)}', ikon: 'check'),
                ),
              BarisKembali(
                tinggi: 56,
                utama: Tombol(
                  _pakaiAngka ? 'Gambar uang' : 'Tekan angka',
                  ikon: _pakaiAngka ? 'cash' : 'keys',
                  jenis: Jenis.putih,
                  huruf: 18,
                  tinggi: 56,
                  onTap: () => setState(() {
                    _pakaiAngka = !_pakaiAngka;
                    _lembar.clear();
                    _diketik = 0;
                  }),
                ),
              ),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Tombol(
                        diterima > 0 ? 'Sisanya kredit' : 'Kredit',
                        ikon: 'book',
                        jenis: Jenis.putih,
                        tinggi: 68,
                        huruf: 18,
                        satuBaris: true,
                        onTap: kurang > 0 && !_menyimpan ? _kredit : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: diterima == 0 && !_pakaiAngka
                          ? Tombol(
                              'Uang pas',
                              ikon: 'check',
                              tinggi: 68,
                              huruf: 22,
                              onTap: _menyimpan ? null : () => _selesai(_total),
                            )
                          : Tombol(
                              'Selesai',
                              ikon: 'check',
                              tinggi: 68,
                              huruf: 22,
                              onTap: diterima >= _total && !_menyimpan
                                  ? () => _selesai(diterima)
                                  : null,
                            ),
                    ),
                  ],
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  /// Uang diterima, dan setiap lembar yang bisa diketuk untuk dikurangi.
  Widget _kotakDiterima(int diterima, List<MapEntry<int, int>> lembar) {
    return Kartu(
      garis: diterima > 0 ? Warna.hijau : Warna.garis,
      tebalGaris: diterima > 0 ? 2.5 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Uang diterima', style: tulisan(18))),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    rp(diterima),
                    style: tulisan(28, tebal: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          if (lembar.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in lembar)
                  _Lembar(
                    key: ValueKey('lembar-${e.key}'),
                    nilai: e.key,
                    jumlah: e.value,
                    onTap: () => _kurangiLembar(e.key),
                  ),
                _TombolUlangi(onTap: _ulangi),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Salah ketuk? Ketuk lembarnya untuk mengurangi.',
              style: tulisan(16, warna: Warna.redup),
            ),
          ] else if (_pakaiAngka && diterima > 0) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: _TombolUlangi(onTap: _ulangi),
            ),
          ],
        ],
      ),
    );
  }

  Widget _barisUang(List<int> nilai) {
    return Row(
      children: [
        for (var i = 0; i < nilai.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: TombolUang(
              nilai[i],
              key: ValueKey('uang-${nilai[i]}'),
              kecil: nilai.length > 2,
              lembar: _lembar[nilai[i]] ?? 0,
              onTap: () => _tambahLembar(nilai[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _Lembar extends StatelessWidget {
  const _Lembar({
    super.key,
    required this.nilai,
    required this.jumlah,
    required this.onTap,
  });

  final int nilai;
  final int jumlah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Kurangi satu lembar ${rp(nilai)}',
      excludeSemantics: true,
      child: Material(
        color: Warna.latar,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(lengkung),
          side: const BorderSide(color: Warna.garisTombol, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(lengkung),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    jumlah > 1 ? '${rp(nilai)} ×$jumlah' : rp(nilai),
                    style: tulisan(18, tebal: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  const Ikon('minus', ukuran: 22, tebal: 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TombolUlangi extends StatelessWidget {
  const _TombolUlangi({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(lengkung),
          side: const BorderSide(color: Warna.merah, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(lengkung),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Ikon('undo', ukuran: 22, warna: Warna.merah),
                  const SizedBox(width: 6),
                  Text(
                    'Ulangi',
                    style: tulisan(18, tebal: FontWeight.w600, warna: Warna.merah),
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

class LayarSelesai extends StatelessWidget {
  const LayarSelesai({super.key, required this.penjualan});

  final Penjualan penjualan;

  Future<void> _batalkan(BuildContext context) async {
    final toko = LingkupToko.pakai(context);
    final navigator = Navigator.of(context);
    final yakin = await tanya(
      context,
      judul: 'Batalkan penjualan ini?',
      isi: 'Stok dikembalikan. Anda kembali ke layar Terima uang.',
      ya: 'Ya, batalkan',
    );
    if (!yakin) return;
    try {
      await toko.batalkan(penjualan);
      // Belanjaannya muncul lagi, jadi langsung bisa menerima uang ulang.
      await navigator.pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const LayarBayar()),
        (r) => r.isFirst,
      );
    } catch (_) {
      if (context.mounted) kabarGagal(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final putih = tulisan(18, warna: Colors.white);
    final id = penjualan.idPelanggan;
    final kredit = id != null;
    final nama = id == null
        ? ''
        : LingkupToko.lihat(context).saldoPelanggan(id)?.pelanggan.nama ?? '';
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
                              kredit ? 'Kredit tercatat' : 'Kembalian',
                              style: tulisan(22, warna: Colors.white),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Rp${rp(kredit ? penjualan.kredit : penjualan.kembalian)}',
                                style: tulisan(
                                  56,
                                  tebal: FontWeight.w700,
                                  warna: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              kredit
                                  ? 'untuk $nama'
                                      '${penjualan.diterima > 0 ? ', dibayar ${rp(penjualan.diterima)}' : ''}'
                                  : 'Total ${rp(penjualan.total)}, '
                                      'diterima ${rp(penjualan.diterima)}',
                              textAlign: TextAlign.center,
                              style: putih,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(tepi),
                    child: Catatan(
                      kredit
                          ? 'Sudah tersimpan di Kredit. Stok ikut berkurang.'
                          : 'Sudah tersimpan. Stok ikut berkurang.',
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
