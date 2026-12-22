import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'gaya.dart';
import 'gudang_sqlite.dart';
import 'layar/mulai.dart';
import 'layar/utama.dart';
import 'toko.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final folder = Directory('${(await getApplicationDocumentsDirectory()).path}/foto');
  await folder.create(recursive: true);
  folderFoto = folder.path;
  final toko = Toko(await GudangSqlite.buka());
  await toko.buka();
  runApp(AplikasiRakpenuh(toko: toko));
}

class AplikasiRakpenuh extends StatelessWidget {
  const AplikasiRakpenuh({super.key, required this.toko});

  final Toko toko;

  @override
  Widget build(BuildContext context) {
    return LingkupToko(
      toko: toko,
      child: MaterialApp(
        title: 'Rakpenuh',
        debugShowCheckedModeBanner: false,
        theme: temaRakpenuh(),
        // Tulisan ikut setelan HP, tetapi dibatasi supaya tombol tidak terpotong.
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 1,
          maxScaleFactor: 1.3,
          child: child!,
        ),
        home: const _Pintu(),
      ),
    );
  }
}

class _Pintu extends StatelessWidget {
  const _Pintu();

  @override
  Widget build(BuildContext context) {
    return LingkupToko.lihat(context).sudahMulai
        ? const LayarUtama()
        : const LayarSelamat();
  }
}
