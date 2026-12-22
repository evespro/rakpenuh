import 'dart:async';

import 'package:flutter/material.dart';

import '../gaya.dart';
import '../model.dart';
import '../toko.dart';
import 'barang.dart';
import 'bayar.dart';
import 'belanjaan.dart';
import 'cari.dart';
import 'laporan.dart';

class LayarJualan extends StatelessWidget {
  const LayarJualan({super.key});

  @override
  Widget build(BuildContext context) {
    final toko = LingkupToko.lihat(context);
    return Column(
      children: [
        Kepala(
          'Jualan',
          kembali: false,
          sub: toko.liburHariIni
              ? 'Tidak jualan hari ini'
              : toko.tutupHariIni != null
                  ? 'Sudah tutup hari ini'
                  : 'Buka sampai ${jamTeks(toko.jamTutup)}',
          onTap: () => menuToko(context),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 10),
          child: Tombol(
            'Cari barang',
            ikon: 'cari',
            jenis: Jenis.putih,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LayarCari()),
            ),
          ),
        ),
        if (toko.perluPetunjukTahan && toko.barang.isNotEmpty)
          const _PetunjukTahan(),
        Expanded(
          child: toko.barang.isEmpty
              ? _Kosong(onTambah: () => tambahBarangBaru(context))
              : KotakBarang(barang: toko.barang),
        ),
        const BatangTotal(),
      ],
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong({required this.onTambah});

  final VoidCallback onTambah;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Ikon('box', ukuran: 80, warna: Warna.hijau, tebal: 1.6),
            const SizedBox(height: 12),
            Text(
              'Rak masih kosong',
              style: tulisan(24, tebal: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Tambah barang dulu, atau langsung jual dengan menulis harganya.',
              textAlign: TextAlign.center,
              style: tulisan(18, warna: Warna.redup),
            ),
            const SizedBox(height: 16),
            Tombol('Tambah barang', ikon: 'plus', onTap: onTambah),
            const SizedBox(height: 12),
            Tombol(
              'Jual tanpa daftar',
              ikon: 'keys',
              jenis: Jenis.putih,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LayarBarangLain()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gambar barang yang bisa diketuk untuk dijual, dengan tombol Batal sebentar
/// setelah tiap ketukan.
class KotakBarang extends StatefulWidget {
  const KotakBarang({super.key, required this.barang, this.akhir});

  final List<Barang> barang;

  /// Isi tambahan setelah barang terakhir.
  final Widget? akhir;

  @override
  State<KotakBarang> createState() => _KotakBarangState();
}

class _KotakBarangState extends State<KotakBarang> {
  Barang? _baruDitambah;
  Timer? _waktu;

  @override
  void dispose() {
    _waktu?.cancel();
    super.dispose();
  }

  void _tambah(Barang b) {
    LingkupToko.pakai(context).tambah(b);
    _waktu?.cancel();
    // Cukup lama untuk yang bereaksi pelan.
    _waktu = Timer(const Duration(seconds: 6), _tutupBatal);
    setState(() => _baruDitambah = b);
  }

  void _tutupBatal() {
    if (mounted) setState(() => _baruDitambah = null);
  }

  void _batal(Barang b) {
    _waktu?.cancel();
    LingkupToko.pakai(context).kurangi(b);
    _tutupBatal();
  }

  @override
  Widget build(BuildContext context) {
    final skala = MediaQuery.textScalerOf(context).scale(1);
    final baru = _baruDitambah;
    final akhir = widget.akhir;
    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(tepi, 2, tepi, 12),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 106 + 102 * skala,
                ),
                itemCount: widget.barang.length,
                itemBuilder: (context, i) => KartuBarang(
                  widget.barang[i],
                  onTambah: () => _tambah(widget.barang[i]),
                ),
              ),
            ),
            if (akhir != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                sliver: SliverToBoxAdapter(child: akhir),
              ),
            // Ruang supaya baris terakhir tidak tertutup pemberitahuan Batal.
            const SliverToBoxAdapter(child: SizedBox(height: 64)),
          ],
        ),
        if (baru != null)
          Positioned(
            left: tepi,
            right: tepi,
            bottom: 10,
            child: Semantics(
              liveRegion: true,
              child: Material(
                color: Warna.tinta,
                borderRadius: BorderRadius.circular(lengkung),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${baru.nama} ditambah',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tulisan(18, warna: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Warna.hijauMuda,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _batal(baru),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                const Ikon('undo', ukuran: 24),
                                const SizedBox(width: 6),
                                Text(
                                  'Batal',
                                  style: tulisan(18, tebal: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class KartuBarang extends StatelessWidget {
  const KartuBarang(this.barang, {super.key, required this.onTambah});

  final Barang barang;
  final VoidCallback onTambah;

  @override
  Widget build(BuildContext context) {
    final toko = LingkupToko.lihat(context);
    final jumlah = toko.jumlahDi(barang.id);
    final dipilih = jumlah > 0;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          button: true,
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(lengkung),
              side: BorderSide(
                color: dipilih ? Warna.hijau : Warna.garis,
                width: dipilih ? 2 : 1.5,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTambah,
              onLongPress: () => lihatBarang(context, barang.id!),
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Simbol(barang.simbol, tinggi: 80, foto: barang.foto),
                    const Spacer(),
                    Text(
                      barang.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: tulisan(19, tebal: FontWeight.w500),
                    ),
                    Text(
                      barang.ukuran,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: tulisan(16, warna: Warna.redup),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        rp(barang.harga),
                        style: tulisan(22, tebal: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (dipilih) ...[
          Positioned(
            left: 4,
            top: 4,
            child: TombolIkon(
              'minus',
              label: 'Kurangi ${barang.nama}',
              ukuran: 48,
              bulat: true,
              garis: Warna.hijau,
              warna: Warna.hijau,
              onTap: () => LingkupToko.pakai(context).kurangi(barang),
            ),
          ),
          Positioned(
            right: 4,
            top: 4,
            child: IgnorePointer(
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Warna.hijau,
                  shape: BoxShape.circle,
                ),
                child: FittedBox(
                  child: Text(
                    '$jumlah',
                    style: tulisan(
                      22,
                      tebal: FontWeight.w700,
                      warna: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Muncul sampai pemilik mengetuk Mengerti.
class _PetunjukTahan extends StatelessWidget {
  const _PetunjukTahan();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 8),
      child: Material(
        color: Warna.hijauMuda,
        borderRadius: BorderRadius.circular(lengkung),
        child: InkWell(
          borderRadius: BorderRadius.circular(lengkung),
          onTap: () => LingkupToko.pakai(context).sudahPahamTahan(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tahan gambar untuk melihat detail',
                      style: tulisan(16),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Mengerti',
                    style: tulisan(16, tebal: FontWeight.w700, warna: Warna.hijau),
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

/// Batang hijau di bawah: lihat belanjaan dan bayar. Hilang kalau kosong.
class BatangTotal extends StatelessWidget {
  const BatangTotal({super.key});

  @override
  Widget build(BuildContext context) {
    final toko = LingkupToko.lihat(context);
    if (toko.keranjang.isEmpty) return const SizedBox.shrink();
    final tinggi = 72 * MediaQuery.textScalerOf(context).scale(1);
    void buka(Widget layar) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => layar));
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: Warna.gradasiHijau,
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 12),
        child: SizedBox(
          height: tinggi,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  child: Material(
                    color: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(lengkung),
                      side: const BorderSide(color: Color(0xFF8FC4AA)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => buka(const LayarBelanjaan()),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Lihat belanjaan (${toko.jumlahBarang})',
                                style: tulisan(
                                  17,
                                  tebal: FontWeight.w600,
                                  warna: Colors.white,
                                ),
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Rp${rp(toko.total)}',
                                style: tulisan(
                                  28,
                                  tebal: FontWeight.w700,
                                  warna: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 150,
                child: Tombol(
                  'Bayar',
                  ikon: 'cash',
                  tinggi: tinggi,
                  huruf: 22,
                  onTap: () => buka(const LayarBayar()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
