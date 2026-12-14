// Mengambil produk makeup dari Makeup API.
// Kalau server bermasalah, error-nya dilempar ke halaman untuk ditampilkan.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/makeup_product.dart';

class MakeupApiService {
  MakeupApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String baseUrl =
      'https://makeup-api.herokuapp.com/api/v1/products.json';

  static const Set<String> _brandsWithWorkingImages = {
    'maybelline',
    'covergirl',
    'revlon',
    "l'oreal",
    'physicians formula',
    'e.l.f.',
    'cargo cosmetics',
    'almay',
    'milani',
    'wet n wild',
    'pacifica',
  };

  Future<List<MakeupProduct>> fetchProducts({
    String? brand,
    String? productType,
  }) async {
    final query = <String, String>{};
    if (brand != null && brand.isNotEmpty) query['brand'] = brand;
    if (productType != null && productType.isNotEmpty) {
      query['product_type'] = productType;
    }
    final uri = Uri.parse(
      baseUrl,
    ).replace(queryParameters: query.isEmpty ? null : query);
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 20));
    // Cek dulu jawaban servernya berhasil atau tidak.
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat produk (HTTP ${response.statusCode})',
      );
    }
    final data = jsonDecode(response.body);
    if (data is! List) {
      throw Exception('Format data produk tidak dikenali');
    }
    final products = data
        .whereType<Map<String, dynamic>>()
        .map(MakeupProduct.fromJson)
        .toList();
    return products
        .where((p) => _brandsWithWorkingImages.contains(p.brand.toLowerCase()))
        .toList();
  }
}