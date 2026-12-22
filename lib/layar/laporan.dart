import 'package:flutter/material.dart';

import '../gaya.dart';
import '../model.dart';
import '../toko.dart';

/// Menu Laporan: hasil jualan hari ini, atau hari sebelumnya.
class LayarLaporan extends StatefulWidget {
  const LayarLaporan({super.key});

  @override
  State<LayarLaporan> createState() => _LayarLaporanState();
}

class _LayarLaporanState extends State<LayarLaporan> {
  int _mundur = 0;

  @override
  Widget build(BuildContext context) {
    final toko = LingkupToko.lihat(context);
    final hari = awalHari(DateTime.now()).subtract(Duration(days: _mundur));
    final hariIni = _mundur == 0;
    return Column(
      children: [
        Kepala(
          hariIni ? 'Hasil jualan hari ini' : 'Hasil jualan',
          kembali: false,
          sub: tanggalPendek(hari),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 10),
          child: Row(
            children: [
              TombolIkon(
                'back',
                label: 'Hari sebelumnya',
                onTap: () => setState(() => _mundur++),
              ),
              Expanded(
                child: Text(
                  hariIni ? 'Hari ini' : jarakHari(hari, DateTime.now()),
                  textAlign: TextAlign.center,
                  style: tulisan(18, tebal: FontWeight.w600),
                ),
              ),
              TombolIkon(
                'next',
                label: 'Hari berikutnya',
                onTap: hariIni ? null : () => setState(() => _mundur--),
              ),
            ],
          ),
        ),
        Expanded(
          // Dimuat ulang setiap ada penjualan atau perubahan lain.
          child: FutureBuilder<(Ringkasan, TutupHari?)>(
            future: _muat(toko, hari),
            builder: (context, hasil) {
              final data = hasil.data;
              if (data == null) return const SizedBox.shrink();
              return IsiRingkasan(ringkasan: data.$1, tutup: data.$2);
            },
          ),
        ),
        if (hariIni)
          Kaki(anak: [
            Tombol(
              toko.tutupHariIni == null ? 'Tutup toko' : 'Hitung ulang laci',
              ikon: 'door',
              tinggi: 64,
              huruf: 20,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LayarTutup()),
              ),
            ),
          ]),
      ],
    );
  }
}

Future<(Ringkasan, TutupHari?)> _muat(Toko toko, DateTime hari) async =>
    (await toko.ringkasan(hari), await toko.tutupTanggal(hari));

class IsiRingkasan extends StatelessWidget {
  const IsiRingkasan({super.key, required this.ringkasan, this.tutup});

  final Ringkasan ringkasan;
  final TutupHari? tutup;

