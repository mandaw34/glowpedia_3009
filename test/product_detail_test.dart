import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:glowpedia_3009/models/makeup_product.dart';
import 'package:glowpedia_3009/pages/product_detail_page.dart';
import 'package:glowpedia_3009/pages/product_list_page.dart';
import 'package:glowpedia_3009/providers/favorites_provider.dart';
import 'package:glowpedia_3009/providers/settings_provider.dart';
import 'package:glowpedia_3009/services/content_service.dart';
import 'package:glowpedia_3009/services/makeup_api_service.dart';

MakeupProduct _fakeProduct(
    {double? rating = 4.5, String description = 'Bold color.'}) {
  return MakeupProduct(
    id: 97,
    brand: 'maybelline',
    name: 'Maybelline Color Sensational Lipstick',
    priceRaw: '12.99',
    price: 12.99,
    imageLink: 'https://example.com/lip.png',
    productLink: 'https://example.com/product',
    websiteLink: 'https://example.com',
    description: description,
    rating: rating,
    category: 'lipstick',
    productType: 'lipstick',
    tagList: const <String>['Vegan'],
    productColors: const <ProductColor>[
      ProductColor(hexValue: '#AC7773', colourName: 'Nude Pink'),
    ],
  );
}

/// Membungkus halaman dengan provider yang sama seperti di main.dart.
Widget _wrap(Widget home) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ChangeNotifierProvider(create: (_) => SettingsProvider()),
    ],
    child: MaterialApp(home: home),
  );
}

void main() {
  testWidgets('Detail menampilkan nama, harga, rating, deskripsi, dan shade',
      (tester) async {
    await tester.pumpWidget(_wrap(ProductDetailPage(product: _fakeProduct())));
    expect(
      find.text('Maybelline Color Sensational Lipstick'),
      findsNWidgets(2),
    );
    expect(find.text('Rp214.335'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('Bold color.'), findsOneWidget);
    expect(find.text('Nude Pink'), findsOneWidget);
    expect(find.byType(Hero), findsOneWidget);
  });

  testWidgets('Detail menampilkan "Belum ada rating" bila rating null',
      (tester) async {
    await tester.pumpWidget(
      _wrap(ProductDetailPage(
        product: _fakeProduct(rating: null, description: ''),
      )),
    );
    expect(find.text('Belum ada rating'), findsOneWidget);
    expect(find.text('Tidak ada deskripsi untuk produk ini.'), findsOneWidget);
  });

  testWidgets('Ketuk item di list membuka halaman detail (Hero)',
      (tester) async {
    const oneProductJson = '''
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
    "tag_list": ["Vegan"],
    "product_colors": [
      {"hex_value": "#AC7773", "colour_name": "Nude Pink"}
    ]
  }
]
''';
    final client = MockClient(
      (http.Request request) async => http.Response(oneProductJson, 200),
    );
    final contentClient = MockClient(
      (http.Request request) async => http.Response(
        '{"version":4,"ingredients":[],"makeup_guide":[],'
        '"skincare_guide":[],"skin_profiles":[],"concerns":[],'
        '"local_products":[]}',
        200,
      ),
    );
    await tester.pumpWidget(
      _wrap(ProductListPage(
        apiService: MakeupApiService(client: client),
        contentService: ContentService(client: contentClient),
      )),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maybelline Color Sensational Lipstick'));
    await tester.pumpAndSettle();
    expect(find.text('Deskripsi'), findsOneWidget);
    expect(find.text('Nude Pink'), findsOneWidget);
  });
}
