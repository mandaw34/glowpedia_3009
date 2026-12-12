import 'package:flutter_test/flutter_test.dart';

import 'package:glowpedia_3009/data/skin_quiz.dart';
import 'package:glowpedia_3009/models/content_models.dart';

Ingredient _ingredient(String id) => Ingredient(
      id: id,
      name: id,
      inciName: '',
      function: '',
      benefits: const <String>[],
      suitableFor: const <String>[],
      avoidWith: const <String>[],
      concentration: '',
      usageNote: '',
      caution: '',
    );

LocalProduct _product(
  String id, {
  List<String> skinTypes = const <String>[],
  List<String> concerns = const <String>[],
  List<String> ingredientIds = const <String>[],
}) =>
    LocalProduct(
      id: id,
      name: id,
      brand: 'Brand',
      category: 'skincare',
      productType: 'serum',
      description: '',
      imageUrl: '',
      priceIdr: 50000,
      keyIngredients: const <String>[],
      ingredientIds: ingredientIds,
      suitableSkinTypes: skinTypes,
      concerns: concerns,
      howToUse: '',
      sourceUrl: '',
    );

void main() {
  const profile = SkinProfile(
    id: 'skin-oily',
    name: 'Berminyak',
    description: '',
    characteristics: <String>[],
    recommendedIngredients: <String>['ing-niacinamide', 'ing-glycolic-acid'],
    avoidIngredients: <String>['ing-glycolic-acid'],
    skincareFocus: <String>[],
    makeupTips: '',
    recommendedProductTypes: <String>[],
    recommendedBrands: <String>[],
    brandNote: '',
  );
  const concern = Concern(
    id: 'concern-acne',
    name: 'Jerawat',
    recommendedIngredients: <String>['ing-salicylic-acid', 'ing-niacinamide'],
    avoidIngredients: <String>[],
    note: '',
  );

  GlowpediaContent content() => GlowpediaContent(
        ingredients: <Ingredient>[
          _ingredient('ing-niacinamide'),
          _ingredient('ing-salicylic-acid'),
          _ingredient('ing-glycolic-acid'),
        ],
        makeupGuide: const <MakeupGuide>[],
        skincareGuide: const <SkincareGuide>[
          SkincareGuide(
            id: 'sk-sunscreen',
            name: 'Sunscreen',
            function: '',
            howTo: '',
            skinType: '',
            stepAm: 4,
          ),
          SkincareGuide(
            id: 'sk-cleanser',
            name: 'Cleanser',
            function: '',
            howTo: '',
            skinType: '',
            stepAm: 1,
          ),
        ],
        skinProfiles: const <SkinProfile>[profile],
        concerns: const <Concern>[concern],
        localProducts: <LocalProduct>[
          _product('cocok-semua',
              skinTypes: <String>['skin-oily'],
              concerns: <String>['concern-acne'],
              ingredientIds: <String>['ing-niacinamide']),
          _product('cocok-kulit-saja', skinTypes: <String>['skin-oily']),
          _product('tidak-cocok'),
        ],
        version: 5,
        updated: '',
      );

  test('ingredient rekomendasi digabung tanpa duplikat dan tanpa avoid', () {
    final result =
        buildSkinQuizResult(content(), profile: profile, concern: concern);
    expect(
      result.ingredients.map((i) => i.id),
      <String>['ing-niacinamide', 'ing-salicylic-acid'],
    );
  });

  test('urutan pemakaian terurut dari langkah pagi terkecil', () {
    final result =
        buildSkinQuizResult(content(), profile: profile, concern: concern);
    expect(result.careOrder.map((g) => g.name), <String>['Cleanser', 'Sunscreen']);
  });

  test('produk terurut skor tertinggi dan yang tidak cocok dibuang', () {
    final result =
        buildSkinQuizResult(content(), profile: profile, concern: concern);
    expect(
      result.products.map((p) => p.id),
      <String>['cocok-semua', 'cocok-kulit-saja'],
    );
  });
}
