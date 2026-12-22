import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'model.dart';
import 'simbol.dart';

/// Warna dari desain Rakpenuh.
abstract final class Warna {
  static const hijau = Color(0xFF0B5D3B);
  static const latar = Color(0xFFF4F7F5);
  static const tinta = Color(0xFF12281E);
  static const redup = Color(0xFF41564B);
  static const merah = Color(0xFFA8261C);
  static const hijauMuda = Color(0xFFCFE8D8);
  static const jingga = Color(0xFFFFD9B0);
  static const garis = Color(0xFFD5DFD9);
  static const garisTombol = Color(0xFF9DB5A7);

  static const gradasiHijau = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF137A50), Color(0xFF084A2F)],
  );
  static const gradasiKuning = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF8D254), Color(0xFFEEB422)],
  );
}

const double lengkung = 10;
const double tepi = 16;

TextStyle tulisan(
  double ukuran, {
  FontWeight tebal = FontWeight.w400,
  Color warna = Warna.tinta,
}) {
  return TextStyle(
    fontFamily: 'Rubik',
    fontSize: ukuran,
    fontWeight: tebal,
    color: warna,
    height: 1.25,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

ThemeData temaRakpenuh() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Rubik',
    colorScheme: ColorScheme.fromSeed(
      seedColor: Warna.hijau,
      primary: Warna.hijau,
      surface: Warna.latar,
    ),
    scaffoldBackgroundColor: Warna.latar,
  );
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

class Ikon extends StatelessWidget {
  const Ikon(
    this.nama, {
    super.key,
    this.ukuran = 28,
    this.warna = Warna.tinta,
    this.tebal = 2.2,
  });

  final String nama;
  final double ukuran;
  final Color warna;
  final double tebal;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
      'stroke="${_hex(warna)}" stroke-width="$tebal" stroke-linecap="round" '
      'stroke-linejoin="round"><path d="${ikonGaris[nama]}"/></svg>',
      width: ukuran,
      height: ukuran,
      excludeFromSemantics: true,
    );
  }
}

/// Folder foto barang di HP. Diisi saat aplikasi dibuka.
String? folderFoto;

/// Gambar barang di atas kotak berwarna, atau foto barang kalau ada.
/// [lebar] kosong berarti selebar tempatnya.
class Simbol extends StatelessWidget {
  const Simbol(this.nama, {super.key, this.tinggi = 56, this.lebar, this.foto});

  final String nama;
  final double tinggi;
  final double? lebar;
  final String? foto;

  @override
  Widget build(BuildContext context) {
    final namaFoto = foto;
    final folder = folderFoto;
    if (namaFoto != null && folder != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File('$folder/$namaFoto'),
          height: tinggi,
          width: lebar,
          fit: BoxFit.cover,
          cacheHeight: (tinggi * 3).round(),
          excludeFromSemantics: true,
          // Foto terhapus atau rusak: kembali ke simbol.
          errorBuilder: (_, _, _) =>
              Simbol(nama, tinggi: tinggi, lebar: lebar),
        ),
      );
    }
    final s = simbolBarang[nama] ?? simbolBarang['Lainnya']!;
    return Container(
      height: tinggi,
      width: lebar,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color(s.latar),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" '
        'fill="none" stroke="${s.garis}" stroke-width="3" '
        'stroke-linecap="round" stroke-linejoin="round">${s.isi}</svg>',
        width: tinggi * .7,
        height: tinggi * .7,
        excludeFromSemantics: true,
      ),
    );
  }
}

enum Jenis { kuning, putih, hijau, merah, polos }

/// Tombol dengan ikon dan tulisan tepat di tengah. Tombol kuning selalu berarti
/// langkah berikutnya, jadi hanya ada satu di tiap layar.
class Tombol extends StatelessWidget {
  const Tombol(
    this.teks, {
    super.key,
    this.ikon,
    required this.onTap,
    this.jenis = Jenis.kuning,
    this.tinggi = 60,
    this.huruf = 20,
    this.satuBaris = false,
  });

  /// Tulisan diperkecil sedikit kalau tidak muat, bukan dipatahkan.
  final bool satuBaris;
  final String teks;
  final String? ikon;
  final VoidCallback? onTap;
  final Jenis jenis;
  final double tinggi;
  final double huruf;

