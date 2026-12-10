import 'package:flutter/material.dart';

import '../models/content_models.dart';
import '../models/makeup_product.dart';
import '../services/content_service.dart';
import '../services/makeup_api_service.dart';
import '../widgets/product_hero.dart';
import '../widgets/product_image.dart';
import 'local_product_detail_page.dart';
import 'product_detail_page.dart';

/// Product Reference: produk makeup dari Makeup API digabung dengan
/// produk skincare brand lokal dari JSON kurasi Glowpedia.
class ProductListPage extends StatefulWidget {
  const ProductListPage({
    super.key,
    required this.apiService,
    required this.contentService,
  });

  final MakeupApiService apiService;
  final ContentService contentService;

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<_ProductItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadProducts();
  }

  Future<List<_ProductItem>> _loadProducts() async {
    final results = await Future.wait<Object>(<Future<Object>>[
      widget.apiService.fetchProducts(),
      widget.contentService.fetchContent(),
    ]);
    final makeupProducts = results[0] as List<MakeupProduct>;
    final content = results[1] as GlowpediaContent;

    return <_ProductItem>[
      for (var i = 0; i < content.localProducts.length; i++)
        _ProductItem.local(content.localProducts[i], heroId: 900000 + i),
      for (final product in makeupProducts) _ProductItem.makeup(product),
    ];
  }

  void _reload() {
    setState(() {
      _future = _loadProducts();
    });
  }

  Future<void> _refresh() async {
    _reload();
    try {
      await _future;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Reference')),
      body: FutureBuilder<List<_ProductItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFF7A8C4),
              ),
            );
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text(
                        'Gagal memuat produk. Periksa koneksi internet.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _reload,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }
          final products = snapshot.data!;
          if (products.isEmpty) {
            return const Center(child: Text('Belum ada produk.'));
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final item = products[index];
                return ListTile(
                  leading: ProductHero(
                    productId: item.heroId,
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: ProductImage(
                        url: item.imageUrl,
                        cacheWidth: 168,
                      ),
                    ),
                  ),
                  title: Text(
                    item.name,
                    style: const TextStyle(color: Color(0xFF2B2B2B)),
                  ),
                  subtitle: Text(
                    item.subtitle,
                    style: const TextStyle(color: Color(0xFF555555)),
                  ),
                  trailing: Text(
                    item.priceLabel,
                    style: const TextStyle(
                      color: Color(0xFFE87AA8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () => item.openDetail(context),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Satu baris Product Reference, dari Makeup API atau produk lokal.
class _ProductItem {
  const _ProductItem({
    required this.heroId,
    required this.name,
    required this.subtitle,
    required this.priceLabel,
    required this.imageUrl,
    required this.openDetail,
  });

  factory _ProductItem.makeup(MakeupProduct product) {
    return _ProductItem(
      heroId: product.id,
      name: product.name,
      subtitle: '${product.brand} • ${product.productType} • makeup',
      priceLabel: product.displayPriceIdr,
      imageUrl: product.imageLink,
      openDetail: (context) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => ProductDetailPage(product: product),
          ),
        );
      },
    );
  }

  factory _ProductItem.local(LocalProduct product, {required int heroId}) {
    return _ProductItem(
      heroId: heroId,
      name: product.name,
      subtitle: '${product.brand} • ${product.productType} • skincare lokal',
      priceLabel: product.displayPriceIdr,
      imageUrl: product.imageUrl,
      openDetail: (context) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => LocalProductDetailPage(
              product: product,
              heroId: heroId,
            ),
          ),
        );
      },
    );
  }

  final int heroId;
  final String name;
  final String subtitle;
  final String priceLabel;
  final String imageUrl;
  final void Function(BuildContext context) openDetail;
}
