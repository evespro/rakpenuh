import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../gaya.dart';
import '../model.dart';
import '../toko.dart';
import 'kredit.dart';

/// Keterangan jatuh tempo yang mudah dibaca, dan apakah sudah lewat.
(String, bool) keteranganTempo(Tagihan t, DateTime sekarang) {
  final tempo = t.jatuhTempo;
  if (t.lunas) return ('Lunas', false);
  if (tempo == null) return ('Belum dibayar', false);
  final beda = awalHari(tempo).difference(awalHari(sekarang)).inDays;
  if (beda < 0) return ('Lewat ${-beda} hari', true);
  if (beda == 0) return ('Bayar hari ini', true);
  if (beda == 1) return ('Bayar besok', false);
  return ('Bayar $beda hari lagi', false);
}

class DaftarSales extends StatefulWidget {
  const DaftarSales({super.key});

  @override
  State<DaftarSales> createState() => _DaftarSalesState();
}

class _DaftarSalesState extends State<DaftarSales> {
  bool _lihatLunas = false;

  @override
  Widget build(BuildContext context) {
    final semua = LingkupToko.lihat(context).tagihan;
    final belum = [
      for (final t in semua)
        if (!t.lunas) t,
    ];
    final lunas = [
      for (final t in semua)
        if (t.lunas) t,
    ];
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
            children: [
              if (semua.isEmpty)
                const Catatan(
                  'Foto nota dari sales, lalu catat kapan harus dibayar. '
                  'Rakpenuh mengingatkan di hari jatuh tempo.',
                  ikon: 'nota',
                )
              else if (belum.isEmpty)
                const Catatan('Semua nota sales sudah lunas.', ikon: 'check'),
              for (final t in belum) ...[
                _BarisTagihan(t),
                const SizedBox(height: 10),
              ],
              if (lunas.isNotEmpty) ...[
                const SizedBox(height: 6),
                Tombol(
                  _lihatLunas
                      ? 'Sembunyikan yang lunas'
                      : 'Sudah lunas (${lunas.length})',
                  ikon: 'check',
                  jenis: Jenis.putih,
                  huruf: 18,
                  tinggi: 54,
                  onTap: () => setState(() => _lihatLunas = !_lihatLunas),
                ),
                if (_lihatLunas)
                  for (final t in lunas) ...[
                    const SizedBox(height: 10),
                    _BarisTagihan(t),
                  ],
              ],
            ],
          ),
        ),
        Kaki(anak: [
          Tombol(
            'Catat nota sales',
            ikon: 'nota',
            tinggi: 64,
            huruf: 20,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LayarNotaBaru()),
            ),
          ),
        ]),
      ],
    );
  }
}

class _BarisTagihan extends StatelessWidget {
  const _BarisTagihan(this.t);

  final Tagihan t;

