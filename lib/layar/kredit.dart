import 'package:flutter/material.dart';

import '../gaya.dart';
import '../model.dart';
import '../suara.dart';
import '../toko.dart';
import 'barang.dart';
import 'sales.dart';

/// Menu Kredit: kredit pelanggan dan kredit toko ke sales.
class LayarKredit extends StatefulWidget {
  const LayarKredit({super.key});

  @override
  State<LayarKredit> createState() => LayarKreditState();
}

class LayarKreditState extends State<LayarKredit> {
  bool _sales = false;

  /// Dipakai pengingat jatuh tempo untuk langsung membuka daftar sales.
  void bukaSales() => setState(() => _sales = true);

  @override
  Widget build(BuildContext context) {
    final toko = LingkupToko.lihat(context);
    return Column(
      children: [
        const Kepala('Kredit', kembali: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
          child: Row(
            children: [
              Expanded(
                child: _Pilihan(
                  judul: 'Pelanggan',
                  keterangan: 'Belum bayar ke toko',
                  nilai: toko.totalKreditPelanggan,
                  aktif: !_sales,
                  onTap: () => setState(() => _sales = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Pilihan(
                  judul: 'Ke sales',
                  keterangan: 'Toko belum bayar',
                  nilai: toko.totalKeSales,
                  aktif: _sales,
                  onTap: () => setState(() => _sales = true),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _sales ? const DaftarSales() : const _DaftarPelanggan()),
      ],
    );
  }
}

class _Pilihan extends StatelessWidget {
  const _Pilihan({
    required this.judul,
    required this.keterangan,
    required this.nilai,
    required this.aktif,
    required this.onTap,
  });

  final String judul;
  final String keterangan;
  final int nilai;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: aktif,
      child: Kartu(
        onTap: onTap,
        warna: aktif ? Warna.hijauMuda : Colors.white,
        garis: aktif ? Warna.hijau : Warna.garis,
        tebalGaris: aktif ? 2.5 : 1,
        isi: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: tulisan(18, tebal: FontWeight.w700)),
            Text(
              keterangan,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tulisan(16, warna: Warna.redup),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Rp${rp(nilai)}',
                style: tulisan(22, tebal: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaftarPelanggan extends StatefulWidget {
  const _DaftarPelanggan();

  @override
  State<_DaftarPelanggan> createState() => _DaftarPelangganState();
}

class _DaftarPelangganState extends State<_DaftarPelanggan> {
  bool _lihatLunas = false;

  @override
  Widget build(BuildContext context) {
    final semua = LingkupToko.lihat(context).pelanggan;
    final belum = [
      for (final p in semua)
        if (p.saldo > 0) p,
    ];
    final lunas = [
      for (final p in semua)
        if (p.saldo <= 0) p,
    ];
    if (semua.isEmpty) {
      return const _Kosong(
        'Belum ada yang kredit',
        'Saat pembeli belum bisa bayar, ketuk Kredit di layar Terima uang.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 16),
      children: [
        if (belum.isEmpty)
          const Catatan('Semua pelanggan sudah lunas.', ikon: 'check'),
        for (final p in belum) ...[
          BarisPelanggan(p, onTap: () => _buka(context, p)),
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
            for (final p in lunas) ...[
              const SizedBox(height: 10),
              BarisPelanggan(p, onTap: () => _buka(context, p)),
            ],
        ],
      ],
    );
  }

  void _buka(BuildContext context, SaldoPelanggan p) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LayarPelanggan(idPelanggan: p.pelanggan.id!),
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong(this.judul, this.isi);

  final String judul;
  final String isi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Ikon('book', ukuran: 72, warna: Warna.hijau, tebal: 1.6),
            const SizedBox(height: 12),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: tulisan(22, tebal: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              isi,
              textAlign: TextAlign.center,
              style: tulisan(18, warna: Warna.redup),
            ),
          ],
        ),
      ),
    );
  }
}

class BarisPelanggan extends StatelessWidget {
  const BarisPelanggan(this.p, {super.key, required this.onTap, this.tambahan});

  final SaldoPelanggan p;
  final VoidCallback onTap;

  /// Kredit baru yang akan ditambahkan, untuk layar "Siapa yang kredit?".
  final int? tambahan;

  @override
  Widget build(BuildContext context) {
    final tambah = tambahan;
    return Semantics(
      button: true,
      child: Kartu(
        onTap: onTap,
        isi: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.pelanggan.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tulisan(20, tebal: FontWeight.w600),
                  ),
                  Text(
                    p.saldo > 0
                        ? 'Terakhir ${jarakHari(p.terakhir, DateTime.now())}'
                        : 'Lunas',
                    style: tulisan(16, warna: Warna.redup),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  rp(p.saldo > 0 ? p.saldo : 0),
                  style: tulisan(22, tebal: FontWeight.w700),
                ),
                if (tambah != null)
                  Text(
                    'jadi ${rp((p.saldo > 0 ? p.saldo : 0) + tambah)}',
                    style: tulisan(16, warna: Warna.redup),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Memilih pelanggan saat menjual secara kredit. Mengembalikan nomornya.
class LayarSiapaKredit extends StatefulWidget {
  const LayarSiapaKredit({super.key, required this.jumlah});

  /// Kredit yang akan dicatat.
  final int jumlah;

  @override
  State<LayarSiapaKredit> createState() => _LayarSiapaKreditState();
}

class _LayarSiapaKreditState extends State<LayarSiapaKredit> {
  final _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Future<void> _pilih(int id, String nama, int saldo) async {
    final navigator = Navigator.of(context);
    final yakin = await tanya(
      context,
      judul: 'Kredit untuk $nama?',
      isi: 'Rp${rp(widget.jumlah)} dicatat. Kreditnya jadi '
          'Rp${rp((saldo > 0 ? saldo : 0) + widget.jumlah)}.',
      ya: 'Ya, catat',
      tidak: 'Ganti orang',
      bahaya: false,
    );
    if (yakin) navigator.pop(id);
  }

  Future<void> _orangBaru() async {
    final toko = LingkupToko.pakai(context);
    final nama = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const LayarNamaOrang()),
    );
    if (nama == null || !mounted) return;
    final id = await toko.tambahPelanggan(nama);
    if (mounted) await _pilih(id, nama, 0);
  }

  @override
  Widget build(BuildContext context) {
    final semua = LingkupToko.lihat(context).pelanggan;
    final kata = _cari.text.trim().toLowerCase();
    final daftar = [
      for (final p in semua)
        if (kata.isEmpty || p.pelanggan.nama.toLowerCase().contains(kata)) p,
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala('Siapa yang kredit?', sub: 'Rp${rp(widget.jumlah)}'),
            Padding(
              padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
              child: Tombol(
                'Orang baru',
                ikon: 'plus',
                jenis: Jenis.putih,
                onTap: _orangBaru,
              ),
            ),
            if (semua.length > 6)
              Padding(
                padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                child: KotakTulis(
                  label: 'Cari nama',
                  contoh: 'Ketik sebagian nama',
                  isi: _cari,
                  onUbah: (_) => setState(() {}),
                ),
              ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                itemCount: daftar.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => BarisPelanggan(
                  daftar[i],
                  tambahan: widget.jumlah,
                  onTap: () => _pilih(
                    daftar[i].pelanggan.id!,
                    daftar[i].pelanggan.nama,
                    daftar[i].saldo,
                  ),
                ),
              ),
            ),
            const Kaki(anak: [BarisKembali()]),
          ],
        ),
      ),
    );
  }
}

/// Menulis nama orang (pelanggan atau sales). Mengembalikan namanya.
class LayarNamaOrang extends StatefulWidget {
  const LayarNamaOrang({
    super.key,
    this.judul = 'Orang baru',
    this.contoh = 'Contoh: Bu Rina',
  });

  final String judul;
  final String contoh;

  @override
  State<LayarNamaOrang> createState() => _LayarNamaOrangState();
}

class _LayarNamaOrangState extends State<LayarNamaOrang> {
  final _nama = TextEditingController();
  bool _mendengar = false;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _bicara() async {
    if (_mendengar) return;
    setState(() => _mendengar = true);
    final teks = await dengarkan();
    if (!mounted) return;
    setState(() {
      _mendengar = false;
      if (teks != null) {
        final pendek = teks.length > 32 ? teks.substring(0, 32) : teks;
        _nama.value = TextEditingValue(
          text: pendek,
          selection: TextSelection.collapsed(offset: pendek.length),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final nama = _nama.text.trim();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala(widget.judul),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 4, tepi, 12),
                children: [
                  KotakTulis(
                    label: 'Namanya siapa?',
                    contoh: widget.contoh,
                    isi: _nama,
                    batas: 32,
                    onUbah: (_) => setState(() {}),
                    ujung: TombolIkon(
                      'mic',
                      label: 'Sebutkan nama dengan suara',
                      ukuran: 60,
                      garis: Warna.hijau,
                      warna: Warna.hijau,
                      onTap: _mendengar ? null : _bicara,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Catatan(
                    'Tulis nama yang mudah Anda kenali, '
                    'misalnya "Bu Rina RT 3".',
                    ikon: 'edit',
                  ),
                ],
              ),
            ),
            Kaki(anak: [
              BarisKembali(
                utama: Tombol(
                  'Lanjut',
                  ikon: 'next',
                  tinggi: 68,
                  huruf: 20,
                  onTap: nama.isEmpty
                      ? null
                      : () => Navigator.of(context).pop(nama),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Kredit satu pelanggan: sisanya, riwayat, dan tombol terima bayaran.
class LayarPelanggan extends StatefulWidget {
  const LayarPelanggan({super.key, required this.idPelanggan});

  final int idPelanggan;

  @override
  State<LayarPelanggan> createState() => _LayarPelangganState();
}

class _LayarPelangganState extends State<LayarPelanggan> {
  Future<List<Object>>? _riwayat;
  int _saldoTerakhir = -1;

  @override
  Widget build(BuildContext context) {
    final toko = LingkupToko.lihat(context);
    final p = toko.saldoPelanggan(widget.idPelanggan);
    if (p == null) return const Scaffold();
    // Riwayat dimuat ulang setiap kreditnya berubah.
    if (_riwayat == null || _saldoTerakhir != p.saldo) {
      _saldoTerakhir = p.saldo;
      _riwayat = toko.riwayatPelanggan(widget.idPelanggan);
    }
    final saldo = p.saldo > 0 ? p.saldo : 0;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala(p.pelanggan.nama, sub: 'Kredit pelanggan'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: Warna.gradasiHijau,
                      borderRadius: BorderRadius.circular(lengkung),
                    ),
                    child: Column(
                      children: [
                        Text(
                          saldo > 0 ? 'Belum dibayar' : 'Sudah lunas',
                          style: tulisan(18, warna: Colors.white),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Rp${rp(saldo)}',
                            style: tulisan(
                              40,
                              tebal: FontWeight.w700,
                              warna: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Riwayat', style: tulisan(18, tebal: FontWeight.w700)),
                  const SizedBox(height: 8),
                  FutureBuilder<List<Object>>(
                    future: _riwayat,
                    builder: (context, hasil) {
                      final data = hasil.data;
                      if (data == null) return const SizedBox(height: 60);
                      return Column(
                        children: [
                          for (final r in data) ...[
                            _BarisRiwayat(r),
                            const SizedBox(height: 8),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            Kaki(anak: [
              BarisKembali(
                utama: Tombol(
                  'Terima bayaran',
                  ikon: 'cash',
                  tinggi: 68,
                  huruf: 20,
                  onTap: saldo == 0
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LayarTerimaBayaran(
                                idPelanggan: widget.idPelanggan,
                              ),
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
}

class _BarisRiwayat extends StatelessWidget {
  const _BarisRiwayat(this.r);

  final Object r;

  @override
  Widget build(BuildContext context) {
    final jual = r is Penjualan ? r as Penjualan : null;
    final bayar = r is BayarKredit ? r as BayarKredit : null;
    final waktu = jual?.waktu ?? bayar!.waktu;
    final barang = jual == null
        ? ''
        : jual.baris.map((b) => b.jumlah > 1 ? '${b.nama} ×${b.jumlah}' : b.nama).join(', ');
    return Kartu(
      warna: jual == null ? Warna.hijauMuda : Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Ikon(jual == null ? 'cash' : 'cart', ukuran: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  jual == null ? 'Membayar' : 'Kredit',
                  style: tulisan(18, tebal: FontWeight.w600),
                ),
                Text(
                  tanggalPendek(waktu),
                  style: tulisan(16, warna: Warna.redup),
                ),
                if (barang.isNotEmpty)
                  Text(
                    barang,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: tulisan(16, warna: Warna.redup),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            jual == null ? '-${rp(bayar!.jumlah)}' : '+${rp(jual.kredit)}',
            style: tulisan(20, tebal: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Mencatat uang yang dibayarkan pelanggan untuk kreditnya.
class LayarTerimaBayaran extends StatefulWidget {
  const LayarTerimaBayaran({super.key, required this.idPelanggan});

  final int idPelanggan;

  @override
  State<LayarTerimaBayaran> createState() => _LayarTerimaBayaranState();
}

class _LayarTerimaBayaranState extends State<LayarTerimaBayaran> {
  int _jumlah = 0;
  bool _menyimpan = false;

  Future<void> _simpan(int jumlah) async {
    if (_menyimpan) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _menyimpan = true);
    try {
      await LingkupToko.pakai(context).terimaBayaran(widget.idPelanggan, jumlah);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: Warna.hijau,
          content: Text(
            'Bayaran Rp${rp(jumlah)} tercatat.',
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

  @override
  Widget build(BuildContext context) {
    final p = LingkupToko.lihat(context).saldoPelanggan(widget.idPelanggan);
    if (p == null) return const Scaffold();
    final saldo = p.saldo > 0 ? p.saldo : 0;
    final lebih = _jumlah > saldo;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala('Terima bayaran', sub: p.pelanggan.nama),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                children: [
                  Tombol(
                    'Lunas, Rp${rp(saldo)}',
                    ikon: 'check',
                    jenis: Jenis.hijau,
                    tinggi: 64,
                    onTap: _menyimpan ? null : () => _simpan(saldo),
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
                          ? 'Lebih dari kreditnya (${rp(saldo)}).'
                          : 'Sisa kredit jadi ${rp(saldo - _jumlah)}.',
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
