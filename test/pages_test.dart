import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:glowpedia_3009/pages/home_page.dart';
import 'package:glowpedia_3009/pages/product_list_page.dart';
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
  }
]
''';

const _fakeContentJson = '''
{
  "version": 4,
  "updated": "2026-12-10",
  "ingredients": [],
  "makeup_guide": [],
  "skincare_guide": [],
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

ContentService _fakeContentService() {
  final client = MockClient(
    (http.Request request) async => http.Response(_fakeContentJson, 200),
  );
  return ContentService(client: client);
}

void main() {
  testWidgets('Beranda menampilkan tagline dan 4 bagian Glowpedia',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HomePage()),
    );
    expect(find.text('Your Makeup & Skincare Companion'), findsOneWidget);
    expect(find.text('Makeup Guide'), findsOneWidget);
    expect(find.text('Skincare Guide'), findsOneWidget);
    expect(find.text('Ingredient Library'), findsOneWidget);
    expect(find.text('Product Reference'), findsOneWidget);
  });

  testWidgets('Product Reference menampilkan produk dari API (fake)',
      (tester) async {
    final client = MockClient(
      (http.Request request) async => http.Response(_fakeProductsJson, 200),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ProductListPage(
          apiService: MakeupApiService(client: client),
          contentService: _fakeContentService(),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(
      find.text('Maybelline Color Sensational Lipstick'),
      findsOneWidget,
    );
    expect(find.text('maybelline • lipstick • makeup'), findsOneWidget);
    expect(
      find.text('Hydrasoothe Sunscreen Gel SPF 45 PA++++'),
      findsOneWidget,
    );
    expect(find.text('Azarine • sunscreen • skincare lokal'), findsOneWidget);
    expect(find.text('Rp65.000'), findsOneWidget);
    expect(find.text('Rp214.335'), findsOneWidget);
  });

  testWidgets('Product Reference menampilkan tombol coba lagi saat error',
      (tester) async {
    final client = MockClient(
      (http.Request request) async => http.Response('error', 500),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ProductListPage(
          apiService: MakeupApiService(client: client),
          contentService: _fakeContentService(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
