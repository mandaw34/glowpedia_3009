// Beranda Glowpedia: logo, menu utama, favorit, dan pengaturan.
// Dari sini pengguna memilih mau belajar bagian yang mana.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/content_service.dart';
import '../providers/favorites_provider.dart';
import '../services/makeup_api_service.dart';
import 'content_list_page.dart';
import 'favorites_page.dart';
import 'product_list_page.dart';
import 'settings_page.dart';
import 'skin_quiz_page.dart';

class HomePage extends StatelessWidget {
  HomePage({
    super.key,
    MakeupApiService? apiService,
    ContentService? contentService,
  })  : apiService = apiService ?? MakeupApiService(),
        contentService = contentService ?? ContentService();

  final MakeupApiService apiService;
  final ContentService contentService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Glowpedia 3009'),
        actions: <Widget>[
          IconButton(
            // context.watch: badge berubah sendiri saat favorit
            // ditambah atau dihapus dari halaman detail.
            icon: Badge(
              isLabelVisible: context.watch<FavoritesProvider>().count > 0,
              label: Text('${context.watch<FavoritesProvider>().count}'),
              child: const Icon(Icons.favorite),
            ),
            tooltip: 'Favorit',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const FavoritesPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Pengaturan',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const SettingsPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[
                  Color(0xFFFFFFFF),
                  Color(0xFFF9C5D5),
                  Color(0xFFF7A8C4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF7A8C4)),
            ),
            child: Column(
              children: <Widget>[
                // Logo muncul halus sekali saat beranda dibuka
                // (fade-in + naik sedikit), tidak berulang.
                // Logo muncul pelan-pelan waktu beranda pertama dibuka.
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, (1 - value) * 12),
                        child: child,
                      ),
                    );
                  },
                  child: Image.asset(
                    'assets/images/glowpedia_logo.png',
                    width: 76,
                    height: 76,
                    semanticLabel: 'Logo Glowpedia',
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your Makeup & Skincare Companion',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A2C3A),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Panduan makeup, skincare, ingredients, dan referensi produk.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF6D4C5E)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            icon: Icons.face,
            title: 'Makeup Guide',
            subtitle: 'Jenis makeup, fungsi, finish, dan shade.',
            onTap: () => _openContent(context, ContentSection.makeupGuide),
          ),
          _SectionCard(
            icon: Icons.spa,
            title: 'Skincare Guide',
            subtitle: 'Jenis skincare dan urutan pemakaian.',
            onTap: () => _openContent(context, ContentSection.skincareGuide),
          ),
          _SectionCard(
            icon: Icons.science,
            title: 'Ingredient Library',
            subtitle: 'Niacinamide, Retinol, Hyaluronic Acid, dan lainnya.',
            onTap: () => _openContent(context, ContentSection.ingredients),
          ),
          _SectionCard(
            icon: Icons.quiz,
            title: 'Skin Quiz',
            subtitle: 'Pilih tipe kulit dan permasalahan, dapat rekomendasi.',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => SkinQuizPage(
                    contentService: contentService,
                  ),
                ),
              );
            },
          ),
          _SectionCard(
            icon: Icons.shopping_bag,
            title: 'Product Reference',
            subtitle: 'Produk makeup dan skincare brand lokal Indonesia.',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => ProductListPage(
                    apiService: apiService,
                    contentService: contentService,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openContent(BuildContext context, ContentSection section) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ContentListPage(
          contentService: contentService,
          section: section,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFF9C5D5),
          child: Icon(icon,
              size: 24, color: const Color(0xFF4A2C3A)),
        ),
        title: Text(
          title,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        subtitle: Text(
          subtitle,
          style:
              TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        onTap: onTap,
      ),
    );
  }
}
