import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../gaya.dart';
import '../model.dart';
import '../simbol.dart';
import '../suara.dart';
import '../toko.dart';

enum _Isian { harga, stok, beli }

/// Mengisi harga dan jumlah. Dipakai untuk barang baru dan mengubah barang.
/// Mengembalikan true kalau barangnya tersimpan.
class LayarHarga extends StatefulWidget {
  const LayarHarga({super.key, required this.barang, this.keterangan});

  final Barang barang;
  final String? keterangan;

  @override
  State<LayarHarga> createState() => _LayarHargaState();
}

class _LayarHargaState extends State<LayarHarga> {
  late Barang _barang = widget.barang;
  late int _beli = widget.barang.hargaBeli ?? 0;
  _Isian _aktif = _Isian.harga;

  /// Ketukan angka pertama mengganti isi lama, bukan menyambungnya.
  bool _mulaiBaru = true;
  bool _menyimpan = false;

  void _pilih(_Isian isian) {
    setState(() {
      _aktif = isian;
      _mulaiBaru = true;
    });
  }

  void _tekan(String tombol) {
    int baru(int lama) =>
        tekanAngka(_mulaiBaru && tombol != 'hapus' ? 0 : lama, tombol);
    setState(() {
      switch (_aktif) {
        case _Isian.harga:
          _barang = _barang.ubah(harga: baru(_barang.harga));
        case _Isian.stok:
          _barang = _barang.ubah(
            stok: baru(_barang.stok < 0 || !_barang.dihitung ? 0 : _barang.stok),
            dihitung: true,
          );
        case _Isian.beli:
          _beli = baru(_beli);
      }
      _mulaiBaru = false;
    });
  }

  Future<void> _ubahNama() async {
    final hasil = await Navigator.of(context).push<Barang>(
      MaterialPageRoute<Barang>(builder: (_) => LayarNama(barang: _barang)),
    );
    if (hasil != null && mounted) setState(() => _barang = hasil);
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    final navigator = Navigator.of(context);
    setState(() => _menyimpan = true);
    try {
      await LingkupToko.pakai(context)
          .simpanBarang(_barang.denganHargaBeli(_beli == 0 ? null : _beli));
      navigator.pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      kabarGagal(context);
    }
  }

