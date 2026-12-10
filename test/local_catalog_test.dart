import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glowpedia_3009/models/content_models.dart';

void main() {
  group('Katalog skincare lokal di glowpedia_content.json', () {
    late GlowpediaContent content;

    setUpAll(() {
      final raw = File('glowpedia_content.json').readAsStringSync();
      content = GlowpediaContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    });

    test('berisi 100 produk dari 10 brand, masing-masing 10 produk', () {
      expect(content.version, 5);
      expect(content.localProducts, hasLength(100));

      final countByBrand = <String, int>{};
      for (final product in content.localProducts) {
        countByBrand.update(
          product.brand,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }

      expect(countByBrand, hasLength(10));
      expect(countByBrand.values, everyElement(10));
    });

    test('id dan URL gambar unik serta memakai HTTPS', () {
      final ids = content.localProducts.map((product) => product.id).toSet();
      final images =
          content.localProducts.map((product) => product.imageUrl).toSet();

      expect(ids, hasLength(100));
      expect(images, hasLength(100));
      expect(
        content.localProducts.every(
          (product) => product.imageUrl.startsWith('https://'),
        ),
        isTrue,
      );
    });

    test('semua produk skincare punya data dasar untuk detail dan quiz', () {
      for (final product in content.localProducts) {
        expect(product.category, 'skincare', reason: product.id);
        expect(product.name, isNotEmpty, reason: product.id);
        expect(product.productType, isNotEmpty, reason: product.id);
        expect(product.description, isNotEmpty, reason: product.id);
        expect(product.priceIdr, greaterThan(0), reason: product.id);
        expect(product.suitableSkinTypes, isNotEmpty, reason: product.id);
        expect(product.concerns, isNotEmpty, reason: product.id);
        expect(product.howToUse, isNotEmpty, reason: product.id);
        expect(product.sourceUrl, startsWith('https://'), reason: product.id);
      }
    });
  });
}
