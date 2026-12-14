// Model produk makeup dari Makeup API.
// Di sini juga harga dolar diubah jadi tampilan rupiah.

class ProductColor {
  const ProductColor({
    required this.hexValue,
    required this.colourName,
  });

  factory ProductColor.fromJson(Map<String, dynamic> json) {
    return ProductColor(
      hexValue: (json['hex_value'] as String?) ?? '',
      colourName: ((json['colour_name'] as String?) ?? '').trim(),
    );
  }

  final String hexValue;
  final String colourName;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'hex_value': hexValue,
        'colour_name': colourName,
      };
}

class MakeupProduct {
  const MakeupProduct({
    required this.id,
    required this.brand,
    required this.name,
    required this.priceRaw,
    required this.price,
    this.priceSign,
    this.currency,
    required this.imageLink,
    required this.productLink,
    required this.websiteLink,
    required this.description,
    this.rating,
    required this.category,
    required this.productType,
    required this.tagList,
    required this.productColors,
  });

  // Ubah satu item JSON dari API jadi objek produk.
  factory MakeupProduct.fromJson(Map<String, dynamic> json) {
    return MakeupProduct(
      id: _asInt(json['id']),
      brand: (json['brand'] as String?) ?? '',
      name: ((json['name'] as String?) ?? '').trim(),
      priceRaw: _asString(json['price']),
      price: _asDouble(json['price']),
      priceSign: json['price_sign'] as String?,
      currency: json['currency'] as String?,
      imageLink: (json['image_link'] as String?) ?? '',
      productLink: (json['product_link'] as String?) ?? '',
      websiteLink: (json['website_link'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      rating: _asDouble(json['rating']),
      category: (json['category'] as String?) ?? '',
      productType: (json['product_type'] as String?) ?? '',
      tagList: _asStringList(json['tag_list']),
      productColors: _asColorList(json['product_colors']),
    );
  }

  final int id;
  final String brand;
  final String name;
  final String priceRaw;
  final double? price;
  final String? priceSign;
  final String? currency;
  final String imageLink;
  final String productLink;
  final String websiteLink;
  final String description;
  final double? rating;
  final String category;
  final String productType;
  final List<String> tagList;
  final List<ProductColor> productColors;

  static const double usdToIdr = 16500;

  String get displayPrice {
    if (price == null || price == 0) return '-';
    final rupiah = (price! * usdToIdr).round();
    final digits = rupiah.toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return 'Rp$buf';
  }

  String get displayPriceIdr => displayPrice;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'brand': brand,
        'name': name,
        'price': priceRaw,
        'price_sign': priceSign,
        'currency': currency,
        'image_link': imageLink,
        'product_link': productLink,
        'website_link': websiteLink,
        'description': description,
        'rating': rating,
        'category': category,
        'product_type': productType,
        'tag_list': tagList,
        'product_colors': productColors.map((c) => c.toJson()).toList(),
      };
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

String _asString(Object? value) {
  if (value == null) return '';
  return value.toString();
}

double? _asDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

List<String> _asStringList(Object? value) {
  if (value is! List) return const <String>[];
  return value.map((e) => e.toString()).toList();
}

List<ProductColor> _asColorList(Object? value) {
  if (value is! List) return const <ProductColor>[];
  return value
      .whereType<Map<String, dynamic>>()
      .map(ProductColor.fromJson)
      .toList();
}