import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:glowpedia_3009/services/content_service.dart';
import 'package:glowpedia_3009/services/makeup_api_service.dart';

const _fakeProductsJson = '''
[
  {
    "id": 97,
    "brand": "maybelline",
    "name": "Maybelline Color Sensational Lipstick",
    "price": "12.99",
    "price_sign": null,
    "currency": null,
    "image_link": "https://example.com/lip.png",
    "product_link": "https://example.com/product",
    "website_link": "https://example.com",
    "description": "Bold color.",
    "rating": 4.5,
    "category": "lipstick",
    "product_type": "lipstick",
    "tag_list": [],
    "product_colors": []
  },
  {
    "id": 104,
    "brand": "maybelline",
    "name": "Maybelline Fit Me Foundation",
    "price": "0.0",
    "price_sign": null,
    "currency": null,
    "image_link": "https://example.com/found.png",
    "product_link": "https://example.com/product2",
    "website_link": "https://example.com",
    "description": "",
    "rating": null,
    "category": "liquid",
    "product_type": "foundation",
    "tag_list": [],
    "product_colors": []
  }
]
''';

const _fakeContentJson = '''
{
  "version": 4,
  "updated": "2026-12-10",
  "ingredients": [
    {
      "id": "ing-niacinamide",
      "name": "Niacinamide",
      "inci_name": "Niacinamide (Vitamin B3)",
      "function": "Mencerahkan.",
      "benefits": ["Menyamarkan noda hitam"],
      "suitable_for": ["Kulit berminyak"],
      "avoid_with": [],
      "concentration": "2-5%",
      "usage_note": "Pagi dan malam.",
      "caution": "Mulai dari konsentrasi rendah."
    }
  ],
  "makeup_guide": [
    {
      "id": "mk-foundation",
      "name": "Foundation",
      "category": "Wajah",
      "function": "Meratakan warna kulit.",
      "finish": "Matte / Dewy",
      "coverage": "Medium",
      "how_to": "Aplikasikan tipis.",
      "shade_tip": "Coba di rahang."
    }
  ],
  "skincare_guide": [
    {
      "id": "sk-cleanser",
      "name": "Cleanser",
      "function": "Membersihkan kotoran.",
      "how_to": "Usapkan lembut.",
      "skin_type": "Semua jenis kulit",
      "step_am": 1,
      "step_pm": 1
    }
  ],
  "skin_profiles": [],
  "concerns": [],
  "local_products": [
    {
      "id": "local-azarine-hydrasoothe-sunscreen",
      "name": "Hydrasoothe Sunscreen Gel SPF 45 PA++++",
      "brand": "Azarine",
      "category": "skincare",
      "product_type": "sunscreen",
      "description": "Sunscreen gel brand lokal.",
      "image_url": "https://example.com/azarine.jpg",
      "price_idr": 65000,
      "key_ingredients": ["Niacinamide"],
      "ingredient_ids": ["ing-niacinamide"],
      "suitable_skin_types": ["skin-oily"],
      "concerns": ["concern-dark-spots"],
      "how_to_use": "Pakai di pagi hari.",
      "source_url": "https://example.com/azarine"
    }
  ]
}
''';

void main() {
  group('MakeupApiService (Makeup API)', () {
    test('fetchProducts mem-parse 2 produk dan mengirim brand sebagai query',
        () async {
      Uri? seenUri;
      final client = MockClient((http.Request request) async {
        seenUri = request.url;
        return http.Response(_fakeProductsJson, 200);
      });

      final products = await MakeupApiService(client: client)
          .fetchProducts(brand: 'maybelline');

      expect(products, hasLength(2));
      expect(products.first.name, contains('Lipstick'));
      expect(products.last.rating, isNull);
      expect(seenUri?.queryParameters['brand'], 'maybelline');
    });

    test('fetchProducts melempar Exception saat server error', () async {
      final client = MockClient(
        (http.Request request) async => http.Response('error', 500),
      );
      expect(
        () => MakeupApiService(client: client).fetchProducts(),
        throwsException,
      );
    });
  });

  group('ContentService (JSON kurasi Glowpedia)', () {
    test('fetchContent mem-parse guide dan ingredients', () async {
      final client = MockClient(
        (http.Request request) async => http.Response(_fakeContentJson, 200),
      );

      final content = await ContentService(client: client).fetchContent();

      expect(content.version, 4);
      expect(content.makeupGuide, hasLength(1));
      expect(content.makeupGuide.first.name, 'Foundation');
      expect(content.skincareGuide.first.name, 'Cleanser');
      expect(content.ingredients.first.name, 'Niacinamide');
      expect(content.localProducts, hasLength(1));
      expect(content.localProducts.first.brand, 'Azarine');
      expect(content.localProducts.first.displayPriceIdr, 'Rp65.000');
    });

    test('fetchContent melempar Exception saat file belum ada (404)', () async {
      final client = MockClient(
        (http.Request request) async => http.Response('Not Found', 404),
      );
      expect(
        () => ContentService(client: client).fetchContent(),
        throwsException,
      );
    });
  });

  test('jsonDecode dipakai untuk memastikan string fake valid', () {
    expect(jsonDecode(_fakeProductsJson), isA<List>());
    expect(jsonDecode(_fakeContentJson), isA<Map>());
  });
}
