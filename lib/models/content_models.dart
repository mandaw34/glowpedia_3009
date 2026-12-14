// Model untuk data panduan, ingredient, dan produk skincare lokal.
// fromJson mengubah data JSON dari GitHub jadi objek Dart.

class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.inciName,
    required this.function,
    required this.benefits,
    required this.suitableFor,
    required this.avoidWith,
    required this.concentration,
    required this.usageNote,
    required this.caution,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      inciName: (json['inci_name'] as String?) ?? '',
      function: (json['function'] as String?) ?? '',
      benefits: _asStringList(json['benefits']),
      suitableFor: _asStringList(json['suitable_for']),
      avoidWith: _asStringList(json['avoid_with']),
      concentration: (json['concentration'] as String?) ?? '',
      usageNote: (json['usage_note'] as String?) ?? '',
      caution: (json['caution'] as String?) ?? '',
    );
  }

  final String id;
  final String name;
  final String inciName;
  final String function;
  final List<String> benefits;
  final List<String> suitableFor;
  final List<String> avoidWith;
  final String concentration;
  final String usageNote;
  final String caution;
}

class MakeupGuide {
  const MakeupGuide({
    required this.id,
    required this.name,
    required this.category,
    required this.function,
    required this.finish,
    required this.coverage,
    required this.howTo,
    required this.shadeTip,
  });

  factory MakeupGuide.fromJson(Map<String, dynamic> json) {
    return MakeupGuide(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      function: (json['function'] as String?) ?? '',
      finish: (json['finish'] as String?) ?? '',
      coverage: (json['coverage'] as String?) ?? '',
      howTo: (json['how_to'] as String?) ?? '',
      shadeTip: (json['shade_tip'] as String?) ?? '',
    );
  }

  final String id;
  final String name;
  final String category;
  final String function;
  final String finish;
  final String coverage;
  final String howTo;
  final String shadeTip;
}

class SkincareGuide {
  const SkincareGuide({
    required this.id,
    required this.name,
    required this.function,
    required this.howTo,
    required this.skinType,
    this.stepAm,
    this.stepPm,
  });

  factory SkincareGuide.fromJson(Map<String, dynamic> json) {
    return SkincareGuide(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      function: (json['function'] as String?) ?? '',
      howTo: (json['how_to'] as String?) ?? '',
      skinType: (json['skin_type'] as String?) ?? '',
      stepAm: _asNullableInt(json['step_am']),
      stepPm: _asNullableInt(json['step_pm']),
    );
  }

  final String id;
  final String name;
  final String function;
  final String howTo;
  final String skinType;

  final int? stepAm;

  final int? stepPm;
}

class SkinProfile {
  const SkinProfile({
    required this.id,
    required this.name,
    required this.description,
    required this.characteristics,
    required this.recommendedIngredients,
    required this.avoidIngredients,
    required this.skincareFocus,
    required this.makeupTips,
    required this.recommendedProductTypes,
    required this.recommendedBrands,
    required this.brandNote,
  });

  factory SkinProfile.fromJson(Map<String, dynamic> json) {
    return SkinProfile(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      characteristics: _asStringList(json['characteristics']),
      recommendedIngredients: _asStringList(json['recommended_ingredients']),
      avoidIngredients: _asStringList(json['avoid_ingredients']),
      skincareFocus: _asStringList(json['skincare_focus']),
      makeupTips: (json['makeup_tips'] as String?) ?? '',
      recommendedProductTypes: _asStringList(json['recommended_product_types']),
      recommendedBrands: _asStringList(json['recommended_brands']),
      brandNote: (json['brand_note'] as String?) ?? '',
    );
  }

  final String id;
  final String name;
  final String description;
  final List<String> characteristics;
  final List<String> recommendedIngredients;
  final List<String> avoidIngredients;
  final List<String> skincareFocus;
  final String makeupTips;
  final List<String> recommendedProductTypes;
  final List<String> recommendedBrands;
  final String brandNote;
}

class Concern {
  const Concern({
    required this.id,
    required this.name,
    required this.recommendedIngredients,
    required this.avoidIngredients,
    required this.note,
  });

