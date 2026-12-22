import 'package:flutter/material.dart';

import '../gaya.dart';
import '../model.dart';
import '../toko.dart';
import 'barang.dart';
import 'cari.dart';

/// Sisa sebanyak ini atau kurang dianggap hampir habis.
const int batasSedikit = 5;

class LayarStok extends StatefulWidget {
  const LayarStok({super.key});

  @override
  State<LayarStok> createState() => _LayarStokState();
}

class _LayarStokState extends State<LayarStok> {
  final _isi = TextEditingController();

  @override
  void dispose() {
    _isi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final semua = LingkupToko.lihat(context).barang;
    final barang = [
      for (final b in semua)
        if (cocok(_isi.text, b)) b,
    ]..sort((a, b) {
        // Yang belum dihitung di paling bawah.
        if (a.dihitung != b.dihitung) return a.dihitung ? -1 : 1;
        return a.stok.compareTo(b.stok);
      });
    final sedikit =
        semua.where((b) => b.dihitung && b.stok <= batasSedikit).length;
    return Column(
      children: [
        Kepala(
          'Stok',
          kembali: false,
          sub: sedikit == 0
              ? 'Semua barang masih cukup'
              : '$sedikit barang hampir habis',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
          child: KotakCari(isi: _isi, onUbah: (_) => setState(() {})),
        ),
        Expanded(
          child: barang.isEmpty
              ? Center(child: Text('Belum ketemu', style: tulisan(20)))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                  itemCount: barang.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _Baris(barang[i]),
                ),
        ),
        Kaki(anak: [
          Tombol(
            'Tambah barang',
            ikon: 'plus',
            tinggi: 64,
            huruf: 22,
            onTap: () => tambahBarangBaru(context),
          ),
        ]),
      ],
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.barang);

  final Barang barang;

  @override
  Widget build(BuildContext context) {
    final sedikit = barang.dihitung && barang.stok <= batasSedikit;
    final sisa = !barang.dihitung
        ? 'Belum dihitung'
        : barang.stok <= 0
            ? 'Habis'
            : 'Sisa ${rp(barang.stok)}';
    return Semantics(
      button: true,
      child: Kartu(
        onTap: () => lihatBarang(context, barang.id!),
        isi: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Simbol(barang.simbol, tinggi: 52, lebar: 52, foto: barang.foto),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    barang.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tulisan(20, tebal: FontWeight.w500),
                  ),
                  Text(
                    '${barang.ukuran}  ${rp(barang.harga)}'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tulisan(16, warna: Warna.redup),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: !barang.dihitung
                    ? Warna.garis
                    : sedikit
                        ? Warna.jingga
                        : Warna.hijauMuda,
                borderRadius: BorderRadius.circular(8),
              ),
              constraints: const BoxConstraints(maxWidth: 112),
              child: Text(
                sisa,
                textAlign: TextAlign.center,
                style: tulisan(
                  barang.dihitung ? 18 : 16,
                  tebal: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
