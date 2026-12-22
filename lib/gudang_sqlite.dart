import 'package:path/path.dart' as jalur;
import 'package:sqflite/sqflite.dart';

import 'gudang.dart';
import 'model.dart';

/// Catatan toko di dalam HP. Tidak memerlukan internet.
class GudangSqlite implements Gudang {
  GudangSqlite._(this._db);

  final Database _db;

  static Future<GudangSqlite> buka() async {
    final berkas = jalur.join(await getDatabasesPath(), 'rakpenuh.db');
    final db = await openDatabase(
      berkas,
      version: 2,
      onUpgrade: (db, lama, baru) async {
        // Versi 1 belum punya kolom ini. Data toko tidak dihapus.
        if (lama < 2) {
          await db.execute(
            'ALTER TABLE barang ADD COLUMN dihitung INTEGER NOT NULL DEFAULT 1',
          );
          await db.execute('ALTER TABLE barang ADD COLUMN foto TEXT');
        }
      },
      onCreate: (db, versi) async {
        await db.execute('''
          CREATE TABLE barang (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            ukuran TEXT NOT NULL DEFAULT '',
            simbol TEXT NOT NULL,
            harga INTEGER NOT NULL,
            harga_beli INTEGER,
            stok INTEGER NOT NULL DEFAULT 0,
            laku INTEGER NOT NULL DEFAULT 0,
            dihapus INTEGER NOT NULL DEFAULT 0,
            dihitung INTEGER NOT NULL DEFAULT 1,
            foto TEXT
          )''');
        await db.execute('''
          CREATE TABLE penjualan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            waktu INTEGER NOT NULL,
            total INTEGER NOT NULL,
            diterima INTEGER NOT NULL,
            dibatalkan INTEGER
          )''');
        await db.execute('''
          CREATE TABLE baris_jual (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_jual INTEGER NOT NULL REFERENCES penjualan(id),
            id_barang INTEGER,
            nama TEXT NOT NULL,
            ukuran TEXT NOT NULL,
            simbol TEXT NOT NULL,
            harga INTEGER NOT NULL,
            harga_beli INTEGER,
            jumlah INTEGER NOT NULL
          )''');
        await db.execute('CREATE INDEX baris_per_jual ON baris_jual(id_jual)');
        await db.execute('CREATE INDEX jual_per_waktu ON penjualan(waktu)');
        await db.execute('''
          CREATE TABLE barang_masuk (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            waktu INTEGER NOT NULL,
            id_barang INTEGER NOT NULL,
            jumlah INTEGER NOT NULL
          )''');
        await db.execute(
          'CREATE TABLE setelan (kunci TEXT PRIMARY KEY, nilai TEXT NOT NULL)',
        );
      },
    );
    return GudangSqlite._(db);
  }

  int get _sekarang => DateTime.now().millisecondsSinceEpoch;

  @override
  Future<List<Barang>> semuaBarang() async {
    final hasil = await _db.query('barang', where: 'dihapus = 0', orderBy: 'id');
    return [
      for (final b in hasil)
        Barang(
          id: b['id'] as int?,
          nama: b['nama'] as String,
          ukuran: b['ukuran'] as String,
          simbol: b['simbol'] as String,
          harga: b['harga'] as int,
          hargaBeli: b['harga_beli'] as int?,
          stok: b['stok'] as int,
          laku: b['laku'] as int,
          dihitung: b['dihitung'] == 1,
          foto: b['foto'] as String?,
        ),
    ];
  }

  @override
  Future<int> simpanBarang(Barang b) async {
    final isi = <String, Object?>{
      'nama': b.nama,
      'ukuran': b.ukuran,
      'simbol': b.simbol,
      'harga': b.harga,
      'harga_beli': b.hargaBeli,
      'stok': b.stok,
      'dihitung': b.dihitung ? 1 : 0,
      'foto': b.foto,
    };
    final id = b.id;
    if (id == null) return _db.insert('barang', isi);
    await _db.update('barang', isi, where: 'id = ?', whereArgs: [id]);
    return id;
  }

  @override
  Future<void> hapusBarang(int id) async {
    // Hanya disembunyikan, supaya penjualan lama tetap utuh.
    await _db.update('barang', {'dihapus': 1}, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> barangMasuk(int id, int jumlah) async {
    await _db.transaction((t) async {
      await t.insert('barang_masuk', {
        'waktu': _sekarang,
        'id_barang': id,
        'jumlah': jumlah,
      });
      await t.rawUpdate(
        'UPDATE barang SET stok = stok + ? WHERE id = ?',
        [jumlah, id],
      );
    });
  }

  @override
  Future<int> catatJual(Penjualan p) {
    return _db.transaction((t) async {
      final idJual = await t.insert('penjualan', {
        'waktu': p.waktu.millisecondsSinceEpoch,
        'total': p.total,
        'diterima': p.diterima,
      });
      for (final b in p.baris) {
        await t.insert('baris_jual', {
          'id_jual': idJual,
          'id_barang': b.idBarang,
          'nama': b.nama,
          'ukuran': b.ukuran,
          'simbol': b.simbol,
          'harga': b.harga,
          'harga_beli': b.hargaBeli,
          'jumlah': b.jumlah,
        });
        if (b.idBarang != null) {
          await t.rawUpdate(
            'UPDATE barang SET stok = stok - ?, laku = laku + ? WHERE id = ?',
            [b.jumlah, b.jumlah, b.idBarang],
          );
        }
      }
      return idJual;
    });
  }

  @override
  Future<void> batalkan(int idJual) async {
    await _db.transaction((t) async {
      final berubah = await t.rawUpdate(
        'UPDATE penjualan SET dibatalkan = ? WHERE id = ? AND dibatalkan IS NULL',
        [_sekarang, idJual],
      );
      if (berubah == 0) return;
      final baris = await t.query(
        'baris_jual',
        where: 'id_jual = ? AND id_barang IS NOT NULL',
        whereArgs: [idJual],
      );
      for (final b in baris) {
        await t.rawUpdate(
          'UPDATE barang SET stok = stok + ?, laku = laku - ? WHERE id = ?',
          [b['jumlah'], b['jumlah'], b['id_barang']],
        );
      }
    });
  }

  @override
  Future<String?> baca(String kunci) async {
    final hasil = await _db.query(
      'setelan',
      where: 'kunci = ?',
      whereArgs: [kunci],
    );
    return hasil.isEmpty ? null : hasil.first['nilai'] as String;
  }

  @override
  Future<void> tulis(String kunci, String nilai) async {
    await _db.insert(
      'setelan',
      {'kunci': kunci, 'nilai': nilai},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
