// Provider pengaturan: mode gelap dan pilihan list/grid.
// Pilihannya disimpan supaya tidak berubah setelah aplikasi dibuka lagi.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Pengaturan disimpan di HP pakai SharedPreferences.
/// pengaturan disimpan permanen dengan SharedPreferences
class SettingsProvider extends ChangeNotifier {
  static const String _darkModeKey = 'is_dark_mode';
  static const String _gridViewKey = 'is_grid_view';

  bool _isDarkMode = false;
  bool _isGridView = false;

  bool get isDarkMode => _isDarkMode;

  bool get isGridView => _isGridView;

  /// pengaturan tersimpan dari SharedPreferences.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool(_darkModeKey) ?? false;
      _isGridView = prefs.getBool(_gridViewKey) ?? false;
      notifyListeners();
    } catch (error) {
      debugPrint('Gagal memuat pengaturan: $error');
    }
  }

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    unawaited(_save(_darkModeKey, value));
  }

  void toggleDarkMode() => setDarkMode(!_isDarkMode);

  void setGridView(bool value) {
    if (_isGridView == value) return;
    _isGridView = value;
    notifyListeners();
    unawaited(_save(_gridViewKey, value));
  }

  void toggleGridView() => setGridView(!_isGridView);

  Future<void> _save(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (error) {
      debugPrint('Gagal menyimpan pengaturan $key: $error');
    }
  }
}
