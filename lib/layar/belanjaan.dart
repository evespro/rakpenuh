import 'package:flutter/material.dart';

import '../gaya.dart';
import '../model.dart';
import '../toko.dart';
import 'bayar.dart';

class LayarBelanjaan extends StatelessWidget {
  const LayarBelanjaan({super.key});

  @override
  Widget build(BuildContext context) {
    final toko = LingkupToko.lihat(context);
    final baris = toko.keranjang;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala(
              'Belanjaan',
              kanan: baris.isEmpty
                  ? null
                  : TombolIkon(
                      'trash',
                      label: 'Kosongkan belanjaan',
                      ukuran: 48,
                      onTap: () => _kosongkan(context),
                    ),
            ),
            Expanded(
              child: baris.isEmpty
                  ? Center(
                      child: Text('Belum ada barang', style: tulisan(20)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(tepi, 2, tepi, 12),
                      itemCount: baris.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => _Baris(i, baris[i]),
                    ),
            ),
            ColoredBox(
              color: Colors.white,
              child: Kaki(anak: [
                Row(
                  children: [
                    Text('Total', style: tulisan(20)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Rp${rp(toko.total)}',
                          style: tulisan(40, tebal: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
                BarisKembali(
                  utama: Tombol(
                    'Bayar',
                    ikon: 'cash',
                    tinggi: 68,
                    huruf: 22,
                    onTap: baris.isEmpty
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const LayarBayar(),
                              ),
                            ),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _kosongkan(BuildContext context) async {
    final toko = LingkupToko.pakai(context);
    final navigator = Navigator.of(context);
    final yakin = await tanya(
      context,
      judul: 'Kosongkan belanjaan?',
      isi: 'Semua barang di daftar ini dihapus. Stok tidak berubah.',
      ya: 'Ya, kosongkan',
    );
    if (!yakin) return;
    toko.kosongkan();
    navigator.popUntil((r) => r.isFirst);
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.nomor, this.baris);

  final int nomor;
  final BarisJual baris;

  @override
  Widget build(BuildContext context) {
    void jadi(int n) => LingkupToko.pakai(context).ubahJumlah(nomor, n);
    return Kartu(
      child: Column(
        children: [
          Row(
            children: [
              Simbol(baris.simbol, tinggi: 46, lebar: 46, foto: baris.foto),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: baris.nama,
                    style: tulisan(20, tebal: FontWeight.w600),
                    children: [
                      TextSpan(
                        text: '  ${baris.ukuran}',
                        style: tulisan(16, warna: Warna.redup),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    rp(baris.total),
                    style: tulisan(24, tebal: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TombolIkon(
                'minus',
                label: 'Kurangi ${baris.nama}',
                onTap: () => jadi(baris.jumlah - 1),
              ),
              SizedBox(
                width: 60,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${baris.jumlah}',
                    style: tulisan(26, tebal: FontWeight.w700),
                  ),
                ),
              ),
              TombolIkon(
                'plus',
                label: 'Tambah ${baris.nama}',
                onTap: () => jadi(baris.jumlah + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
