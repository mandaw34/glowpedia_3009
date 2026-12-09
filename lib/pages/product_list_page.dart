import 'package:flutter/material.dart';

import '../models/makeup_product.dart';
import '../services/makeup_api_service.dart';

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
                      onPressed: () {
                        setState(() {
                          _future = widget.apiService.fetchProducts();
                        });
                      },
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
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: Image.network(
                      product.imageLink,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                        color: const Color(0xFFF9C5D5),
                        child: const Icon(
                          Icons.image,
                          color: Color(0xFF2B2B2B),
                        ),
                      ),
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
              );
            },
          );
        },
      ),
    );
  }
}