import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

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

void main() {
  group('FavoritesProvider', () {
    test('toggle menambah lalu menghapus favorit yang sama', () {
      final provider = FavoritesProvider();

      expect(provider.isEmpty, isTrue);
      expect(provider.toggle(_item), isTrue);
      expect(provider.count, 1);
      expect(provider.isFavorite(_item.id), isTrue);

      expect(provider.toggle(_item), isFalse);
      expect(provider.count, 0);
      expect(provider.isFavorite(_item.id), isFalse);
    });

    test('remove dan clear mengosongkan daftar', () {
      final provider = FavoritesProvider()..toggle(_item);
      provider.remove('id-yang-tidak-ada');
      expect(provider.count, 1);

      provider.remove(_item.id);
      expect(provider.isEmpty, isTrue);

      provider.toggle(_item);
      provider.clear();
      expect(provider.isEmpty, isTrue);
    });

    test('FavoriteItem bisa diubah ke map dan kembali', () {
      final restored = FavoriteItem.fromMap(_item.toMap());
      expect(restored, _item);
      expect(restored.kindLabel, 'Skincare lokal');
    });
  });

  group('SettingsProvider', () {
    test('mode gelap dan grid bisa diubah', () {
      final provider = SettingsProvider();
      expect(provider.isDarkMode, isFalse);
      expect(provider.isGridView, isFalse);

      provider.toggleDarkMode();
      provider.setGridView(true);
      expect(provider.isDarkMode, isTrue);
      expect(provider.isGridView, isTrue);
    });
  });

  testWidgets('Halaman favorit kosong lalu menampilkan item', (tester) async {
    final favorites = FavoritesProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<FavoritesProvider>.value(
        value: favorites,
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