  factory Concern.fromJson(Map<String, dynamic> json) {
    return Concern(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      recommendedIngredients: _asStringList(json['recommended_ingredients']),
      avoidIngredients: _asStringList(json['avoid_ingredients']),
      note: (json['note'] as String?) ?? '',
    );
  }

  final String id;
  final String name;
  final List<String> recommendedIngredients;
  final List<String> avoidIngredients;
  final String note;
}

/// Produk skincare brand lokal Indonesia dari JSON kurasi Glowpedia.
///
/// Makeup API tidak menyediakan produk skincare lokal, jadi data ini
/// dikurasi sendiri di `glowpedia_content.json` pada kunci `local_products`.
class LocalProduct {
  const LocalProduct({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.productType,
    required this.description,
    required this.imageUrl,
    required this.priceIdr,
    required this.keyIngredients,
    required this.ingredientIds,
    required this.suitableSkinTypes,
    required this.concerns,
    required this.howToUse,
    required this.sourceUrl,
  });

  factory LocalProduct.fromJson(Map<String, dynamic> json) {
    return LocalProduct(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      brand: (json['brand'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'skincare',
      productType: (json['product_type'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      imageUrl: (json['image_url'] as String?) ?? '',
      priceIdr: _asNullableInt(json['price_idr']) ?? 0,
      keyIngredients: _asStringList(json['key_ingredients']),
      ingredientIds: _asStringList(json['ingredient_ids']),
      suitableSkinTypes: _asStringList(json['suitable_skin_types']),
      concerns: _asStringList(json['concerns']),
      howToUse: (json['how_to_use'] as String?) ?? '',
      sourceUrl: (json['source_url'] as String?) ?? '',
    );
  }

  final String id;
  final String name;
  final String brand;

  /// Selalu `skincare` untuk produk lokal; dipakai filter jenis produk.
  final String category;
  final String productType;
  final String description;
  final String imageUrl;

  /// Harga referensi dalam rupiah, dapat berubah di toko.
  final int priceIdr;
  final List<String> keyIngredients;

  /// Id ingredient di Ingredient Library, misalnya `ing-niacinamide`.
  final List<String> ingredientIds;

  /// Id profil kulit, misalnya `skin-oily`. Dipakai skin quiz.
  final List<String> suitableSkinTypes;

  /// Id permasalahan kulit, misalnya `concern-acne`. Dipakai skin quiz.
  final List<String> concerns;
  final String howToUse;
  final String sourceUrl;

  String get displayPriceIdr {
    if (priceIdr <= 0) return '-';
    final digits = priceIdr.toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return 'Rp$buf';
  }
}

///  isi `glowpedia_content.json`
class GlowpediaContent {
  const GlowpediaContent({
    required this.ingredients,
    required this.makeupGuide,
    required this.skincareGuide,
    required this.skinProfiles,
    required this.concerns,
    required this.localProducts,
    required this.version,
    required this.updated,
  });

  factory GlowpediaContent.fromJson(Map<String, dynamic> json) {
    return GlowpediaContent(
      ingredients: _asList(json['ingredients'], Ingredient.fromJson),
      makeupGuide: _asList(json['makeup_guide'], MakeupGuide.fromJson),
      skincareGuide: _asList(json['skincare_guide'], SkincareGuide.fromJson),
      skinProfiles: _asList(json['skin_profiles'], SkinProfile.fromJson),
      concerns: _asList(json['concerns'], Concern.fromJson),
      localProducts: _asList(json['local_products'], LocalProduct.fromJson),
      version: _asNullableInt(json['version']) ?? 0,
      updated: (json['updated'] as String?) ?? '',
    );
  }

  final List<Ingredient> ingredients;
  final List<MakeupGuide> makeupGuide;
  final List<SkincareGuide> skincareGuide;
  final List<SkinProfile> skinProfiles;
  final List<Concern> concerns;
  final List<LocalProduct> localProducts;
  final int version;
  final String updated;
}

List<String> _asStringList(Object? value) {
  if (value is! List) return const <String>[];
  return value.map((e) => e.toString()).toList();
}

int? _asNullableInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

List<T> _asList<T>(
  Object? value,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (value is! List) return <T>[];
  return value.whereType<Map<String, dynamic>>().map(fromJson).toList();
}
