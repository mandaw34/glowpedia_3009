// Halaman semua item favorit yang tersimpan.
// Bisa dihapus satu-satu pakai swipe atau dihapus semua sekaligus.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/product_image.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorit'),
        actions: <Widget>[
          if (!favorites.isEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Hapus semua favorit',
              onPressed: () async {
                final yakin = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Hapus semua favorit?'),
                    content: Text(
                      '${favorites.count} produk akan dihapus dari '
                      'daftar favorit.',
                    ),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Hapus semua'),
                      ),
                    ],
                  ),
                );
                if (yakin == true && context.mounted) {
                  context.read<FavoritesProvider>().clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Semua favorit dihapus'),
                    ),
                  );
                }
              },
            ),
        ],
      ),
      body: favorites.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.favorite_border, size: 56),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada favorit',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Ketuk ikon hati di halaman detail produk '
                      'untuk menyimpannya di sini.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.count,
              itemBuilder: (context, index) {
                final item = favorites.items[index];
                // Geser item ke samping untuk menghapus favorit.
                return Dismissible(
                  key: ValueKey<String>(item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade400,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    context.read<FavoritesProvider>().remove(item.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${item.title} dihapus dari favorit'),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      leading: item.imageUrl.isEmpty
                          ? const CircleAvatar(
                              backgroundColor: Color(0xFFF9C5D5),
                              child: Icon(Icons.favorite),
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 52,
                                height: 52,
                                child: ProductImage(url: item.imageUrl),
                              ),
                            ),
                      title: Text(item.title),
                      subtitle: Text('${item.kindLabel} • ${item.subtitle}'),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.favorite,
                          color: Color(0xFFE87AA8),
                        ),
                        tooltip: 'Hapus dari favorit',
                        onPressed: () =>
                            context.read<FavoritesProvider>().remove(item.id),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