  Future<void> _hapus() async {
    final toko = LingkupToko.pakai(context);
    final navigator = Navigator.of(context);
    final yakin = await tanya(
      context,
      judul: 'Hapus ${_barang.nama}?',
      isi: 'Barang ini tidak muncul lagi di Jualan dan Stok.',
      ya: 'Ya, hapus',
    );
    if (!yakin) return;
    try {
      await toko.hapusBarang(_barang.id!);
      navigator.pop(false);
    } catch (_) {
      if (mounted) kabarGagal(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lama = _barang.id != null;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala(
              _barang.nama,
              sub: widget.keterangan ?? (lama ? 'Ubah barang' : 'Barang baru'),
              kanan: lama
                  ? TombolIkon(
                      'trash',
                      label: 'Hapus barang',
                      ukuran: 48,
                      onTap: _hapus,
                    )
                  : null,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 4, tepi, 12),
                children: [
                  Row(
                    children: [
                      Simbol(
                        _barang.simbol,
                        tinggi: 64,
                        lebar: 64,
                        foto: _barang.foto,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _barang.ukuran.isEmpty
                              ? 'Ukuran belum diisi'
                              : _barang.ukuran,
                          style: tulisan(18, warna: Warna.redup),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 150,
                        child: Tombol(
                          'Ganti nama',
                          ikon: 'edit',
                          jenis: Jenis.putih,
                          tinggi: 52,
                          huruf: 16,
                          onTap: _ubahNama,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _baris(
                    _Isian.harga,
                    'Harga jual',
                    _barang.harga == 0 ? 'Tulis' : rp(_barang.harga),
                    kosong: _barang.harga == 0,
                  ),
                  const SizedBox(height: 10),
                  _baris(
                    _Isian.stok,
                    'Jumlah di rak',
                    _barang.dihitung ? rp(_barang.stok) : 'Belum dihitung',
                    kosong: !_barang.dihitung,
                  ),
                  const SizedBox(height: 10),
                  _baris(
                    _Isian.beli,
                    'Harga beli',
                    _beli == 0 ? 'Nanti saja' : rp(_beli),
                    kosong: _beli == 0,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: tepi),
              child: PapanAngka(onTekan: _tekan),
            ),
            Kaki(anak: [
              BarisKembali(
                utama: Tombol(
                  widget.keterangan == null ? 'Simpan' : 'Simpan, lanjut',
                  ikon: 'check',
                  tinggi: 68,
                  huruf: 20,
                  onTap: _barang.harga > 0 && !_menyimpan ? _simpan : null,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _baris(_Isian isian, String label, String nilai, {bool kosong = false}) {
    final aktif = _aktif == isian;
    return Semantics(
      button: true,
      selected: aktif,
      child: Kartu(
        garis: aktif ? Warna.hijau : Warna.garisTombol,
        tebalGaris: aktif ? 2.5 : 1,
        isi: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: () => _pilih(isian),
        child: Row(
          children: [
            Expanded(child: Text(label, style: tulisan(18))),
            const SizedBox(width: 8),
            Text(
              nilai,
              style: kosong
                  ? tulisan(20, warna: Warna.redup)
                  : tulisan(24, tebal: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mengganti nama, ukuran, dan gambar. Mengembalikan barang yang sudah diubah.
class LayarNama extends StatefulWidget {
  const LayarNama({
    super.key,
    required this.barang,
    this.judul = 'Nama dan gambar',
    this.keterangan,
  });

  final Barang barang;
  final String judul;
  final String? keterangan;

  @override
  State<LayarNama> createState() => _LayarNamaState();
}

class _LayarNamaState extends State<LayarNama> {
  // Kursor di akhir nama, supaya tinggal menambah merek atau rasa.
  late final _nama = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.barang.nama,
      selection: TextSelection.collapsed(offset: widget.barang.nama.length),
    ),
  );
  late final _ukuran = TextEditingController(text: widget.barang.ukuran);
  late String _simbol = widget.barang.simbol;
  late String? _foto = widget.barang.foto;
  bool _mendengar = false;

  @override
  void dispose() {
    _nama.dispose();
    _ukuran.dispose();
    super.dispose();
  }

  void _pakai() {
    Navigator.of(context).pop(
      widget.barang
          .ubah(
            nama: _nama.text.trim(),
            ukuran: _ukuran.text.trim(),
            simbol: _simbol,
          )
          .denganFoto(_foto),
    );
  }

  Future<void> _bicara() async {
    if (_mendengar) return;
    setState(() => _mendengar = true);
    final teks = await dengarkan();
    if (!mounted) return;
    setState(() => _mendengar = false);
    if (teks == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Suara belum terdengar. Coba lagi, atau ketik saja.',
            style: tulisan(18, warna: Colors.white),
          ),
        ),
      );
      return;
    }
    final pendek = teks.length > 32 ? teks.substring(0, 32) : teks;
    setState(() {
      _nama.value = TextEditingValue(
        text: pendek,
        selection: TextSelection.collapsed(offset: pendek.length),
      );
    });
  }

  Future<void> _pilihFoto() async {
    final sumber = await showModalBottomSheet<ImageSource?>(
      context: context,
      backgroundColor: Warna.latar,
      builder: (sheet) => SafeArea(
        child: Kaki(anak: [
          Text(
            'Foto barang',
            textAlign: TextAlign.center,
            style: tulisan(22, tebal: FontWeight.w700),
          ),
          Tombol(
            'Ambil foto',
            ikon: 'cam',
            onTap: () => Navigator.of(sheet).pop(ImageSource.camera),
          ),
          Tombol(
            'Pilih dari galeri',
            ikon: 'box',
            jenis: Jenis.putih,
            onTap: () => Navigator.of(sheet).pop(ImageSource.gallery),
          ),
        ]),
      ),
    );
    final folder = folderFoto;
    if (sumber == null || folder == null) return;
    try {
      final hasil = await ImagePicker().pickImage(
        source: sumber,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 80,
      );
      if (hasil == null || !mounted) return;
      final nama = 'barang-${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(hasil.path).copy('$folder/$nama');
      if (mounted) setState(() => _foto = nama);
    } catch (_) {
      if (mounted) kabarGagal(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final skala = MediaQuery.textScalerOf(context).scale(1);
    final nama = simbolBarang.keys.toList();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala(widget.judul, sub: widget.keterangan),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(tepi, 4, tepi, 12),
                    sliver: SliverList.list(
                      children: [
                        KotakTulis(
                          label: 'Nama dengan merek atau rasa',
                          contoh: 'Contoh: Mi goreng rendang',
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
                        const SizedBox(height: 14),
                        KotakTulis(
                          label: 'Ukuran',
                          contoh: 'Contoh: 85 gr',
                          isi: _ukuran,
                          batas: 14,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Simbol(_simbol, tinggi: 72, lebar: 72, foto: _foto),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Tombol(
                                _foto == null ? 'Foto barang sendiri' : 'Ganti foto',
                                ikon: 'cam',
                                jenis: Jenis.putih,
                                huruf: 18,
                                onTap: _pilihFoto,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _foto == null
                              ? 'Atau pilih gambarnya'
                              : 'Atau pakai gambar ini saja',
                          style: tulisan(18, tebal: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(tepi, 0, tepi, 12),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        mainAxisExtent: 76 + 24 * skala,
                      ),
                      itemCount: nama.length,
                      itemBuilder: (context, i) {
                        final dipilih = nama[i] == _simbol && _foto == null;
                        return Semantics(
                          button: true,
                          selected: dipilih,
                          child: Kartu(
                            warna: dipilih ? Warna.hijauMuda : Colors.white,
                            garis: dipilih ? Warna.hijau : Warna.garis,
                            tebalGaris: dipilih ? 2.5 : 1,
                            isi: const EdgeInsets.all(6),
                            onTap: () => setState(() {
                              _simbol = nama[i];
                              _foto = null;
                            }),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Simbol(nama[i], tinggi: 50, lebar: 50),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    nama[i],
                                    style: tulisan(16, tebal: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Kaki(anak: [
              BarisKembali(
                utama: Tombol(
                  'Pakai nama ini',
                  ikon: 'check',
                  tinggi: 68,
                  huruf: 20,
                  onTap: _nama.text.trim().isEmpty ? null : _pakai,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class KotakTulis extends StatelessWidget {
  const KotakTulis({
    super.key,
    required this.label,
    required this.contoh,
    required this.isi,
    this.batas = 40,
    this.onUbah,
    this.ujung,
  });

  final String label;
  final String contoh;
  final TextEditingController isi;
  final int batas;
  final ValueChanged<String>? onUbah;

  /// Tombol di kanan kotak, misalnya mikrofon.
  final Widget? ujung;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder garis(Color c, double tebal) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(lengkung),
          borderSide: BorderSide(color: c, width: tebal),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: tulisan(18, tebal: FontWeight.w600)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: _kotak(garis)),
            if (ujung != null) ...[const SizedBox(width: 10), ujung!],
          ],
        ),
      ],
    );
  }

  Widget _kotak(OutlineInputBorder Function(Color, double) garis) {
    return TextField(
          controller: isi,
          maxLength: batas,
          textCapitalization: TextCapitalization.sentences,
          style: tulisan(22, tebal: FontWeight.w500),
          onChanged: onUbah,
          decoration: InputDecoration(
            counterText: '',
            hintText: contoh,
            hintStyle: tulisan(20, warna: Warna.redup),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            enabledBorder: garis(Warna.garisTombol, 1.5),
            focusedBorder: garis(Warna.hijau, 2.5),
          ),
        );
  }
}

/// Menambah barang baru: nama dulu, lalu harga.
Future<void> tambahBarangBaru(BuildContext context) async {
  final navigator = Navigator.of(context);
  final barang = await navigator.push<Barang>(
    MaterialPageRoute<Barang>(
      builder: (_) => const LayarNama(
        barang: Barang(nama: '', dihitung: false),
        judul: 'Barang baru',
      ),
    ),
  );
  if (barang == null) return;
  await navigator.push<bool>(
    MaterialPageRoute<bool>(builder: (_) => LayarHarga(barang: barang)),
  );
}

/// Mencatat barang yang baru datang.
class LayarBarangMasuk extends StatefulWidget {
  const LayarBarangMasuk({super.key, required this.idBarang});

  final int idBarang;

  @override
  State<LayarBarangMasuk> createState() => _LayarBarangMasukState();
}

class _LayarBarangMasukState extends State<LayarBarangMasuk> {
  int _jumlah = 0;
  bool _menyimpan = false;

  Future<void> _simpan() async {
    if (_menyimpan) return;
    final navigator = Navigator.of(context);
    setState(() => _menyimpan = true);
    try {
      await LingkupToko.pakai(context).barangMasuk(widget.idBarang, _jumlah);
      navigator.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      kabarGagal(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final barang = LingkupToko.lihat(context).cariId(widget.idBarang);
    if (barang == null) return const Scaffold();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Kepala('Barang masuk', sub: '${barang.nama} ${barang.ukuran}'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(tepi, 4, tepi, 12),
                children: [
                  Text(
                    'Datang berapa?',
                    textAlign: TextAlign.center,
                    style: tulisan(20, tebal: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      TombolIkon(
                        'minus',
                        label: 'Kurangi',
                        ukuran: 64,
                        garis: Warna.hijau,
                        warna: Warna.hijau,
                        onTap: () => setState(() {
                          if (_jumlah > 0) _jumlah--;
                        }),
                      ),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            rp(_jumlah),
                            style: tulisan(48, tebal: FontWeight.w700),
                          ),
                        ),
                      ),
                      TombolIkon(
                        'plus',
                        label: 'Tambah',
                        ukuran: 64,
                        garis: Warna.hijau,
                        warna: Warna.hijau,
                        onTap: () => setState(() => _jumlah++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Catatan(
                    barang.dihitung
                        ? 'Sisa ${rp(barang.stok)}, jadi '
                            '${rp(barang.stok + _jumlah)}'
                        : 'Jumlah di rak belum dihitung. '
                            'Isi lewat Ubah barang.',
                    ikon: 'box',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: tepi),
              child: PapanAngka(
                onTekan: (t) =>
                    setState(() => _jumlah = tekanAngka(_jumlah, t)),
              ),
            ),
            Kaki(anak: [
              BarisKembali(
                utama: Tombol(
                  'Simpan',
                  ikon: 'check',
                  tinggi: 68,
                  huruf: 20,
                  onTap: _jumlah > 0 && !_menyimpan ? _simpan : null,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Muncul saat gambar barang ditahan, atau baris stok diketuk.
Future<void> lihatBarang(BuildContext context, int idBarang) {
  final navigator = Navigator.of(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Warna.latar,
    isScrollControlled: true,
    builder: (sheet) {
      final b = LingkupToko.lihat(sheet).cariId(idBarang);
      if (b == null) return const SizedBox(height: 80);
      final beli = b.hargaBeli;
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 24),
              Simbol(b.simbol, tinggi: 110, lebar: 110, foto: b.foto),
              Padding(
                padding: const EdgeInsets.fromLTRB(tepi, 12, tepi, 0),
                child: Column(
                  children: [
                    Text(
                      b.nama,
                      textAlign: TextAlign.center,
                      style: tulisan(26, tebal: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Kartu(
                      child: Column(
                        children: [
                          _isi('Ukuran', b.ukuran.isEmpty ? '-' : b.ukuran),
                          _isi('Harga jual', rp(b.harga)),
                          _isi('Harga beli', beli == null ? '-' : rp(beli)),
                          _isi(
                            'Sisa di rak',
                            b.dihitung ? rp(b.stok) : 'Belum dihitung',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Kaki(anak: [
                Tombol(
                  'Buat yang mirip',
                  ikon: 'copy',
                  jenis: Jenis.putih,
                  onTap: () async {
                    navigator.pop();
                    final mirip = await navigator.push<Barang>(
                      MaterialPageRoute<Barang>(
                        builder: (_) => LayarNama(
                          barang: b.salinan(),
                          judul: 'Barang mirip',
                        ),
                      ),
                    );
                    if (mirip == null) return;
                    await navigator.push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (_) => LayarHarga(barang: mirip),
                      ),
                    );
                  },
                ),
                Tombol(
                  'Ubah barang',
                  ikon: 'edit',
                  jenis: Jenis.putih,
                  onTap: () {
                    navigator.pop();
                    navigator.push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (_) => LayarHarga(barang: b),
                      ),
                    );
                  },
                ),
                Tombol(
                  'Barang masuk',
                  ikon: 'plus',
                  tinggi: 68,
                  huruf: 22,
                  onTap: () {
                    navigator.pop();
                    navigator.push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => LayarBarangMasuk(idBarang: idBarang),
                      ),
                    );
                  },
                ),
              ]),
            ],
          ),
        ),
      );
    },
  );
}

Widget _isi(String label, String nilai) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label, style: tulisan(18))),
        Text(nilai, style: tulisan(20, tebal: FontWeight.w600)),
      ],
    ),
  );
}
