// Product Reference: gabungan produk makeup dari API dan skincare lokal.
// Ada pencarian, filter kategori dan brand, plus tampilan list/grid.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/content_models.dart';
import '../models/makeup_product.dart';
import '../providers/settings_provider.dart';
import '../services/content_service.dart';
import '../services/makeup_api_service.dart';
import '../widgets/product_hero.dart';
import '../widgets/product_image.dart';
import 'local_product_detail_page.dart';
import 'product_detail_page.dart';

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
  final TextEditingController _searchController = TextEditingController();
  bool _searching = false;
  String _query = '';
  // Filter jenis: 'semua', 'makeup', atau 'skincare'.
  String _category = 'semua';
  // Filter brand; null berarti semua brand.
  String? _brand;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _future = _loadProducts();
  }

  Future<List<_ProductItem>> _loadProducts() async {
    // Data makeup dan skincare lokal diambil bersamaan biar tidak lama.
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
    final isGridView = context.watch<SettingsProvider>().isGridView;

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Cari nama produk atau brand...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _query = value.trim().toLowerCase();
                  });
                },
              )
            : const Text('Product Reference'),
        actions: <Widget>[
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            tooltip: _searching ? 'Tutup pencarian' : 'Cari produk',
            onPressed: () {
              setState(() {
                _searching = !_searching;
                if (!_searching) {
                  _searchController.clear();
                  _query = '';
                }
              });
            },
          ),
          IconButton(
            icon: Icon(isGridView ? Icons.view_list : Icons.grid_view),
            tooltip: isGridView ? 'Tampilan list' : 'Tampilan grid',
            onPressed: () => context.read<SettingsProvider>().toggleGridView(),
          ),
        ],
      ),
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
          final allProducts = snapshot.data!;
          if (allProducts.isEmpty) {
            return const Center(child: Text('Belum ada produk.'));
          }
          // daftar brand untuk dropdown mengikuti filter jenis yang aktif.
          final brands = <String>{
            for (final item in allProducts)
              if ((_category == 'semua' || item.category == _category) &&
                  item.brand.isNotEmpty)
                item.brand,
          }.toList()
            ..sort(
              (a, b) => a.toLowerCase().compareTo(b.toLowerCase()),
            );
          final products = allProducts.where((item) {
            final matchesQuery = _query.isEmpty ||
                item.name.toLowerCase().contains(_query) ||
                item.subtitle.toLowerCase().contains(_query);
            final matchesCategory =
                _category == 'semua' || item.category == _category;
            final matchesBrand = _brand == null || item.brand == _brand;
            return matchesQuery && matchesCategory && matchesBrand;
          }).toList();
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        ChoiceChip(
                          label: const Text('Semua'),
                          selected: _category == 'semua',
                          onSelected: (_) => setState(() {
                            _category = 'semua';
                            _brand = null;
                          }),
                        ),
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: const Text('Makeup'),
                          selected: _category == 'makeup',
                          onSelected: (_) => setState(() {
                            _category = 'makeup';
                            _brand = null;
                          }),
                        ),
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: const Text('Skincare'),
                          selected: _category == 'skincare',
                          onSelected: (_) => setState(() {
                            _category = 'skincare';
                            _brand = null;
                          }),
                        ),
                      ],
                    ),
                    DropdownButton<String?>(
                      isExpanded: true,
                      value: _brand,
                      hint: const Text('Brand'),
                      underline: const SizedBox.shrink(),
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Semua brand'),
                        ),
                        for (final brand in brands)
                          DropdownMenuItem<String?>(
                            value: brand,
                            child: Text(brand),
                          ),
                      ],
                      onChanged: (value) => setState(() {
                        _brand = value;
                      }),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: products.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Text(
                                'Tidak ada produk yang cocok dengan '
                                'pencarian dan filter ini.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => setState(() {
                                  _category = 'semua';
                                  _brand = null;
                                  _query = '';
                                  _searchController.clear();
                                }),
                                child: const Text('Reset filter'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: isGridView
                            // Tampilan grid dua kolom untuk Product Reference.
                            ? GridView.builder(
                                padding: const EdgeInsets.all(12),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.72,
                                ),
                                itemCount: products.length,
                                itemBuilder: (context, index) {
                                  final item = products[index];
                                  return Card(
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () => item.openDetail(context),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Expanded(
                                            child: ProductHero(
                                              productId: item.heroId,
                                              child: SizedBox.expand(
                                                child: ProductImage(
                                                  url: item.imageUrl,
                                                  cacheWidth: 400,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(10),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  item.name,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  item.subtitle,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  item.priceLabel,
                                                  style: const TextStyle(
                                                    color: Color(0xFFE87AA8),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            // Tampilan daftar biasa, dipakai kalau mode list dipilih.
                            : ListView.builder(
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
                                    title: Text(item.name),
                                    subtitle: Text(item.subtitle),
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
                      ),
              ),
            ],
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
    required this.brand,
    required this.category,
    required this.subtitle,
    required this.priceLabel,
    required this.imageUrl,
    required this.openDetail,
  });

  factory _ProductItem.makeup(MakeupProduct product) {
    return _ProductItem(
      heroId: product.id,
      name: product.name,
      brand: product.brand,
      category: 'makeup',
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
      brand: product.brand,
      category: 'skincare',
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
  final String brand;

  /// 'makeup' dari Makeup API atau 'skincare' dari produk lokal.
  final String category;
  final String subtitle;
  final String priceLabel;
  final String imageUrl;
  final void Function(BuildContext context) openDetail;
}
