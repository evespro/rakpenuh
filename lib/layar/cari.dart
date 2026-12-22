import 'package:flutter/material.dart';

import '../gaya.dart';
import '../model.dart';
import '../toko.dart';
import 'jualan.dart';

class LayarCari extends StatefulWidget {
  const LayarCari({super.key});

  @override
  State<LayarCari> createState() => _LayarCariState();
}

class _LayarCariState extends State<LayarCari> {
  final _isi = TextEditingController();
  String? _kelompok;

  @override
  void dispose() {
    _isi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final semua = LingkupToko.lihat(context).barang;
    final ketikan = _isi.text.trim();
    final kelompok = _kelompok;
    final ada = [
      for (final k in semuaKelompok)
        if (semua.any((b) => b.kelompok == k)) k,
    ];
    final hasil = [
      for (final b in semua)
        if (ketikan.isNotEmpty ? cocok(ketikan, b) : b.kelompok == kelompok) b,
    ];
    final barangLain = Tombol(
      'Tidak ada? Tulis harganya',
      ikon: 'keys',
      jenis: Jenis.putih,
      huruf: 18,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const LayarBarangLain()),
      ),
    );
    return PopScope(
      // Tombol kembali HP menutup kelompok dulu, baru layarnya.
      canPop: kelompok == null && ketikan.isEmpty,
      onPopInvokedWithResult: (sudah, _) {
        if (sudah) return;
        _isi.clear();
        setState(() => _kelompok = null);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Kepala(ketikan.isEmpty && kelompok != null ? kelompok : 'Cari barang'),
              Padding(
                padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                child: KotakCari(isi: _isi, onUbah: (_) => setState(() {})),
              ),
              Expanded(
                child: ketikan.isEmpty && kelompok == null
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                        children: [
                          Text(
                            'Atau pilih kelompoknya',
                            style: tulisan(18, tebal: FontWeight.w600),
                          ),
                          const SizedBox(height: 10),
                          _pilihanKelompok(ada),
                          const SizedBox(height: 12),
                          barangLain,
                        ],
                      )
                    : KotakBarang(barang: hasil, akhir: barangLain),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(tepi, 8, tepi, 10),
                child: BarisKembali(
                  tinggi: 56,
                  onKembali: () => Navigator.of(context).maybePop(),
                ),
              ),
              const BatangTotal(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pilihanKelompok(List<String> ada) {
    return LayoutBuilder(
      builder: (context, ruang) {
        final lebar = (ruang.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final k in ada)
              SizedBox(
                width: lebar,
                child: Kartu(
                  isi: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                  onTap: () => setState(() => _kelompok = k),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Simbol(simbolKelompok[k]!, tinggi: 60),
                      const SizedBox(height: 6),
                      Text(
                        k,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: tulisan(18, tebal: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class KotakCari extends StatelessWidget {
  const KotakCari({super.key, required this.isi, required this.onUbah});

  final TextEditingController isi;
  final ValueChanged<String> onUbah;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder garis(double tebal) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(lengkung),
          borderSide: BorderSide(color: Warna.hijau, width: tebal),
        );
    return TextField(
      controller: isi,
      onChanged: onUbah,
      textInputAction: TextInputAction.search,
      style: tulisan(22, tebal: FontWeight.w500),
      decoration: InputDecoration(
        hintText: 'Ketik nama',
        hintStyle: tulisan(22, warna: Warna.redup),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Ikon('cari', ukuran: 28),
        ),
        prefixIconConstraints: const BoxConstraints(minHeight: 48),
        suffixIcon: isi.text.isEmpty
            ? null
            : TombolIkon(
                'x',
                label: 'Hapus tulisan',
                ukuran: 48,
                garis: Colors.transparent,
                latar: Colors.transparent,
                onTap: () {
                  isi.clear();
                  onUbah('');
                },
              ),
        enabledBorder: garis(1.5),
        focusedBorder: garis(2.5),
      ),
    );
  }
}

/// Menjual barang yang belum terdaftar, cukup harganya.
class LayarBarangLain extends StatefulWidget {
  const LayarBarangLain({super.key});

  @override
  State<LayarBarangLain> createState() => _LayarBarangLainState();
}

class _LayarBarangLainState extends State<LayarBarangLain> {
  int _harga = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Kepala('Barang lain'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 4, tepi, 12),
                children: [
                  Kartu(
                    garis: Warna.hijau,
                    tebalGaris: 2.5,
                    child: Column(
                      children: [
                        Text('Harga barang', style: tulisan(18)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Rp${rp(_harga)}',
                            style: tulisan(44, tebal: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Catatan(
                    'Tidak perlu menulis nama. Bisa didaftarkan nanti.',
                    ikon: 'edit',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: tepi),
              child: PapanAngka(
                onTekan: (t) => setState(() => _harga = tekanAngka(_harga, t)),
              ),
            ),
            Kaki(anak: [
              BarisKembali(
                utama: Tombol(
                  'Masukkan',
                  ikon: 'cart',
                  tinggi: 68,
                  huruf: 20,
                  onTap: _harga == 0
                      ? null
                      : () {
                          LingkupToko.pakai(context).tambahBarangLain(_harga);
                          Navigator.of(context).popUntil((r) => r.isFirst);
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
