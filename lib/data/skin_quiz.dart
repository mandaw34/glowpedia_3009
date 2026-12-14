// Logika hitung rekomendasi Skin Quiz dipisah di sini,
// biar halaman kuis fokus menampilkan pilihan dan hasil saja.

import '../models/content_models.dart';

// Hasil akhir kuis: ingredient, urutan pakai, tips, dan produk.
class SkinQuizResult {
  const SkinQuizResult({
    required this.profile,
    required this.concern,
    required this.ingredients,
    required this.careOrder,
    required this.products,
  });

  final SkinProfile profile;
  final Concern concern;

  /// ingredient yang direkomendasikan profil + concern, dikurangi ingredient yang harus dihindari salah satunya.
  final List<Ingredient> ingredients;

  /// urutan pemakaian skincare pagi hari, dari langkah terkecil.
  final List<SkincareGuide> careOrder;

  /// produk lokal paling cocok, maksimal 6, skor tertinggi dulu.
  final List<LocalProduct> products;
}

/// skor kecocokan satu produk lokal dengan pilihan quiz.
/// +2 klo tipe kulit cocok, +2 klo permasalahan cocok, +1 untuk ingredient produk yang termasuk rekomendasi hasil quiz.
int skinQuizProductScore(
  LocalProduct product, {
  required SkinProfile profile,
  required Concern concern,
  required Set<String> recommendedIngredientIds,
}) {
  var score = 0;
  if (product.suitableSkinTypes.contains(profile.id)) score += 2;
  if (product.concerns.contains(concern.id)) score += 2;
  score += product.ingredientIds
      .where(recommendedIngredientIds.contains)
      .length;
  return score;
}

/// susun hasil quiz dari konten Glowpedia yang sudah dimuat.
SkinQuizResult buildSkinQuizResult(
  GlowpediaContent content, {
  required SkinProfile profile,
  required Concern concern,
}) {
  final avoid = <String>{
    ...profile.avoidIngredients,
    ...concern.avoidIngredients,
  };
  final recommendedIds = <String>[
    ...profile.recommendedIngredients,
    ...concern.recommendedIngredients,
  ].where((id) => !avoid.contains(id)).toSet();

  final byId = <String, Ingredient>{
    for (final ingredient in content.ingredients) ingredient.id: ingredient,
  };
  final ingredients = recommendedIds
      .map((id) => byId[id])
      .whereType<Ingredient>()
      .toList();

  final careOrder = content.skincareGuide
      .where((guide) => guide.stepAm != null)
      .toList()
    ..sort((a, b) => a.stepAm!.compareTo(b.stepAm!));

  final scored = content.localProducts
      .map(
        (product) => (
          product: product,
          score: skinQuizProductScore(
            product,
            profile: profile,
            concern: concern,
            recommendedIngredientIds: recommendedIds,
          ),
        ),
      )
      .where((entry) => entry.score > 0)
      .toList()
    ..sort((a, b) => b.score.compareTo(a.score));

  return SkinQuizResult(
    profile: profile,
    concern: concern,
    ingredients: ingredients,
    careOrder: careOrder,
    products: scored.take(6).map((entry) => entry.product).toList(),
  );
}