  @override
  Widget build(BuildContext context) {
    final aktif = onTap != null;
    final warna = switch (jenis) {
      Jenis.kuning || Jenis.putih => Warna.tinta,
      Jenis.hijau => Colors.white,
      Jenis.merah => Warna.merah,
      Jenis.polos => Warna.hijau,
    };
    final garis = switch (jenis) {
      Jenis.putih => Warna.garisTombol,
      Jenis.merah => Warna.merah,
      _ => null,
    };
    final namaIkon = ikon;
    return Semantics(
      button: true,
      enabled: aktif,
      child: Opacity(
        opacity: aktif ? 1 : .45,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: jenis == Jenis.kuning ? Warna.gradasiKuning : null,
              color: switch (jenis) {
                Jenis.putih || Jenis.merah => Colors.white,
                Jenis.hijau => Warna.hijau,
                _ => null,
              },
              border: garis == null ? null : Border.all(color: garis, width: 1.5),
              borderRadius: BorderRadius.circular(lengkung),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(lengkung),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: tinggi),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (namaIkon != null) ...[
                        Ikon(namaIkon, ukuran: huruf + 6, warna: warna),
                        const SizedBox(width: 10),
                      ],
                      Flexible(
                        child: _tulisanTombol(warna),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on Tombol {
  Widget _tulisanTombol(Color warna) {
    final t = Text(
      teks,
      textAlign: TextAlign.center,
      maxLines: satuBaris ? 1 : null,
      style: tulisan(huruf, tebal: FontWeight.w600, warna: warna),
    );
    return satuBaris ? FittedBox(fit: BoxFit.scaleDown, child: t) : t;
  }
}

/// Tombol kotak berisi ikon saja, misalnya tambah dan kurang.
class TombolIkon extends StatelessWidget {
  const TombolIkon(
    this.ikon, {
    super.key,
    required this.label,
    required this.onTap,
    this.ukuran = 54,
    this.bulat = false,
    this.garis = Warna.garisTombol,
    this.warna = Warna.tinta,
    this.latar = Colors.white,
  });

  final String ikon;

  /// Dibacakan oleh pembaca layar.
  final String label;
  final VoidCallback? onTap;
  final double ukuran;
  final bool bulat;
  final Color garis;
  final Color warna;
  final Color latar;

  @override
  Widget build(BuildContext context) {
    final sudut = BorderRadius.circular(bulat ? ukuran / 2 : lengkung);
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: latar,
        shape: RoundedRectangleBorder(
          borderRadius: sudut,
          side: BorderSide(color: garis, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: ukuran,
            height: ukuran,
            child: Center(
              child: Ikon(ikon, ukuran: ukuran * .48, warna: warna, tebal: 2.8),
            ),
          ),
        ),
      ),
    );
  }
}

/// Judul layar satu baris dengan panah kembali.
class Kepala extends StatelessWidget {
  const Kepala(
    this.judul, {
    super.key,
    this.sub,
    this.kembali = true,
    this.kanan,
    this.onTap,
  });

  final String judul;
  final String? sub;
  final bool kembali;
  final Widget? kanan;

  /// Judul bisa diketuk, misalnya untuk membuka menu toko.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final keterangan = sub;
    final ujung = kanan;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 72),
      child: Padding(
        padding: EdgeInsets.fromLTRB(kembali ? 6 : tepi, 8, tepi, 8),
        child: Row(
          children: [
            if (kembali)
              TombolIkon(
                'back',
                label: 'Kembali',
                onTap: () => Navigator.of(context).maybePop(),
                garis: Colors.transparent,
                latar: Colors.transparent,
              ),
            Expanded(
              child: _bisaDiketuk(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tulisan(24, tebal: FontWeight.w700),
                      ),
                    ),
                    if (keterangan != null)
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              keterangan,
                              style: tulisan(
                                16,
                                warna: onTap == null ? Warna.redup : Warna.hijau,
                                tebal: onTap == null
                                    ? FontWeight.w400
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                          if (onTap != null)
                            const Ikon('next', ukuran: 18, warna: Warna.hijau, tebal: 3),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            if (ujung != null) ujung,
          ],
        ),
      ),
    );
  }
}

extension on Kepala {
  Widget _bisaDiketuk(Widget isi) {
    final ketuk = onTap;
    if (ketuk == null) return isi;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: ketuk,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(alignment: Alignment.centerLeft, child: isi),
        ),
      ),
    );
  }
}

class Kartu extends StatelessWidget {
  const Kartu({
    super.key,
    required this.child,
    this.onTap,
    this.garis = Warna.garis,
    this.tebalGaris = 1,
    this.warna = Colors.white,
    this.isi = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color garis;
  final double tebalGaris;
  final Color warna;
  final EdgeInsets isi;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: warna,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(lengkung),
        side: BorderSide(color: garis, width: tebalGaris),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: isi, child: child),
      ),
    );
  }
}

/// Kotak keterangan berwarna dengan satu ikon.
class Catatan extends StatelessWidget {
  const Catatan(this.teks, {super.key, required this.ikon, this.warna = Warna.hijauMuda});

  final String teks;
  final String ikon;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(lengkung),
      ),
      child: Row(
        children: [
          Ikon(ikon, ukuran: 28),
          const SizedBox(width: 12),
          Expanded(child: Text(teks, style: tulisan(18))),
        ],
      ),
    );
  }
}

/// Papan angka besar. [onTekan] menerima '0'-'9', '000', atau 'hapus'.
class PapanAngka extends StatelessWidget {
  const PapanAngka({super.key, required this.onTekan});

  final ValueChanged<String> onTekan;

