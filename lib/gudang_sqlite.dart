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
      version: 3,
      onUpgrade: (db, lama, baru) async {
        // Data toko tidak pernah dihapus saat memperbarui.
        if (lama < 2) {
          await db.execute(
            'ALTER TABLE barang ADD COLUMN dihitung INTEGER NOT NULL DEFAULT 1',
          );
          await db.execute('ALTER TABLE barang ADD COLUMN foto TEXT');
        }
        if (lama < 3) await _tabelVersi3(db);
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
        await _tabelVersi3(db);
      },
    );
    return GudangSqlite._(db);
  }

  int get _sekarang => DateTime.now().millisecondsSinceEpoch;

  /// Tabel untuk kredit, sales, dan tutup toko (versi 3).
  static Future<void> _tabelVersi3(Database db) async {
    await db.execute('ALTER TABLE penjualan ADD COLUMN id_pelanggan INTEGER');
    await db.execute(
      'CREATE INDEX jual_per_pelanggan ON penjualan(id_pelanggan)',
    );
    await db.execute('''
      CREATE TABLE pelanggan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        dibuat INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE bayar_kredit (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_pelanggan INTEGER NOT NULL,
        jumlah INTEGER NOT NULL,
        waktu INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE tagihan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sales TEXT NOT NULL,
        jumlah INTEGER NOT NULL,
        dibayar INTEGER NOT NULL DEFAULT 0,
        jatuh_tempo INTEGER,
        foto TEXT,
        dibuat INTEGER NOT NULL,
        dihapus INTEGER NOT NULL DEFAULT 0
      )''');
    await db.execute('''
      CREATE TABLE bayar_sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_tagihan INTEGER NOT NULL,
        jumlah INTEGER NOT NULL,
        waktu INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE tutup_toko (
        tanggal TEXT PRIMARY KEY,
        waktu INTEGER NOT NULL,
        modal INTEGER,
        laci INTEGER,
        seharusnya INTEGER,
        alasan TEXT
      )''');
  }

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
        'id_pelanggan': p.idPelanggan,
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

  /// Mengisi baris barang ke setiap penjualan dengan satu kueri.
  Future<List<Penjualan>> _penjualan(String where, List<Object?> args) async {
    final jual = await _db.query(
      'penjualan',
      where: where,
      whereArgs: args,
      orderBy: 'waktu',
    );
    if (jual.isEmpty) return [];
    final ids = [for (final j in jual) j['id'] as int];
    final baris = <int, List<BarisJual>>{};
    // Dipecah supaya kueri tidak terlalu panjang.
    for (var i = 0; i < ids.length; i += 500) {
      final potong = ids.sublist(i, i + 500 > ids.length ? ids.length : i + 500);
      final hasil = await _db.query(
        'baris_jual',
        where: 'id_jual IN (${List.filled(potong.length, '?').join(',')})',
        whereArgs: potong,
        orderBy: 'id',
      );
      for (final b in hasil) {
        (baris[b['id_jual'] as int] ??= []).add(
          BarisJual(
            idBarang: b['id_barang'] as int?,
            nama: b['nama'] as String,
            ukuran: b['ukuran'] as String,
            simbol: b['simbol'] as String,
            harga: b['harga'] as int,
            hargaBeli: b['harga_beli'] as int?,
            jumlah: b['jumlah'] as int,
          ),
        );
      }
    }
    return [
      for (final j in jual)
        Penjualan(
          id: j['id'] as int,
          waktu: DateTime.fromMillisecondsSinceEpoch(j['waktu'] as int),
          baris: baris[j['id']] ?? const [],
          diterima: j['diterima'] as int,
          idPelanggan: j['id_pelanggan'] as int?,
          batal: j['dibatalkan'] != null,
        ),
    ];
  }

  @override
  Future<List<Penjualan>> penjualanAntara(DateTime dari, DateTime sampai) =>
      _penjualan('waktu >= ? AND waktu < ?', [
        dari.millisecondsSinceEpoch,
        sampai.millisecondsSinceEpoch,
      ]);

  @override
  Future<List<Penjualan>> penjualanKredit() =>
      _penjualan('id_pelanggan IS NOT NULL', []);

  @override
  Future<List<Pelanggan>> semuaPelanggan() async {
    final hasil = await _db.query('pelanggan', orderBy: 'id');
    return [
      for (final p in hasil)
        Pelanggan(
          id: p['id'] as int,
          nama: p['nama'] as String,
          dibuat: DateTime.fromMillisecondsSinceEpoch(p['dibuat'] as int),
        ),
    ];
  }

  @override
  Future<int> tambahPelanggan(String nama) =>
      _db.insert('pelanggan', {'nama': nama, 'dibuat': _sekarang});

  @override
  Future<void> bayarKredit(BayarKredit b) async {
    await _db.insert('bayar_kredit', {
      'id_pelanggan': b.idPelanggan,
      'jumlah': b.jumlah,
      'waktu': b.waktu.millisecondsSinceEpoch,
    });
  }

  @override
  Future<List<BayarKredit>> bayaranKredit({
    int? idPelanggan,
    DateTime? dari,
    DateTime? sampai,
  }) async {
    final syarat = <String>[];
    final isi = <Object?>[];
    if (idPelanggan != null) {
      syarat.add('id_pelanggan = ?');
      isi.add(idPelanggan);
    }
    if (dari != null) {
      syarat.add('waktu >= ?');
      isi.add(dari.millisecondsSinceEpoch);
    }
    if (sampai != null) {
      syarat.add('waktu < ?');
      isi.add(sampai.millisecondsSinceEpoch);
    }
    final hasil = await _db.query(
      'bayar_kredit',
      where: syarat.isEmpty ? null : syarat.join(' AND '),
      whereArgs: isi.isEmpty ? null : isi,
      orderBy: 'waktu',
    );
    return [
      for (final b in hasil)
        BayarKredit(
          id: b['id'] as int,
          idPelanggan: b['id_pelanggan'] as int,
          jumlah: b['jumlah'] as int,
          waktu: DateTime.fromMillisecondsSinceEpoch(b['waktu'] as int),
        ),
    ];
  }

  @override
  Future<List<Tagihan>> semuaTagihan() async {
    final hasil = await _db.query('tagihan', where: 'dihapus = 0', orderBy: 'id');
    return [
      for (final t in hasil)
        Tagihan(
          id: t['id'] as int,
          sales: t['sales'] as String,
          jumlah: t['jumlah'] as int,
          dibayar: t['dibayar'] as int,
          jatuhTempo: t['jatuh_tempo'] == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(t['jatuh_tempo'] as int),
          foto: t['foto'] as String?,
          dibuat: DateTime.fromMillisecondsSinceEpoch(t['dibuat'] as int),
        ),
    ];
  }

  @override
  Future<int> simpanTagihan(Tagihan t) async {
    final isi = <String, Object?>{
      'sales': t.sales,
      'jumlah': t.jumlah,
      'dibayar': t.dibayar,
      'jatuh_tempo': t.jatuhTempo?.millisecondsSinceEpoch,
      'foto': t.foto,
      'dibuat': t.dibuat.millisecondsSinceEpoch,
    };
    final id = t.id;
    if (id == null) return _db.insert('tagihan', isi);
    await _db.update('tagihan', isi, where: 'id = ?', whereArgs: [id]);
    return id;
  }

  @override
  Future<void> hapusTagihan(int id) async {
    await _db.update('tagihan', {'dihapus': 1}, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> bayarTagihan(int id, int jumlah) async {
    await _db.transaction((t) async {
      await t.insert('bayar_sales', {
        'id_tagihan': id,
        'jumlah': jumlah,
        'waktu': _sekarang,
      });
      await t.rawUpdate(
        'UPDATE tagihan SET dibayar = dibayar + ? WHERE id = ?',
        [jumlah, id],
      );
    });
  }

  @override
  Future<List<BayarSales>> bayaranSales(DateTime dari, DateTime sampai) async {
    final hasil = await _db.query(
      'bayar_sales',
      where: 'waktu >= ? AND waktu < ?',
      whereArgs: [dari.millisecondsSinceEpoch, sampai.millisecondsSinceEpoch],
    );
    return [
      for (final b in hasil)
        BayarSales(
          idTagihan: b['id_tagihan'] as int,
          jumlah: b['jumlah'] as int,
          waktu: DateTime.fromMillisecondsSinceEpoch(b['waktu'] as int),
        ),
    ];
  }

  @override
  Future<void> simpanTutup(TutupHari t) async {
    await _db.insert(
      'tutup_toko',
      {
        'tanggal': t.tanggal,
        'waktu': t.waktu.millisecondsSinceEpoch,
        'modal': t.modal,
        'laci': t.laci,
        'seharusnya': t.seharusnya,
        'alasan': t.alasan,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  TutupHari _tutup(Map<String, Object?> t) => TutupHari(
        tanggal: t['tanggal'] as String,
        waktu: DateTime.fromMillisecondsSinceEpoch(t['waktu'] as int),
        modal: t['modal'] as int?,
        laci: t['laci'] as int?,
        seharusnya: t['seharusnya'] as int?,
        alasan: t['alasan'] as String?,
      );

  @override
  Future<TutupHari?> tutupTanggal(String tanggal) async {
    final hasil = await _db.query(
      'tutup_toko',
      where: 'tanggal = ?',
      whereArgs: [tanggal],
    );
    return hasil.isEmpty ? null : _tutup(hasil.first);
  }

  @override
  Future<TutupHari?> tutupTerakhir() async {
    final hasil = await _db.query('tutup_toko', orderBy: 'waktu DESC', limit: 1);
    return hasil.isEmpty ? null : _tutup(hasil.first);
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
