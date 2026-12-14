// Detail produk makeup dari API, termasuk harga, rating, shade, dan tag.
// Gambarnya nyambung dari daftar pakai animasi Hero.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/favorite_item.dart';
import '../models/makeup_product.dart';
import '../providers/favorites_provider.dart';
import '../widgets/product_hero.dart';
import '../widgets/product_image.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.product});

  final MakeupProduct product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: <Widget>[
          IconButton(
            icon: Icon(
              context.watch<FavoritesProvider>().isFavorite(
                        'product:${product.id}',
                      )
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: const Color(0xFFE87AA8),
            ),
            tooltip: 'Favorit',
            onPressed: () {
              final added = context.read<FavoritesProvider>().toggle(
                    FavoriteItem(
                      id: 'product:${product.id}',
                      kind: 'product',
                      title: product.name,
                      subtitle: '${product.brand} • ${product.productType}',
                      imageUrl: product.imageLink,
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
            productId: product.id,
            child: DoubleTapFavoriteImage(
              onDoubleTap: () => context.read<FavoritesProvider>().toggle(
                    FavoriteItem(
                      id: 'product:${product.id}',
                      kind: 'product',
                      title: product.name,
                      subtitle: '${product.brand} • ${product.productType}',
                      imageUrl: product.imageLink,
                    ),
                  ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ProductImage(url: product.imageLink, height: 240),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${product.brand} • ${product.productType}',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                product.displayPriceIdr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE87AA8),
                ),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.star, color: Colors.amber, size: 20),
              const SizedBox(width: 4),
              Text(
                product.rating == null
                    ? 'Belum ada rating'
                    : product.rating!.toStringAsFixed(1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Deskripsi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            product.description.isEmpty
                ? 'Tidak ada deskripsi untuk produk ini.'
                : product.description,
          ),
          if (product.productColors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              'Shade',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: product.productColors.map((color) {
                final parsed = _colorFromHex(color.hexValue);
                return Chip(
                  avatar: parsed == null
                      ? null
                      : CircleAvatar(backgroundColor: parsed, radius: 10),
                  label: Text(
                    color.colourName.isEmpty
                        ? color.hexValue
                        : color.colourName,
                  ),
                );
              }).toList(),
            ),
          ],
          if (product.tagList.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              'Tag',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children:
                  product.tagList.map((tag) => Chip(label: Text(tag))).toList(),
            ),
          ],
        ],
      ),
    );
  }

  static Color? _colorFromHex(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length != 6) return null;
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return null;
    return Color(0xFF000000 | value);
  }
}
