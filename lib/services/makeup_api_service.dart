import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/makeup_product.dart';

// service untuk ambil produk dari makeup api
class MakeupApiService {
  MakeupApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String baseUrl =
      'https://makeup-api.herokuapp.com/api/v1/products.json';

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
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat produk (HTTP ${response.statusCode})',
      );
    }
    final data = jsonDecode(response.body);
    if (data is! List) {
      throw Exception('Format data produk tidak dikenali');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(MakeupProduct.fromJson)
        .toList();
  }
}