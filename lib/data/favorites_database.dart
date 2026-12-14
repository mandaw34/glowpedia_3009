// Urusan simpan favorit ke SQLite ada di file ini.
// Jadi favorit tidak hilang waktu aplikasi ditutup.

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/favorite_item.dart';


abstract class FavoritesStore {
  Future<List<FavoriteItem>> loadAll();

  // Simpan favorit baru, kalau sudah ada datanya diperbarui.
  Future<void> insert(FavoriteItem item);

  Future<void> delete(String id);

  Future<void> clear();
}

class FavoritesDatabase implements FavoritesStore {
  static const String _table = 'favorites';

  Database? _database;

  // Database dibuka sekali saja, tabel favorit dibuat kalau belum ada.
  Future<Database> _open() async {
    final existing = _database;
    if (existing != null) return existing;

    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, 'glowpedia_3009.db');
    final database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id TEXT PRIMARY KEY,
            kind TEXT NOT NULL,
            title TEXT NOT NULL,
            subtitle TEXT NOT NULL,
            image_url TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
      },
    );
    _database = database;
    return database;
  }

  @override
  Future<List<FavoriteItem>> loadAll() async {
    final db = await _open();
    final rows = await db.query(_table, orderBy: 'created_at DESC');
    return rows.map(FavoriteItem.fromMap).toList();
  }

  @override
  Future<void> insert(FavoriteItem item) async {
    final db = await _open();
    await db.insert(
      _table,
      <String, Object?>{
        ...item.toMap(),
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> delete(String id) async {
    final db = await _open();
    await db.delete(_table, where: 'id = ?', whereArgs: <Object?>[id]);
  }

  @override
  Future<void> clear() async {
    final db = await _open();
    await db.delete(_table);
  }
}
