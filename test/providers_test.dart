import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glowpedia_3009/data/favorites_database.dart';
import 'package:glowpedia_3009/models/favorite_item.dart';
import 'package:glowpedia_3009/pages/favorites_page.dart';
import 'package:glowpedia_3009/providers/favorites_provider.dart';
import 'package:glowpedia_3009/providers/settings_provider.dart';

const _item = FavoriteItem(
  id: 'local_product:wardah-uv-shield',
  kind: 'local_product',
  title: 'UV Shield Aqua Fresh Essence SPF 50 PA++++',
  subtitle: 'Wardah • sunscreen',
);

const _itemLain = FavoriteItem(
  id: 'ingredient:niacinamide',
  kind: 'ingredient',
  title: 'Niacinamide',
  subtitle: 'Mencerahkan dan meratakan warna kulit',
);

/// Penyimpanan favorit palsu di memori untuk test.
///
/// Di aplikasi penyimpanannya SQLite ([FavoritesDatabase]), tapi
/// sqflite butuh platform channel yang tidak ada di `flutter test`,
/// jadi test memakai fake ini lewat parameter `store`.
class _FakeFavoritesStore implements FavoritesStore {
  final List<FavoriteItem> stored = <FavoriteItem>[];

  @override
  Future<List<FavoriteItem>> loadAll() async => List<FavoriteItem>.of(stored);

  @override
  Future<void> insert(FavoriteItem item) async {
    stored.removeWhere((existing) => existing.id == item.id);
    stored.insert(0, item);
  }

  @override
  Future<void> delete(String id) async {
    stored.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> clear() async {
    stored.clear();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FavoritesProvider', () {
    test('toggle menambah lalu menghapus favorit yang sama', () async {
      final store = _FakeFavoritesStore();
      final provider = FavoritesProvider(store: store);

      expect(provider.isEmpty, isTrue);
      expect(provider.toggle(_item), isTrue);
      expect(provider.count, 1);
      expect(provider.isFavorite(_item.id), isTrue);

      expect(provider.toggle(_item), isFalse);
      expect(provider.count, 0);
      expect(provider.isFavorite(_item.id), isFalse);

      await pumpEventQueue();
      expect(store.stored, isEmpty);
    });

    test('remove dan clear mengosongkan daftar', () async {
      final store = _FakeFavoritesStore();
      final provider = FavoritesProvider(store: store)..toggle(_item);
      provider.remove('id-yang-tidak-ada');
      expect(provider.count, 1);

      provider.remove(_item.id);
      expect(provider.isEmpty, isTrue);

      provider.toggle(_item);
      provider.clear();
      expect(provider.isEmpty, isTrue);

      await pumpEventQueue();
      expect(store.stored, isEmpty);
    });

    test('favorit tersimpan dan dimuat lagi oleh provider baru', () async {
      final store = _FakeFavoritesStore();
      final provider = FavoritesProvider(store: store);
      provider.toggle(_item);
      provider.toggle(_itemLain);
      await pumpEventQueue();

      // Provider baru dengan store yang sama meniru aplikasi yang
      // ditutup lalu dibuka lagi: favorit harus kembali, yang
      // paling baru ditambahkan tetap di depan.
      final reopened = FavoritesProvider(store: store);
      expect(reopened.isEmpty, isTrue);
      await reopened.load();
      expect(reopened.items, <FavoriteItem>[_itemLain, _item]);

      // Menghapus dari provider baru juga menghapus dari penyimpanan.
      reopened.remove(_item.id);
      await pumpEventQueue();
      final reopenedAgain = FavoritesProvider(store: store);
      await reopenedAgain.load();
      expect(reopenedAgain.items, <FavoriteItem>[_itemLain]);
    });

    test('FavoriteItem bisa diubah ke map dan kembali', () {
      final restored = FavoriteItem.fromMap(_item.toMap());
      expect(restored, _item);
      expect(restored.kindLabel, 'Skincare lokal');
    });
  });

  group('SettingsProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('mode gelap dan grid bisa diubah', () {
      final provider = SettingsProvider();
      expect(provider.isDarkMode, isFalse);
      expect(provider.isGridView, isFalse);

      provider.toggleDarkMode();
      provider.setGridView(true);
      expect(provider.isDarkMode, isTrue);
      expect(provider.isGridView, isTrue);
    });

    test('pengaturan tersimpan dan dimuat lagi oleh provider baru', () async {
      final provider = SettingsProvider();
      provider.setDarkMode(true);
      provider.setGridView(true);
      await pumpEventQueue();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('is_dark_mode'), isTrue);
      expect(prefs.getBool('is_grid_view'), isTrue);

      // Provider baru meniru aplikasi yang dibuka lagi.
      final reopened = SettingsProvider();
      expect(reopened.isDarkMode, isFalse);
      await reopened.load();
      expect(reopened.isDarkMode, isTrue);
      expect(reopened.isGridView, isTrue);
    });

    test('load membaca nilai yang sudah tersimpan sebelumnya', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'is_dark_mode': true,
        'is_grid_view': false,
      });

      final provider = SettingsProvider();
      await provider.load();
      expect(provider.isDarkMode, isTrue);
      expect(provider.isGridView, isFalse);
    });
  });

  testWidgets('Halaman favorit kosong lalu menampilkan item', (tester) async {
    final favorites = FavoritesProvider(store: _FakeFavoritesStore());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<FavoritesProvider>.value(value: favorites),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ],
        child: const MaterialApp(home: FavoritesPage()),
      ),
    );
    expect(find.text('Belum ada favorit'), findsOneWidget);

    favorites.toggle(_item);
    await tester.pump();
    expect(find.text(_item.title), findsOneWidget);
    expect(find.text('Skincare lokal • Wardah • sunscreen'), findsOneWidget);
  });
}
