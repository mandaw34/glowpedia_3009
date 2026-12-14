// Mengambil JSON kurasi Glowpedia dari GitHub.
// Isinya panduan, ingredient, dan katalog skincare lokal.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/content_models.dart';

// service u/ ambil json kurasi glowpedia dari github
class ContentService {
  ContentService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String contentUrl =
      'https://raw.githubusercontent.com/mandaw34/glowpedia_3009/main/glowpedia_content.json';

  Future<GlowpediaContent> fetchContent() async {
    final response = await _client
        .get(Uri.parse(contentUrl))
        .timeout(const Duration(seconds: 20));
    // Cek dulu jawaban servernya berhasil atau tidak.
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat konten Glowpedia (HTTP ${response.statusCode})',
      );
    }
    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw Exception('Format konten Glowpedia tidak dikenali');
    }
    return GlowpediaContent.fromJson(data);
  }
}