import 'package:flutter/material.dart';

import '../models/makeup_product.dart';
import '../widgets/product_hero.dart';
import '../widgets/product_image.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.product});

  final MakeupProduct product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ProductHero(
            productId: product.id,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ProductImage(url: product.imageLink, height: 240),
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
            '${product.brand} • ${product.productType}',
            style: const TextStyle(color: Color(0xFF555555)),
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
          const Text(
            'Deskripsi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B2B2B),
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
            const Text(
              'Shade',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2B2B2B),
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
                    color.colourName.isEmpty ? color.hexValue : color.colourName,
                  ),
                );
              }).toList(),
            ),
          ],
          if (product.tagList.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            const Text(
              'Tag',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2B2B2B),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: product.tagList
                  .map((tag) => Chip(label: Text(tag)))
                  .toList(),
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