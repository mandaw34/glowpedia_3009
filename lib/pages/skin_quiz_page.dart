// Halaman Skin Quiz: pilih tipe kulit dan masalah kulit,
// lalu hasilnya berupa rekomendasi ingredient dan produk lokal.

import 'package:flutter/material.dart';

import '../data/skin_quiz.dart';
import '../models/content_models.dart';
import '../services/content_service.dart';
import 'local_product_detail_page.dart';

/// Pilih tipe kulit dan permasalahan, lalu tampilkan rekomendasi ingredient, urutan pemakaian, dan produk lokal cocok.
///
/// data profil, concern, ingredient, dan produk semuanya dari JSON kurasi yang sama dengan halaman lain, jadi tidak ada data baru.
class SkinQuizPage extends StatefulWidget {
  SkinQuizPage({super.key, ContentService? contentService})
      : contentService = contentService ?? ContentService();

  final ContentService contentService;

  @override
  State<SkinQuizPage> createState() => _SkinQuizPageState();
}

class _SkinQuizPageState extends State<SkinQuizPage> {
  late final Future<GlowpediaContent> _contentFuture;
  SkinProfile? _profile;
  Concern? _concern;

  @override
  void initState() {
    super.initState();
    _contentFuture = widget.contentService.fetchContent();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skin Quiz')),
      body: FutureBuilder<GlowpediaContent>(
        future: _contentFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Gagal memuat data quiz. Periksa koneksi lalu coba lagi.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return _buildQuiz(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildQuiz(GlowpediaContent content) {
    final profile = _profile;
    final concern = _concern;
    final result = (profile != null && concern != null)
        ? buildSkinQuizResult(content, profile: profile, concern: concern)
        : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        const Text(
          '1. Tipe kulitmu yang mana?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final item in content.skinProfiles)
              ChoiceChip(
                label: Text(item.name),
                selected: profile?.id == item.id,
                onSelected: (_) => setState(() => _profile = item),
              ),
          ],
        ),
        if (profile != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(profile.description),
          for (final trait in profile.characteristics)
            Text('• $trait'),
        ],
        const SizedBox(height: 20),
        const Text(
          '2. Permasalahan kulit utamamu?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final item in content.concerns)
              ChoiceChip(
                label: Text(item.name),
                selected: concern?.id == item.id,
                onSelected: (_) => setState(() => _concern = item),
              ),
          ],
        ),
        if (result == null) ...<Widget>[
          const SizedBox(height: 24),
          const Text(
            'Pilih tipe kulit dan permasalahan di atas untuk melihat '
            'rekomendasinya.',
          ),
        ] else ...<Widget>[
          const SizedBox(height: 24),
          Text(
            'Rekomendasi untuk kulit ${result.profile.name.toLowerCase()} '
            'dengan ${result.concern.name.toLowerCase()}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(result.concern.note),
          const SizedBox(height: 16),
          const Text(
            'Ingredient yang dicari',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final ingredient in result.ingredients)
                Chip(label: Text(ingredient.name)),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Fokus perawatan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          for (final focus in result.profile.skincareFocus)
            Text('• $focus'),
          const SizedBox(height: 16),
          const Text(
            'Urutan pemakaian (pagi)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          for (final step in result.careOrder)
            Text('${step.stepAm}. ${step.name} — ${step.function}'),
          const SizedBox(height: 16),
          const Text(
            'Produk lokal yang cocok',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          if (result.products.isEmpty)
            const Text('Belum ada produk lokal yang cocok untuk pilihan ini.')
          else
            for (var i = 0; i < result.products.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(result.products[i].name),
                subtitle: Text(
                  '${result.products[i].brand} • '
                  '${result.products[i].productType} • '
                  '${result.products[i].displayPriceIdr}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => LocalProductDetailPage(
                        product: result.products[i],
                        heroId: 900000 + i,
                      ),
                    ),
                  );
                },
              ),
          const SizedBox(height: 8),
          Text(result.profile.makeupTips),
        ],
      ],
    );
  }
}
