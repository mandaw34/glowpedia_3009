import 'package:flutter_test/flutter_test.dart';
import 'package:glowpedia_3009/models/content_models.dart';
import 'package:glowpedia_3009/models/makeup_product.dart';

void main() {
  group('MakeupProduct.fromJson (Makeup API)', () {
    test('produk Maybelline id 97 ter-parse lengkap', () {
      const json = <String, dynamic>{
        'id': 97,
        'brand': 'maybelline',
        'name': 'Maybelline Color Sensational Vivid Matte Liquid Lip Colour',
        'price': '12.99',
        'price_sign': null,
        'currency': null,
        'image_link': 'https://example.com/lip.png',
        'product_link': 'https://example.com/product',
        'website_link': 'https://example.com',
        'description': 'Bold, vivid color.',
        'rating': null,
        'category': 'lipstick',
        'product_type': 'lipstick',
        'tag_list': <String>[],
        'product_colors': <Map<String, dynamic>>[
          {'hex_value': '#AC7773', 'colour_name': 'Nude Thrill '},
          {'hex_value': '#D65F84', 'colour_name': 'Pink Charge '},
        ],
      };
      final product = MakeupProduct.fromJson(json);
      expect(product.id, 97);
      expect(product.brand, 'maybelline');
      expect(product.priceRaw, '12.99');
      expect(product.price, 12.99);
      expect(product.rating, isNull);
      expect(product.productType, 'lipstick');
      expect(product.tagList, isEmpty);
      expect(product.productColors.length, 2);
      expect(product.productColors.first.hexValue, '#AC7773');
      expect(product.productColors.first.colourName, 'Nude Thrill');
      expect(product.displayPrice, 'Rp214.335');
      expect(product.displayPriceIdr, 'Rp214.335');
    });

    test('harga angka, rating angka, dan field null ditangani', () {
      const json = <String, dynamic>{
        'id': 1,
        'brand': 'nyx',
        'name': 'NYX Test',
        'price': 5.5,
        'price_sign': r'$',
        'currency': 'USD',
        'image_link': null,
        'product_link': null,
        'website_link': null,
        'description': null,
        'rating': 4.5,
        'category': null,
        'product_type': 'lipstick',
        'tag_list': <String>['Vegan'],
        'product_colors': null,
      };
      final product = MakeupProduct.fromJson(json);
      expect(product.price, 5.5);
      expect(product.priceRaw, '5.5');
      expect(product.rating, 4.5);
      expect(product.imageLink, '');
      expect(product.description, '');
      expect(product.tagList, <String>['Vegan']);
      expect(product.productColors, isEmpty);
      expect(product.displayPrice, 'Rp90.750');
      expect(product.displayPriceIdr, 'Rp90.750');
    });

    test('produk tanpa harga menampilkan "-"', () {
      const json = <String, dynamic>{
        'id': 2,
        'brand': 'test',
        'name': 'Tanpa Harga',
        'price': null,
        'rating': null,
        'product_type': 'blush',
        'tag_list': null,
        'product_colors': <Map<String, dynamic>>[],
      };
      final product = MakeupProduct.fromJson(json);
      expect(product.price, isNull);
      expect(product.displayPrice, '-');
      expect(product.displayPriceIdr, '-');
    });
  });

  group('Content models (glowpedia_content.json)', () {
    test('Ingredient Niacinamide ter-parse lengkap', () {
      const json = <String, dynamic>{
        'id': 'ing-niacinamide',
        'name': 'Niacinamide',
        'inci_name': 'Niacinamide (Vitamin B3)',
        'function': 'Mencerahkan, mengontrol minyak.',
        'benefits': <String>['Menyamarkan noda hitam', 'Menenangkan kemerahan'],
        'suitable_for': <String>['Kulit berminyak', 'Kulit sensitif'],
        'avoid_with': <String>[
          'Vitamin C murni (asam askorbat) dosis tinggi dalam satu langkah'
        ],
        'concentration': '2-5%',
        'usage_note': 'Umumnya aman dipakai pagi dan malam.',
        'caution': 'Mulai dari konsentrasi rendah bila kulit sensitif.',
      };
      final ingredient = Ingredient.fromJson(json);
      expect(ingredient.id, 'ing-niacinamide');
      expect(ingredient.name, 'Niacinamide');
      expect(ingredient.inciName, 'Niacinamide (Vitamin B3)');
      expect(ingredient.benefits.length, 2);
      expect(ingredient.suitableFor, contains('Kulit berminyak'));
      expect(ingredient.avoidWith.length, 1);
      expect(ingredient.concentration, '2-5%');
    });

    test('SkincareGuide Cleanser dan Sunscreen: step_pm null ditangani', () {
      const cleanserJson = <String, dynamic>{
        'id': 'sk-cleanser',
        'name': 'Cleanser',
        'function': 'Membersihkan kotoran.',
        'how_to': 'Usapkan lembut 30-60 detik.',
        'skin_type': 'Semua jenis kulit',
        'step_am': 1,
        'step_pm': 1,
      };
      const sunscreenJson = <String, dynamic>{
        'id': 'sk-sunscreen',
        'name': 'Sunscreen',
        'function': 'Melindungi kulit dari sinar UV.',
        'how_to': 'Pakai 2 ruas jari.',
        'skin_type': 'Semua jenis kulit',
        'step_am': 7,
        'step_pm': null,
      };
      final cleanser = SkincareGuide.fromJson(cleanserJson);
      final sunscreen = SkincareGuide.fromJson(sunscreenJson);
      expect(cleanser.stepAm, 1);
      expect(cleanser.stepPm, 1);
      expect(sunscreen.stepAm, 7);
      expect(sunscreen.stepPm, isNull);
    });

    test('SkinProfile berminyak memuat brand rekomendasi', () {
      const json = <String, dynamic>{
        'id': 'skin-oily',
        'name': 'Berminyak',
        'description': 'Kulit cepat mengilap.',
        'characteristics': <String>['Cepat mengilap setelah cuci muka'],
        'recommended_ingredients': <String>[
          'ing-niacinamide',
          'ing-salicylic-acid'
        ],
        'avoid_ingredients': <String>['ing-glycolic-acid'],
        'skincare_focus': <String>['Moisturizer gel ringan'],
        'makeup_tips': 'Pilih finish matte.',
        'recommended_product_types': <String>['foundation', 'powder'],
        'recommended_brands': <String>['clinique', 'nyx', 'maybelline'],
        'brand_note': 'Brand diambil dari Makeup API.',
      };
      final profile = SkinProfile.fromJson(json);
      expect(profile.name, 'Berminyak');
      expect(
          profile.recommendedBrands, <String>['clinique', 'nyx', 'maybelline']);
      expect(profile.recommendedIngredients, contains('ing-niacinamide'));
      expect(profile.avoidIngredients, contains('ing-glycolic-acid'));
    });

    test('GlowpediaContent mem-parse satu item tiap bagian', () {
      const json = <String, dynamic>{
        'version': 4,
        'updated': '2026-12-02',
        'ingredients': <Map<String, dynamic>>[
          {
            'id': 'ing-niacinamide',
            'name': 'Niacinamide',
            'inci_name': 'Niacinamide (Vitamin B3)',
            'function': 'Mencerahkan.',
            'benefits': <String>[],
            'suitable_for': <String>[],
            'avoid_with': <String>[],
            'concentration': '2-5%',
            'usage_note': '',
            'caution': '',
          }
        ],
        'makeup_guide': <Map<String, dynamic>>[
          {
            'id': 'mk-foundation',
            'name': 'Foundation',
            'category': 'Wajah',
            'function': 'Meratakan warna kulit.',
            'finish': 'Matte / Dewy / Satin',
            'coverage': 'Sheer / Medium / Full',
            'how_to': 'Aplikasikan tipis.',
            'shade_tip': 'Coba di rahang.',
          }
        ],
        'skincare_guide': <Map<String, dynamic>>[
          {
            'id': 'sk-cleanser',
            'name': 'Cleanser',
            'function': 'Membersihkan.',
            'how_to': 'Usapkan lembut.',
            'skin_type': 'Semua jenis kulit',
            'step_am': 1,
            'step_pm': 1,
          }
        ],
        'skin_profiles': <Map<String, dynamic>>[],
        'local_products': <Map<String, dynamic>>[
          {
            'id': 'local-somethinc-niacinamide-serum',
            'name': '5% Niacinamide + Moisture Sabi Beet Serum',
            'brand': 'Somethinc',
            'category': 'skincare',
            'product_type': 'serum',
            'description': 'Serum niacinamide brand lokal.',
            'image_url': 'https://example.com/somethinc.jpg',
            'price_idr': 89000,
            'key_ingredients': <String>['Niacinamide 5%'],
            'ingredient_ids': <String>['ing-niacinamide'],
            'suitable_skin_types': <String>['skin-oily'],
            'concerns': <String>['concern-dull'],
            'how_to_use': 'Oleskan setelah toner.',
            'source_url': 'https://example.com/somethinc',
          }
        ],
        'concerns': <Map<String, dynamic>>[
          {
            'id': 'concern-acne',
            'name': 'Jerawat',
            'recommended_ingredients': <String>['ing-salicylic-acid'],
            'avoid_ingredients': <String>[],
            'note': 'Fokus ke pembersih pori.',
          }
        ],
      };
      final content = GlowpediaContent.fromJson(json);
      expect(content.version, 4);
      expect(content.ingredients.length, 1);
      expect(content.makeupGuide.first.name, 'Foundation');
      expect(content.skincareGuide.first.stepAm, 1);
      expect(content.skinProfiles, isEmpty);
      expect(content.concerns.first.name, 'Jerawat');
      expect(content.localProducts.first.brand, 'Somethinc');
      expect(content.localProducts.first.displayPriceIdr, 'Rp89.000');
    });
    test('LocalProduct ter-parse lengkap dengan harga rupiah', () {
      const json = <String, dynamic>{
        'id': 'local-wardah-uv-shield-aqua-fresh',
        'name': 'UV Shield Aqua Fresh Essence SPF 50 PA++++',
        'brand': 'Wardah',
        'category': 'skincare',
        'product_type': 'sunscreen',
        'description': 'Sunscreen brand lokal halal.',
        'image_url': 'https://example.com/wardah.jpg',
        'price_idr': 58000,
        'key_ingredients': <String>['Bisabolol'],
        'ingredient_ids': <String>['ing-panthenol'],
        'suitable_skin_types': <String>['skin-sensitive'],
        'concerns': <String>['concern-dark-spots'],
        'how_to_use': 'Pakai di pagi hari.',
        'source_url': 'https://example.com/wardah',
      };
      final product = LocalProduct.fromJson(json);
      expect(product.brand, 'Wardah');
      expect(product.category, 'skincare');
      expect(product.displayPriceIdr, 'Rp58.000');
      expect(product.suitableSkinTypes, contains('skin-sensitive'));
    });
  });
}
