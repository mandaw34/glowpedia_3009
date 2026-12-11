import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/content_models.dart';
import '../models/favorite_item.dart';
import '../providers/favorites_provider.dart';
import '../widgets/product_hero.dart';
import '../widgets/product_image.dart';

/// Detail produk skincare brand lokal dari JSON kurasi Glowpedia.
class LocalProductDetailPage extends StatelessWidget {
  const LocalProductDetailPage({
    super.key,
    required this.product,
    required this.heroId,
  });

  final LocalProduct product;

  final int heroId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: <Widget>[
          IconButton(
            icon: Icon(
              context.watch<FavoritesProvider>().isFavorite(
                        'local_product:${product.id}',
                      )
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: const Color(0xFFE87AA8),
            ),
            tooltip: 'Favorit',
            onPressed: () {
              final added = context.read<FavoritesProvider>().toggle(
                    FavoriteItem(
                      id: 'local_product:${product.id}',
                      kind: 'local_product',
                      title: product.name,
                      subtitle: '${product.brand} • ${product.productType}',
                      imageUrl: product.imageUrl,
                    ),
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    added ? 'Ditambahkan ke favorit' : 'Dihapus dari favorit',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ProductHero(
            productId: heroId,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ProductImage(url: product.imageUrl, height: 240),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B2B2B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${product.brand} • ${product.productType} • brand lokal Indonesia',
            style: const TextStyle(color: Color(0xFF555555)),
          ),
          const SizedBox(height: 8),
          Text(
            product.displayPriceIdr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE87AA8),
            ),
          ),
          const Text(
            'Harga referensi, dapat berubah.',
            style: TextStyle(color: Color(0xFF555555), fontSize: 12),
          ),
          const SizedBox(height: 16),
          const _SectionTitle('Deskripsi'),
          Text(product.description),
          if (product.keyIngredients.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            const _SectionTitle('Kandungan utama'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: product.keyIngredients
                  .map((ingredient) => Chip(label: Text(ingredient)))
                  .toList(),
            ),
          ],
          const SizedBox(height: 16),
          const _SectionTitle('Cara pakai'),
          Text(product.howToUse),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2B2B2B),
        ),
      ),
    );
  }
}
