import 'package:flutter/material.dart';

import '../contoh_barang.dart';
import '../gaya.dart';
import '../model.dart';
import '../toko.dart';
import 'barang.dart';

class LayarSelamat extends StatelessWidget {
  const LayarSelamat({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: Warna.gradasiHijau,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'aset/gambar/ikon.png',
                        width: 92,
                        height: 92,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Rakpenuh',
                      style: tulisan(
                        32,
                        tebal: FontWeight.w700,
                        warna: Colors.white,
                      ),
                    ),
                    Text(
                      'Jualan gampang, stok aman',
                      textAlign: TextAlign.center,
                      style: tulisan(20, warna: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(tepi),
              children: [
                Text(
                  'Cukup beberapa barang dulu. '
                  'Sisanya bisa ditambah sambil jualan.',
                  textAlign: TextAlign.center,
                  style: tulisan(18, warna: Warna.redup),
                ),
                const SizedBox(height: 12),
                const _Contoh(
                  baik: false,
                  judul: 'Tidak didata',
                  isi: 'Barang habis tanpa ketahuan, pembeli pergi.',
                  simbol: ['Mi instan'],
                ),
                const SizedBox(height: 12),
                const _Contoh(
                  baik: true,
                  judul: 'Sudah didata',
                  isi: 'Sisa barang selalu terlihat, rak selalu penuh.',
                  simbol: [
                    'Mi instan',
                    'Wafer',
                    'Air minum',
                    'Minyak',
                    'Sabun mandi',
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Kaki(anak: [
              Tombol(
                'Mulai',
                ikon: 'next',
                tinggi: 72,
                huruf: 22,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LayarPilihAwal(),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Contoh extends StatelessWidget {
  const _Contoh({
    required this.baik,
    required this.judul,
    required this.isi,
    required this.simbol,
  });

  final bool baik;
  final String judul;
  final String isi;
  final List<String> simbol;

  @override
  Widget build(BuildContext context) {
    final warna = baik ? Warna.hijau : Warna.merah;
    return Kartu(
      garis: warna,
      tebalGaris: 1.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Ikon(baik ? 'check' : 'x', warna: warna, tebal: 3),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  judul,
                  style: tulisan(20, tebal: FontWeight.w600, warna: warna),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 46,
            child: Row(
              children: [
                for (final s in simbol)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Simbol(s, tinggi: 46, lebar: 46),
                  ),
              ],
            ),
          ),
          Container(height: 7, color: const Color(0xFFA9C0B3)),
          const SizedBox(height: 8),
          Text(isi, style: tulisan(18)),
        ],
      ),
    );
  }
}

/// Memilih barang terlaris dari daftar umum, tanpa mengetik.
class LayarPilihAwal extends StatefulWidget {
  const LayarPilihAwal({super.key});

  @override
  State<LayarPilihAwal> createState() => _LayarPilihAwalState();
}

class _LayarPilihAwalState extends State<LayarPilihAwal> {
  final List<int> _pilihan = [];

  Future<void> _isiHarga() async {
    final toko = LingkupToko.pakai(context);
    final navigator = Navigator.of(context);
    final dipilih = List.of(_pilihan);
    for (var i = 0; i < dipilih.length; i++) {
      final contoh = contohBarang[dipilih[i]];
      final keterangan = 'Barang ${i + 1} dari ${dipilih.length}';
      // Nama dulu, karena "Mi goreng" saja belum cukup untuk membedakan barang.
      final bernama = await navigator.push<Barang>(
        MaterialPageRoute<Barang>(
          builder: (_) => LayarNama(
            barang: contoh,
            judul: '${contoh.nama} apa?',
            keterangan: keterangan,
          ),
        ),
      );
      final tersimpan = bernama == null
          ? false
          : await navigator.push<bool>(
              MaterialPageRoute<bool>(
                builder: (_) =>
                    LayarHarga(barang: bernama, keterangan: keterangan),
              ),
            );
      if (!mounted) return;
      if (tersimpan != true) {
        // Kembali di tengah jalan: yang sudah disimpan tidak ditanya lagi.
        setState(() => _pilihan.removeWhere(dipilih.sublist(0, i).contains));
        return;
      }
    }
    await _keJualan(toko, navigator);
  }

  Future<void> _keJualan(Toko toko, NavigatorState navigator) async {
    await toko.selesaiMulai();
    navigator.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final tersimpan = LingkupToko.lihat(context).barang;
    final sudahAda = tersimpan.length;
    final daftar = [
      for (var i = 0; i < contohBarang.length; i++)
        if (!tersimpan.any((b) => b.nama == contohBarang[i].nama)) i,
    ];
    final skala = MediaQuery.textScalerOf(context).scale(1);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Kepala('Barang terlaris'),
            Padding(
              padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 10),
              child: Text(
                'Ketuk barang yang paling laku di toko Anda',
                style: tulisan(20, tebal: FontWeight.w500),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(tepi, 2, tepi, 12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 92 + 50 * skala,
                ),
                itemCount: daftar.length,
                itemBuilder: (context, urut) {
                  final i = daftar[urut];
                  final b = contohBarang[i];
                  final dipilih = _pilihan.contains(i);
                  return Semantics(
                    button: true,
                    selected: dipilih,
                    child: Kartu(
                      warna: dipilih ? Warna.hijauMuda : Colors.white,
                      garis: dipilih ? Warna.hijau : Warna.garis,
                      tebalGaris: dipilih ? 2.5 : 1,
                      isi: const EdgeInsets.all(8),
                      onTap: () => setState(() {
                        if (!_pilihan.remove(i)) _pilihan.add(i);
                      }),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Column(
                            children: [
                              Simbol(b.simbol, tinggi: 64, lebar: 64),
                              const SizedBox(height: 6),
                              Text(
                                b.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tulisan(18, tebal: FontWeight.w500),
                              ),
                              Text(
                                b.ukuran,
                                maxLines: 1,
                                style: tulisan(16, warna: Warna.redup),
                              ),
                            ],
                          ),
                          if (dipilih)
                            const Align(
                              alignment: Alignment.topRight,
                              child: _Centang(),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            ColoredBox(
              color: Colors.white,
              child: Kaki(anak: [
                Text(
                  _pilihan.isEmpty
                      ? 'Boleh dilewati, bisa ditambah nanti'
                      : '${_pilihan.length} barang dipilih',
                  textAlign: TextAlign.center,
                  style: tulisan(18, tebal: FontWeight.w600),
                ),
                BarisKembali(
                  utama: _pilihan.isEmpty
                      ? Tombol(
                          sudahAda > 0 ? 'Mulai jualan' : 'Lewati dulu',
                          ikon: 'next',
                          tinggi: 68,
                          huruf: 20,
                          onTap: () => _keJualan(
                            LingkupToko.pakai(context),
                            Navigator.of(context),
                          ),
                        )
                      : Tombol(
                          'Isi harganya',
                          ikon: 'next',
                          tinggi: 68,
                          huruf: 20,
                          onTap: _isiHarga,
                        ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Centang extends StatelessWidget {
  const _Centang();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Warna.hijau,
        shape: BoxShape.circle,
      ),
      child: const Ikon('check', ukuran: 22, warna: Colors.white, tebal: 3.2),
    );
  }
}