  @override
  Widget build(BuildContext context) {
    final (ket, mendesak) = keteranganTempo(t, DateTime.now());
    return Semantics(
      button: true,
      child: Kartu(
        garis: mendesak ? Warna.merah : Warna.garis,
        tebalGaris: mendesak ? 2 : 1,
        onTap: () {
          // Pesan "tersimpan" jangan menutupi tombol di layar berikutnya.
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => LayarTagihan(id: t.id!)),
          );
        },
        child: Row(
          children: [
            _FotoNota(t.foto, ukuran: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.sales,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tulisan(20, tebal: FontWeight.w600),
                  ),
                  Text(
                    ket,
                    style: tulisan(
                      16,
                      tebal: mendesak ? FontWeight.w700 : FontWeight.w400,
                      warna: mendesak ? Warna.merah : Warna.redup,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              rp(t.lunas ? t.jumlah : t.sisa),
              style: tulisan(22, tebal: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _FotoNota extends StatelessWidget {
  const _FotoNota(this.foto, {required this.ukuran});

  final String? foto;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final nama = foto;
    final folder = folderFoto;
    if (nama == null || folder == null) {
      return Container(
        width: ukuran,
        height: ukuran,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Warna.latar,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Ikon('nota', ukuran: ukuran * .55, warna: Warna.redup),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        File('$folder/$nama'),
        width: ukuran,
        height: ukuran,
        fit: BoxFit.cover,
        cacheWidth: (ukuran * 3).round(),
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => SizedBox(width: ukuran, height: ukuran),
      ),
    );
  }
}

enum _Langkah { foto, sales, jumlah, tempo }

/// Mencatat nota sales langkah demi langkah: foto, sales, jumlah, jatuh tempo.
class LayarNotaBaru extends StatefulWidget {
  const LayarNotaBaru({super.key});

  @override
  State<LayarNotaBaru> createState() => _LayarNotaBaruState();
}

class _LayarNotaBaruState extends State<LayarNotaBaru> {
  _Langkah _langkah = _Langkah.foto;
  String? _foto;
  String? _sales;
  int _jumlah = 0;
  bool _menyimpan = false;

  void _mundur() {
    if (_langkah == _Langkah.foto) {
      Navigator.of(context).pop();
    } else {
      setState(() => _langkah = _Langkah.values[_langkah.index - 1]);
    }
  }

  Future<void> _ambilFoto(ImageSource sumber) async {
    final folder = folderFoto;
    if (folder == null) return;
    try {
      final hasil = await ImagePicker().pickImage(
        source: sumber,
        maxWidth: 1400,
        maxHeight: 1400,
        imageQuality: 75,
      );
      if (hasil == null || !mounted) return;
      final nama = 'nota-${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(hasil.path).copy('$folder/$nama');
      if (mounted) {
        setState(() {
          _foto = nama;
          _langkah = _Langkah.sales;
        });
      }
    } catch (_) {
      if (mounted) kabarGagal(context);
    }
  }

  Future<void> _salesBaru() async {
    final nama = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const LayarNamaOrang(
          judul: 'Sales baru',
          contoh: 'Contoh: Pak Budi (sembako)',
        ),
      ),
    );
    if (nama != null && mounted) {
      setState(() {
        _sales = nama;
        _langkah = _Langkah.jumlah;
      });
    }
  }

  Future<void> _simpan(DateTime? tempo, {bool lunas = false}) async {
    if (_menyimpan) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _menyimpan = true);
    try {
      await LingkupToko.pakai(context).catatTagihan(
        Tagihan(
          sales: _sales!,
          jumlah: _jumlah,
          jatuhTempo: tempo,
          foto: _foto,
          dibuat: DateTime.now(),
        ),
        lunasSekarang: lunas,
      );
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: Warna.hijau,
          content: Text(
            lunas
                ? 'Nota tercatat, sudah dibayar.'
                : 'Nota tercatat. Kami ingatkan saat jatuh tempo.',
            style: tulisan(18, warna: Colors.white),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      kabarGagal(context);
    }
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final tanggal = await showDatePicker(
      context: context,
      initialDate: sekarang.add(const Duration(days: 7)),
      firstDate: sekarang,
      lastDate: sekarang.add(const Duration(days: 120)),
      helpText: 'Bayar tanggal berapa?',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (tanggal != null) await _simpan(tanggal);
  }

  @override
  Widget build(BuildContext context) {
    final nomor = _langkah.index + 1;
    return PopScope(
      canPop: _langkah == _Langkah.foto,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) _mundur();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Kepala('Nota sales', sub: 'Langkah $nomor dari 4'),
              Expanded(child: _isi()),
              if (_langkah == _Langkah.jumlah)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: tepi),
                  child: PapanAngka(
                    onTekan: (t) =>
                        setState(() => _jumlah = tekanAngka(_jumlah, t)),
                  ),
                ),
              Kaki(anak: [
                BarisKembali(
                  onKembali: _mundur,
                  utama: switch (_langkah) {
                    _Langkah.foto => Tombol(
                        'Lewati foto',
                        ikon: 'next',
                        jenis: Jenis.putih,
                        tinggi: 68,
                        huruf: 18,
                        onTap: () => setState(() => _langkah = _Langkah.sales),
                      ),
                    _Langkah.jumlah => Tombol(
                        'Lanjut',
                        ikon: 'next',
                        tinggi: 68,
                        huruf: 20,
                        onTap: _jumlah > 0
                            ? () => setState(() => _langkah = _Langkah.tempo)
                            : null,
                      ),
                    _ => null,
                  },
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _isi() {
    final daftar = <Widget>[];
    switch (_langkah) {
      case _Langkah.foto:
        daftar.addAll([
          _judul('Foto notanya dulu'),
          const Catatan(
            'Supaya tidak lupa isi nota dan nota aslinya boleh hilang.',
            ikon: 'cam',
          ),
          Tombol(
            'Ambil foto nota',
            ikon: 'cam',
            tinggi: 68,
            onTap: () => _ambilFoto(ImageSource.camera),
          ),
          Tombol(
            'Pilih dari galeri',
            ikon: 'nota',
            jenis: Jenis.putih,
            onTap: () => _ambilFoto(ImageSource.gallery),
          ),
        ]);
      case _Langkah.sales:
        final nama = LingkupToko.lihat(context).namaSales;
        daftar.addAll([
          _judul('Dari sales siapa?'),
          Tombol(
            'Sales baru',
            ikon: 'plus',
            jenis: Jenis.putih,
            onTap: _salesBaru,
          ),
          for (final n in nama)
            Kartu(
              onTap: () => setState(() {
                _sales = n;
                _langkah = _Langkah.jumlah;
              }),
              child: Row(
                children: [
                  const Ikon('truck', ukuran: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(n, style: tulisan(20, tebal: FontWeight.w600)),
                  ),
                  const Ikon('next', ukuran: 24),
                ],
              ),
            ),
        ]);
      case _Langkah.jumlah:
        daftar.addAll([
          _judul('Berapa jumlah di nota?'),
          Kartu(
            garis: Warna.hijau,
            tebalGaris: 2.5,
            child: Column(
              children: [
                Text(_sales ?? '', style: tulisan(18, warna: Warna.redup)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Rp${rp(_jumlah)}',
                    style: tulisan(40, tebal: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ]);
      case _Langkah.tempo:
        final sekarang = DateTime.now();
        DateTime nanti(int hari) =>
            DateTime(sekarang.year, sekarang.month, sekarang.day + hari);
        daftar.addAll([
          _judul('Kapan dibayar?'),
          Text(
            '${_sales ?? ''}, Rp${rp(_jumlah)}',
            style: tulisan(18, warna: Warna.redup),
          ),
          Tombol(
            'Sudah dibayar tunai',
            ikon: 'cash',
            jenis: Jenis.putih,
            onTap: _menyimpan ? null : () => _simpan(null, lunas: true),
          ),
          Tombol(
            '7 hari lagi, ${tanggalPendek(nanti(7))}',
            ikon: 'cal',
            jenis: Jenis.putih,
            huruf: 18,
            onTap: _menyimpan ? null : () => _simpan(nanti(7)),
          ),
          Tombol(
            '14 hari lagi, ${tanggalPendek(nanti(14))}',
            ikon: 'cal',
            jenis: Jenis.putih,
            huruf: 18,
            onTap: _menyimpan ? null : () => _simpan(nanti(14)),
          ),
          Tombol(
            'Pilih tanggal lain',
            ikon: 'cal',
            jenis: Jenis.putih,
            huruf: 18,
            onTap: _menyimpan ? null : _pilihTanggal,
          ),
        ]);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
      children: [
        for (var i = 0; i < daftar.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          daftar[i],
        ],
      ],
    );
  }

  Widget _judul(String t) => Text(t, style: tulisan(22, tebal: FontWeight.w700));
}

/// Satu nota sales: foto, sisa, jatuh tempo, dan bayar.
class LayarTagihan extends StatelessWidget {
  const LayarTagihan({super.key, required this.id});

  final int id;

  Future<void> _hapus(BuildContext context) async {
    final toko = LingkupToko.pakai(context);
    final navigator = Navigator.of(context);
    final yakin = await tanya(
      context,
      judul: 'Hapus nota ini?',
      isi: 'Pakai ini kalau notanya salah catat.',
      ya: 'Ya, hapus',
    );
    if (!yakin) return;
    await toko.hapusTagihan(id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = LingkupToko.lihat(context).cariTagihan(id);
    if (t == null) return const Scaffold();
    final (ket, mendesak) = keteranganTempo(t, DateTime.now());
    final tempo = t.jatuhTempo;
    final foto = t.foto;
    final folder = folderFoto;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala(
              t.sales,
              sub: 'Nota ${tanggalPendek(t.dibuat)}',
              kanan: TombolIkon(
                'trash',
                label: 'Hapus nota',
                ukuran: 48,
                onTap: () => _hapus(context),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                children: [
                  Kartu(
                    garis: mendesak ? Warna.merah : Warna.garis,
                    tebalGaris: mendesak ? 2 : 1,
                    child: Column(
                      children: [
                        _isi('Jumlah nota', rp(t.jumlah)),
                        _isi('Sudah dibayar', rp(t.dibayar)),
                        _isi('Sisa', rp(t.sisa > 0 ? t.sisa : 0), tebal: true),
                        _isi(
                          'Jatuh tempo',
                          tempo == null ? '-' : tanggalPendek(tempo),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ket,
                          style: tulisan(
                            18,
                            tebal: FontWeight.w700,
                            warna: mendesak ? Warna.merah : Warna.hijau,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (foto != null && folder != null) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(lengkung),
                      child: InteractiveViewer(
                        maxScale: 4,
                        child: Image.file(
                          File('$folder/$foto'),
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                          errorBuilder: (_, _, _) => const Catatan(
                            'Foto nota tidak ditemukan.',
                            ikon: 'warn',
                            warna: Warna.jingga,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Cubit foto untuk memperbesar.',
                        style: tulisan(16, warna: Warna.redup),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Kaki(anak: [
              BarisKembali(
                utama: Tombol(
                  'Bayar sales',
                  ikon: 'cash',
                  tinggi: 68,
                  huruf: 20,
                  onTap: t.lunas
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LayarBayarSales(id: id),
                            ),
                          ),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _isi(String label, String nilai, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: tulisan(18))),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: tulisan(
                tebal ? 24 : 20,
                tebal: tebal ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Membayar nota sales, lunas atau sebagian.
class LayarBayarSales extends StatefulWidget {
  const LayarBayarSales({super.key, required this.id});

  final int id;

  @override
  State<LayarBayarSales> createState() => _LayarBayarSalesState();
}

class _LayarBayarSalesState extends State<LayarBayarSales> {
  int _jumlah = 0;
  bool _menyimpan = false;

  Future<void> _simpan(int jumlah) async {
    if (_menyimpan) return;
    final navigator = Navigator.of(context);
    setState(() => _menyimpan = true);
    try {
      await LingkupToko.pakai(context).bayarTagihan(widget.id, jumlah);
      navigator.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      kabarGagal(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = LingkupToko.lihat(context).cariTagihan(widget.id);
    if (t == null) return const Scaffold();
    final sisa = t.sisa > 0 ? t.sisa : 0;
    final lebih = _jumlah > sisa;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala('Bayar sales', sub: t.sales),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                children: [
                  Tombol(
                    'Lunas, Rp${rp(sisa)}',
                    ikon: 'check',
                    jenis: Jenis.hijau,
                    tinggi: 64,
                    onTap: _menyimpan ? null : () => _simpan(sisa),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Atau bayar sebagian',
                    style: tulisan(18, tebal: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Kartu(
                    garis: Warna.hijau,
                    tebalGaris: 2.5,
                    child: Row(
                      children: [
                        Expanded(child: Text('Dibayar', style: tulisan(18))),
                        Text(
                          rp(_jumlah),
                          style: tulisan(28, tebal: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  if (_jumlah > 0) ...[
                    const SizedBox(height: 10),
                    Catatan(
                      lebih
                          ? 'Lebih dari sisa nota (${rp(sisa)}).'
                          : 'Sisa nota jadi ${rp(sisa - _jumlah)}.',
                      ikon: lebih ? 'warn' : 'check',
                      warna: lebih ? Warna.jingga : Warna.hijauMuda,
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: tepi),
              child: PapanAngka(
                onTekan: (t) => setState(() => _jumlah = tekanAngka(_jumlah, t)),
              ),
            ),
            Kaki(anak: [
              BarisKembali(
                utama: Tombol(
                  'Simpan',
                  ikon: 'check',
                  tinggi: 68,
                  huruf: 20,
                  onTap: _jumlah > 0 && !lebih && !_menyimpan
                      ? () => _simpan(_jumlah)
                      : null,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
