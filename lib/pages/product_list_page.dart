import 'package:flutter/material.dart';

import '../models/makeup_product.dart';
import '../services/makeup_api_service.dart';
import '../widgets/product_hero.dart';
import '../widgets/product_image.dart';
import 'product_detail_page.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key, required this.apiService});

  final MakeupApiService apiService;

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<MakeupProduct>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.apiService.fetchProducts();
  }

  void _reload() {
    setState(() {
      _future = widget.apiService.fetchProducts();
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
      body: FutureBuilder<List<MakeupProduct>>(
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
                    const Text('Gagal memuat produk. Periksa koneksi internet.'),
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
                final product = products[index];
                return ListTile(
                  leading: ProductHero(
                    productId: product.id,
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: ProductImage(
                        url: product.imageLink,
                        cacheWidth: 168,
                      ),
                    ),
                  ),
                  title: Text(
                    product.name,
                    style: const TextStyle(color: Color(0xFF2B2B2B)),
                  ),
                  subtitle: Text(
                    '${product.brand} • ${product.productType}',
                    style: const TextStyle(color: Color(0xFF555555)),
                  ),
                  trailing: Text(
                    product.displayPriceIdr,
                    style: const TextStyle(
                      color: Color(0xFFE87AA8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            ProductDetailPage(product: product),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}