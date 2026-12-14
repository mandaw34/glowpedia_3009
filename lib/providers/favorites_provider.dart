// Provider favorit: data favorit dipakai bersama di detail, beranda,
// dan halaman Favorit, jadi semuanya selalu sinkron.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/favorites_database.dart';
import '../models/favorite_item.dart';

/// State favorit bersama untuk seluruh aplikasi (W3 — Provider).
///
/// Halaman yang menampilkan data memakai `context.watch` supaya ikut
/// berubah saat daftar favorit berubah, sedangkan aksi tambah/hapus
/// memakai `context.read`.
///
/// Daftar di memori adalah yang ditampilkan ke pengguna; setiap
/// perubahan juga ditulis ke SQLite lewat [FavoritesStore] supaya
/// favorit tetap ada setelah aplikasi ditutup dan dibuka lagi.
/// Penulisan ke database berjalan di belakang (tidak ditunggu),
/// jadi tampilan langsung berubah tanpa menunggu database.
///
/// [store] bisa diganti saat test dengan penyimpanan palsu di memori,
/// karena sqflite tidak tersedia di lingkungan `flutter test`.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider({FavoritesStore? store})
      : _store = store ?? FavoritesDatabase();

  final FavoritesStore _store;
  final List<FavoriteItem> _items = <FavoriteItem>[];

  /// Daftar favorit, tidak bisa diubah langsung dari luar provider.
  List<FavoriteItem> get items => List<FavoriteItem>.unmodifiable(_items);

  int get count => _items.length;

  bool get isEmpty => _items.isEmpty;

  bool isFavorite(String id) => _items.any((item) => item.id == id);

  /// memuat favorit tersimpan dari database.

  Future<void> load() async {
    try {
      final stored = await _store.loadAll();
      _items
        ..clear()
        ..addAll(stored);
      // Kasih tahu halaman lain supaya tampilannya ikut berubah.
      notifyListeners();
    } catch (error) {
      // Database gagal dibuka: aplikasi tetap jalan dengan daftar
      debugPrint('Gagal memuat favorit dari database: $error');
    }
  }

  /// menambah favorit kalau belum ada, menghapusnya kalau sudah ada.
  // Kalau sudah favorit dihapus, kalau belum ditambahkan.
  bool toggle(FavoriteItem item) {
    if (isFavorite(item.id)) {
      remove(item.id);
      return false;
    }
    _items.insert(0, item);
    notifyListeners();
    unawaited(_persist(() => _store.insert(item)));
    return true;
  }

  void remove(String id) {
    final before = _items.length;
    _items.removeWhere((item) => item.id == id);
    if (_items.length != before) {
      notifyListeners();
      unawaited(_persist(() => _store.delete(id)));
    }
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
    unawaited(_persist(_store.clear));
  }

  /// run penulisan ke database tanpa mengganggu tampilan kalau penulisan gagal.
  Future<void> _persist(Future<void> Function() write) async {
    try {
      await write();
    } catch (error) {
      debugPrint('Gagal menyimpan favorit ke database: $error');
    }
  }
}
