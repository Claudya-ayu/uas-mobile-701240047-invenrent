import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/aset.dart';
import '../models/sewa.dart';

const _b = 'Baik';
const _c = 'Cukup Baik';
const _t = 'Tidak Baik';

// urutan: nama, kondisi, total, keterangan
const List<List<Object>> _dataAwal = [
  ['Komputer KOPMA', _c, 2, '-'],
  ['Stapo Listrik', _c, 4, '-'],
  ['Kipas Angin', _b, 1, '-'],
  ['Air Conditioner', _b, 1, '-'],
  ['Kulkas', _t, 3, 'Rusak'],
  ['Pemotong Kertas', _c, 1, '-'],
  ['Mouse', _c, 2, '-'],
  ['Keyboard', _c, 2, '-'],
  ['Printer Canon', _t, 1, 'Rusak'],
  ['Printer Epson L3110', _b, 1, '-'],
  ['Printer Epson L310', _c, 1, '-'],
  ['Printer 4', _c, 1, '-'],
  ['Magic Com', _t, 1, 'Rusak'],
  ['HT KOPMA', _b, 4, '-'],
  ['Steker Besar', _t, 1, 'Rusak'],
  ['Tenda Stand', _t, 2, 'Rusak'],
  ['Mesin Fotokopi Kecil', _b, 1, '-'],
  ['Mesin Fotokopi Besar', _t, 3, 'Rusak'],
  ['Cermin Kecil', _t, 1, 'Rusak'],
  ['Cermin Besar', _b, 1, '-'],
  ['Bingkai Al-Quran', _b, 1, '-'],
  ['Bingkai Lainnya', _t, 20, 'Rusak'],
  ['Alat Mug', _b, 1, '-'],
  ['Alat Ganci', _b, 1, '-'],
  ['Papan Presidium', _b, 3, '-'],
  ['Bendera Merah Putih', _b, 1, '-'],
  ['Bendera UIN STS Jambi', _b, 1, '-'],
  ['Bendera KOPMA', _b, 1, '-'],
  ['Selempang', _b, 5, '-'],
  ['Kalung Bunga', _b, 5, '-'],
  ['Rak', _b, 9, '-'],
  ['Etalase', _b, 2, '-'],
  ['Plang Sekre', _b, 1, '-'],
  ['Stop Kontak', _b, 2, '-'],
  ['Wajan', _b, 1, '-'],
  ['Galon', _b, 1, '-'],
  ['Baskom', _b, 1, '-'],
  ['Alat Pres Minuman', _t, 1, 'Rusak'],
  ['Gordon Ketum dan Bawas', _b, 2, '-'],
];

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _bukaDatabase();
    return _database!;
  }

  Future<Database> _bukaDatabase() async {
    final path = join(await getDatabasesPath(), 'invenrent.db');
    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _buatTabel,
      onUpgrade: _upgradeTabel,
    );
  }

  Future<void> _buatTabel(Database db, int version) async {
    await db.execute('''
      CREATE TABLE aset(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kondisi TEXT NOT NULL,
        total INTEGER NOT NULL,
        keterangan TEXT
      )''');
    await db.execute('''
      CREATE TABLE sewa(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        aset_id INTEGER NOT NULL,
        penyewa TEXT NOT NULL,
        asal TEXT,
        kontak TEXT,
        jumlah INTEGER NOT NULL,
        tgl_sewa TEXT NOT NULL,
        tgl_rencana_kembali TEXT,
        tgl_kembali TEXT,
        keperluan TEXT,
        status TEXT NOT NULL,
        FOREIGN KEY (aset_id) REFERENCES aset(id) ON DELETE CASCADE
      )''');
    final batch = db.batch();
    for (final d in _dataAwal) {
      batch.insert('aset', {
        'nama': d[0],
        'kondisi': d[1],
        'total': d[2],
        'keterangan': d[3],
      });
    }
    await batch.commit(noResult: true);
  }

  Future<void> _upgradeTabel(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE sewa ADD COLUMN asal TEXT');
      await db.execute('ALTER TABLE sewa ADD COLUMN kontak TEXT');
      await db.execute('ALTER TABLE sewa ADD COLUMN tgl_rencana_kembali TEXT');
      await db.execute('ALTER TABLE sewa ADD COLUMN keperluan TEXT');
    }
  }

  // ---------- ASET ----------
  Future<List<Aset>> getAset() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT a.*,
        COALESCE((SELECT SUM(s.jumlah) FROM sewa s
                  WHERE s.aset_id = a.id AND s.status = 'Dipinjam'), 0) AS dipinjam
      FROM aset a
      ORDER BY a.nama ASC''');
    return rows.map(Aset.fromMap).toList();
  }

  Future<int> insertAset(Aset aset) async {
    final db = await database;
    return db.insert('aset', aset.toMap());
  }

  Future<int> updateAset(Aset aset) async {
    final db = await database;
    return db.update('aset', aset.toMap(), where: 'id = ?', whereArgs: [aset.id]);
  }

  Future<int> deleteAset(int id) async {
    final db = await database;
    return db.delete('aset', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- SEWA ----------
  Future<List<Sewa>> getSewa() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT s.*, a.nama AS nama_aset
      FROM sewa s JOIN aset a ON a.id = s.aset_id
      ORDER BY s.id DESC''');
    return rows.map(Sewa.fromMap).toList();
  }

  Future<int> insertSewa(Sewa sewa) async {
    final db = await database;
    return db.insert('sewa', sewa.toMap());
  }

  Future<int> kembalikanSewa(int id, String tanggal) async {
    final db = await database;
    return db.update(
      'sewa',
      {'status': 'Dikembalikan', 'tgl_kembali': tanggal},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}