  static const _susunan = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['000', '0', 'hapus'],
  ];

  @override
  Widget build(BuildContext context) {
    final tinggi = MediaQuery.sizeOf(context).height < 720 ? 48.0 : 56.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final baris in _susunan)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: _tombol(baris[i], tinggi)),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _tombol(String t, double tinggi) {
    return Semantics(
      button: true,
      label: t == 'hapus' ? 'Hapus satu angka' : null,
      child: Kartu(
        isi: EdgeInsets.zero,
        onTap: () => onTekan(t),
        child: SizedBox(
          height: tinggi,
          child: Center(
            child: t == 'hapus'
                ? const Ikon('del', ukuran: 28)
                : Text(t, style: tulisan(26, tebal: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}

const Map<int, (int, int)> _warnaUang = {
  500: (0xFFECEEF0, 0xFF4A5662),
  1000: (0xFFE9ECE6, 0xFF4C5646),
  2000: (0xFFEBE8E4, 0xFF57504A),
  5000: (0xFFF5ECD9, 0xFF6F4E12),
  10000: (0xFFECE6F3, 0xFF4E3470),
  20000: (0xFFE2EFE6, 0xFF1F5C36),
  50000: (0xFFE2EBF4, 0xFF1B4C7C),
  100000: (0xFFF6E4E4, 0xFF8A2626),
};

/// Tombol uang dengan warna mirip uang aslinya. [lembar] di atas nol
/// menampilkan tanda jumlah lembar yang sudah diketuk.
class TombolUang extends StatelessWidget {
  const TombolUang(
    this.nilai, {
    super.key,
    required this.onTap,
    this.kecil = false,
    this.lembar = 0,
  });

  final int nilai;
  final VoidCallback onTap;
  final bool kecil;
  final int lembar;

  @override
  Widget build(BuildContext context) {
    final (latar, garis) = _warnaUang[nilai]!;
    final tombol = Semantics(
      button: true,
      label: lembar > 0 ? '${rp(nilai)}, $lembar lembar' : null,
      child: Kartu(
        onTap: onTap,
        warna: Color(latar),
        garis: Color(garis),
        tebalGaris: 1.5,
        isi: EdgeInsets.zero,
        child: SizedBox(
          height: kecil ? 56 : 76,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(color: Color(garis), child: const SizedBox(width: 9)),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      rp(nilai),
                      style: tulisan(
                        kecil ? 20 : 25,
                        tebal: FontWeight.w700,
                        warna: Color(garis),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (lembar == 0) return tombol;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        tombol,
        Positioned(
          right: -6,
          top: -10,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Warna.hijau,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                '×$lembar',
                style: tulisan(16, tebal: FontWeight.w700, warna: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bagian bawah layar tempat tombol utama.
class Kaki extends StatelessWidget {
  const Kaki({super.key, required this.anak});

  final List<Widget> anak;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(tepi, 12, tepi, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < anak.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            anak[i],
          ],
        ],
      ),
    );
  }
}

/// Tombol Kembali di bawah, dekat jempol, di samping tombol utama layar.
class BarisKembali extends StatelessWidget {
  const BarisKembali({super.key, this.utama, this.onKembali, this.tinggi = 68});

  /// Tombol utama di kanan. Kosong berarti Kembali selebar layar.
  final Widget? utama;
  final VoidCallback? onKembali;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    final kanan = utama;
    final kembali = Tombol(
      'Kembali',
      ikon: 'back',
      jenis: Jenis.putih,
      tinggi: tinggi,
      huruf: 18,
      satuBaris: true,
      onTap: onKembali ?? () => Navigator.of(context).maybePop(),
    );
    if (kanan == null) return kembali;
    // Kedua tombol selalu sama tinggi.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 2, child: kembali),
          const SizedBox(width: 10),
          Expanded(flex: 3, child: kanan),
        ],
      ),
    );
  }
}

/// Pertanyaan ya atau tidak dengan tombol besar.
Future<bool> tanya(
  BuildContext context, {
  required String judul,
  required String isi,
  required String ya,
  String tidak = 'Tidak jadi',
  bool bahaya = true,
}) async {
  final jawab = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Warna.latar,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
            child: Column(
              children: [
                Text(
                  judul,
                  textAlign: TextAlign.center,
                  style: tulisan(24, tebal: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(isi, textAlign: TextAlign.center, style: tulisan(18)),
              ],
            ),
          ),
          Kaki(anak: [
            // Untuk tindakan yang merugikan kalau keliru, tombol amannya kuning.
            if (bahaya) ...[
              Tombol(
                ya,
                jenis: Jenis.merah,
                onTap: () => Navigator.of(context).pop(true),
              ),
              Tombol(
                tidak,
                tinggi: 68,
                onTap: () => Navigator.of(context).pop(false),
              ),
            ] else ...[
              Tombol(
                tidak,
                jenis: Jenis.putih,
                onTap: () => Navigator.of(context).pop(false),
              ),
              Tombol(
                ya,
                ikon: 'check',
                tinggi: 68,
                onTap: () => Navigator.of(context).pop(true),
              ),
            ],
          ]),
        ],
      ),
    ),
  );
  return jawab ?? false;
}

/// Pesan kalau penyimpanan gagal, supaya pemilik toko tidak mengira sudah masuk.
void kabarGagal(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: Warna.merah,
      content: Text(
        'Belum tersimpan. Coba sekali lagi.',
        style: tulisan(18, warna: Colors.white),
      ),
    ),
  );
}