  @override
  Widget build(BuildContext context) {
    final r = ringkasan;
    final selesai = tutup;
    final selisih = selesai?.selisih;
    return ListView(
      padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: Warna.gradasiHijau,
            borderRadius: BorderRadius.circular(lengkung),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total jualan', style: tulisan(18, warna: Colors.white)),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Rp${rp(r.totalJual)}',
                  style: tulisan(40, tebal: FontWeight.w700, warna: Colors.white),
                ),
              ),
              Text(
                '${r.transaksi} kali jualan',
                style: tulisan(18, warna: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Kartu(
          child: Column(
            children: [
              _baris('Uang tunai dari jualan', r.tunaiJual),
              _baris('Kredit baru', r.kreditBaru),
              _baris('Bayaran kredit masuk', r.bayaranKredit),
              _baris('Dibayar ke sales', -r.bayarSales),
              const Divider(color: Warna.garis, height: 18),
              _baris('Uang laci bertambah', r.uangMasuk, tebal: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Kartu(
          child: Row(
            children: [
              const Ikon('chart', ukuran: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  r.adaTanpaHargaBeli
                      ? 'Untung (sebagian barang belum ada harga beli)'
                      : 'Untung',
                  style: tulisan(18),
                ),
              ),
              Text(rp(r.untung), style: tulisan(22, tebal: FontWeight.w700)),
            ],
          ),
        ),
        if (r.laris.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Paling laku', style: tulisan(18, tebal: FontWeight.w700)),
          const SizedBox(height: 6),
          for (final (nama, jumlah) in r.laris)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tulisan(18),
                    ),
                  ),
                  Text(
                    '$jumlah terjual',
                    style: tulisan(18, tebal: FontWeight.w600),
                  ),
                ],
              ),
            ),
        ],
        if (selesai != null) ...[
          const SizedBox(height: 12),
          Catatan(
            selisih == null
                ? 'Toko ditutup jam ${jamTeks(selesai.waktu.hour * 60 + selesai.waktu.minute)}.'
                : selisih == 0
                    ? 'Uang di laci cocok.'
                    : selisih < 0
                        ? 'Laci kurang ${rp(-selisih)}${_alasan(selesai.alasan)}'
                        : 'Laci lebih ${rp(selisih)}${_alasan(selesai.alasan)}',
            ikon: selisih == null || selisih == 0 ? 'check' : 'warn',
            warna: selisih == null || selisih == 0 ? Warna.hijauMuda : Warna.jingga,
          ),
        ],
      ],
    );
  }

  String _alasan(String? a) => a == null || a.isEmpty ? '.' : ': $a.';

  Widget _baris(String label, int nilai, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: tulisan(18, tebal: tebal ? FontWeight.w700 : FontWeight.w400),
            ),
          ),
          Text(
            nilai < 0 ? '-${rp(-nilai)}' : rp(nilai),
            style: tulisan(
              tebal ? 24 : 20,
              tebal: tebal ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

enum _Tahap { tanya, modal, laci, hasil }

/// Menutup toko, dengan menghitung uang di laci kalau mau.
class LayarTutup extends StatefulWidget {
  const LayarTutup({super.key});

  @override
  State<LayarTutup> createState() => _LayarTutupState();
}

class _LayarTutupState extends State<LayarTutup> {
  _Tahap _tahap = _Tahap.tanya;
  int _modal = 0;
  int _laci = 0;
  bool _mulaiBaru = true;
  String? _alasan;
  Ringkasan? _ringkasan;
  bool _menyimpan = false;

  static const _pilihanAlasan = [
    'Lupa dicatat',
    'Diambil untuk keperluan rumah',
    'Salah kembalian',
    'Tidak tahu',
  ];

  @override
  void initState() {
    super.initState();
    final toko = LingkupToko.pakai(context);
    toko.ringkasan(DateTime.now()).then((r) {
      if (mounted) setState(() => _ringkasan = r);
    });
    toko.modalTerakhir().then((m) {
      if (mounted && m != null) setState(() => _modal = m);
    });
  }

  int get _seharusnya => _modal + (_ringkasan?.uangMasuk ?? 0);

  Future<void> _tutup({bool hitung = true}) async {
    if (_menyimpan) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _menyimpan = true);
    final sekarang = DateTime.now();
    try {
      await LingkupToko.pakai(context).tutupToko(
        TutupHari(
          tanggal: kunciHari(sekarang),
          waktu: sekarang,
          modal: hitung ? _modal : null,
          laci: hitung ? _laci : null,
          seharusnya: hitung ? _seharusnya : null,
          alasan: hitung ? _alasan : null,
        ),
      );
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: Warna.hijau,
          content: Text(
            'Toko ditutup. Catatan hari ini tersimpan aman.',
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

  void _mundur() {
    if (_tahap == _Tahap.tanya) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _tahap = _Tahap.values[_tahap.index - 1];
        _mulaiBaru = true;
      });
    }
  }

  void _tekan(String t) {
    int baru(int lama) => tekanAngka(_mulaiBaru && t != 'hapus' ? 0 : lama, t);
    setState(() {
      if (_tahap == _Tahap.modal) _modal = baru(_modal);
      if (_tahap == _Tahap.laci) _laci = baru(_laci);
      _mulaiBaru = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = _ringkasan;
    return PopScope(
      canPop: _tahap == _Tahap.tanya,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) _mundur();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const Kepala('Tutup toko'),
              Expanded(child: _isi(r)),
              if (_tahap == _Tahap.modal || _tahap == _Tahap.laci)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: tepi),
                  child: PapanAngka(onTekan: _tekan),
                ),
              Kaki(anak: [
                BarisKembali(
                  onKembali: _mundur,
                  utama: switch (_tahap) {
                    _Tahap.tanya => Tombol(
                        'Hitung laci',
                        ikon: 'cash',
                        tinggi: 68,
                        huruf: 20,
                        onTap: r == null
                            ? null
                            : () => setState(() => _tahap = _Tahap.modal),
                      ),
                    _Tahap.modal => Tombol(
                        'Lanjut',
                        ikon: 'next',
                        tinggi: 68,
                        huruf: 20,
                        onTap: () => setState(() {
                          _tahap = _Tahap.laci;
                          _mulaiBaru = true;
                        }),
                      ),
                    _Tahap.laci => Tombol(
                        'Lihat hasilnya',
                        ikon: 'next',
                        tinggi: 68,
                        huruf: 20,
                        onTap: () => setState(() => _tahap = _Tahap.hasil),
                      ),
                    _Tahap.hasil => Tombol(
                        'Tutup toko',
                        ikon: 'door',
                        tinggi: 68,
                        huruf: 20,
                        onTap: _menyimpan ? null : _tutup,
                      ),
                  },
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _isi(Ringkasan? r) {
    final daftar = <Widget>[];
    switch (_tahap) {
      case _Tahap.tanya:
        daftar.addAll([
          Text(
            'Mau hitung uang di laci?',
            style: tulisan(22, tebal: FontWeight.w700),
          ),
          const Catatan(
            'Tidak wajib. Gunanya untuk tahu apakah uang di laci '
            'sudah sesuai catatan.',
            ikon: 'cash',
          ),
          if (r != null)
            Kartu(
              child: Row(
                children: [
                  Expanded(child: Text('Total jualan hari ini', style: tulisan(18))),
                  Text(rp(r.totalJual), style: tulisan(22, tebal: FontWeight.w700)),
                ],
              ),
            ),
          Tombol(
            'Tutup saja, tanpa hitung',
            ikon: 'door',
            jenis: Jenis.putih,
            huruf: 18,
            onTap: _menyimpan ? null : () => _tutup(hitung: false),
          ),
        ]);
      case _Tahap.modal:
        daftar.addAll([
          Text(
            'Uang modal di laci tadi pagi?',
            style: tulisan(22, tebal: FontWeight.w700),
          ),
          _angka('Modal pagi', _modal),
          const Catatan(
            'Uang kembalian yang disiapkan sebelum buka. Isi 0 kalau tidak ada.',
            ikon: 'edit',
          ),
        ]);
      case _Tahap.laci:
        daftar.addAll([
          Text(
            'Berapa uang di laci sekarang?',
            style: tulisan(22, tebal: FontWeight.w700),
          ),
          _angka('Uang di laci', _laci),
          const Catatan('Hitung semua uang kertas dan receh.', ikon: 'cash'),
        ]);
      case _Tahap.hasil:
        final selisih = _laci - _seharusnya;
        daftar.addAll([
          Kartu(
            child: Column(
              children: [
                _baris('Modal pagi', _modal),
                _baris('Uang masuk hari ini', r?.uangMasuk ?? 0),
                _baris('Seharusnya di laci', _seharusnya, tebal: true),
                _baris('Uang di laci', _laci, tebal: true),
              ],
            ),
          ),
          Catatan(
            selisih == 0
                ? 'Cocok. Uang di laci sesuai catatan.'
                : selisih < 0
                    ? 'Laci kurang ${rp(-selisih)}.'
                    : 'Laci lebih ${rp(selisih)}.',
            ikon: selisih == 0 ? 'check' : 'warn',
            warna: selisih == 0 ? Warna.hijauMuda : Warna.jingga,
          ),
          if (selisih != 0) ...[
            Text(
              'Kira-kira kenapa? (boleh dilewati)',
              style: tulisan(18, tebal: FontWeight.w600),
            ),
            for (final a in _pilihanAlasan)
              Semantics(
                button: true,
                selected: _alasan == a,
                child: Kartu(
                  warna: _alasan == a ? Warna.hijauMuda : Colors.white,
                  garis: _alasan == a ? Warna.hijau : Warna.garis,
                  tebalGaris: _alasan == a ? 2.5 : 1,
                  onTap: () => setState(() => _alasan = _alasan == a ? null : a),
                  child: Text(a, style: tulisan(18)),
                ),
              ),
          ],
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

  Widget _angka(String label, int nilai) {
    return Kartu(
      garis: Warna.hijau,
      tebalGaris: 2.5,
      child: Row(
        children: [
          Expanded(child: Text(label, style: tulisan(18))),
          Text(rp(nilai), style: tulisan(30, tebal: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _baris(String label, int nilai, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: tulisan(18, tebal: tebal ? FontWeight.w700 : FontWeight.w400),
            ),
          ),
          Text(rp(nilai), style: tulisan(tebal ? 22 : 20, tebal: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Mengatur jam tutup toko.
class LayarJamTutup extends StatefulWidget {
  const LayarJamTutup({super.key});

  @override
  State<LayarJamTutup> createState() => _LayarJamTutupState();
}

class _LayarJamTutupState extends State<LayarJamTutup> {
  late int _menit = LingkupToko.pakai(context).jamTutup;

  void _geser(int n) => setState(() => _menit = (_menit + n) % (24 * 60));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Kepala('Jam tutup'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 8, tepi, 12),
                children: [
                  Text(
                    'Jam berapa toko biasanya tutup?',
                    textAlign: TextAlign.center,
                    style: tulisan(22, tebal: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      TombolIkon(
                        'minus',
                        label: 'Lebih awal 30 menit',
                        ukuran: 72,
                        garis: Warna.hijau,
                        warna: Warna.hijau,
                        onTap: () => _geser(-30),
                      ),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            jamTeks(_menit),
                            style: tulisan(56, tebal: FontWeight.w700),
                          ),
                        ),
                      ),
                      TombolIkon(
                        'plus',
                        label: 'Lebih lambat 30 menit',
                        ukuran: 72,
                        garis: Warna.hijau,
                        warna: Warna.hijau,
                        onTap: () => _geser(30),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Catatan(
                    'Jam ${jamTeks(_menit)} nanti, Rakpenuh mengingatkan '
                    'untuk melihat hasil jualan hari itu.',
                    ikon: 'bell',
                  ),
                ],
              ),
            ),
            Kaki(anak: [
              BarisKembali(
                utama: Tombol(
                  'Simpan',
                  ikon: 'check',
                  tinggi: 68,
                  huruf: 20,
                  onTap: () {
                    LingkupToko.pakai(context).ubahJamTutup(_menit);
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Muncul saat nama toko diketuk: tutup sekarang, ganti jam, tidak jualan.
Future<void> menuToko(BuildContext context) {
  final navigator = Navigator.of(context);
  final toko = LingkupToko.pakai(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Warna.latar,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Kaki(anak: [
          Text(
            'Toko',
            textAlign: TextAlign.center,
            style: tulisan(22, tebal: FontWeight.w700),
          ),
          Tombol(
            'Tutup sekarang',
            ikon: 'door',
            onTap: () {
              Navigator.of(sheet).pop();
              navigator.push(
                MaterialPageRoute<void>(builder: (_) => const LayarTutup()),
              );
            },
          ),
          Tombol(
            'Ganti jam tutup (${jamTeks(toko.jamTutup)})',
            ikon: 'clock',
            jenis: Jenis.putih,
            huruf: 18,
            onTap: () {
              Navigator.of(sheet).pop();
              navigator.push(
                MaterialPageRoute<void>(builder: (_) => const LayarJamTutup()),
              );
            },
          ),
          Tombol(
            toko.liburHariIni ? 'Jualan lagi hari ini' : 'Tidak jualan hari ini',
            ikon: 'pause',
            jenis: Jenis.putih,
            huruf: 18,
            onTap: () {
              Navigator.of(sheet).pop();
              toko.aturLiburHariIni(!toko.liburHariIni);
            },
          ),
        ]),
      ),
    ),
  );
}
