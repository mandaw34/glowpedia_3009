// Halaman daftar untuk panduan dan Ingredient Library.
// Isinya diambil dari JSON kurasi, lalu item bisa dibuka ke detail.

import 'package:flutter/material.dart';

import '../models/content_models.dart';
import '../services/content_service.dart';

enum ContentSection { makeupGuide, skincareGuide, ingredients }

extension on ContentSection {
  String get title {
    switch (this) {
      case ContentSection.makeupGuide:
        return 'Makeup Guide';
      case ContentSection.skincareGuide:
        return 'Skincare Guide';
      case ContentSection.ingredients:
        return 'Ingredient Library';
    }
  }
}

class ContentListPage extends StatefulWidget {
  const ContentListPage({
    super.key,
    required this.contentService,
    required this.section,
  });

  final ContentService contentService;
  final ContentSection section;

  @override
  State<ContentListPage> createState() => _ContentListPageState();
}

class _ContentListPageState extends State<ContentListPage> {
  late Future<GlowpediaContent> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.contentService.fetchContent();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.section.title)),
      body: FutureBuilder<GlowpediaContent>(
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
                    Text('Gagal memuat ${widget.section.title}.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _future = widget.contentService.fetchContent();
                        });
                      },
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }
          final items = _items(snapshot.data!);
          if (items.isEmpty) {
            return const Center(child: Text('Belum ada data.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                child: ListTile(
                  title: Text(
                    item.$1,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface),
                  ),
                  subtitle: Text(
                    item.$2,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  List<(String, String)> _items(GlowpediaContent content) {
    switch (widget.section) {
      case ContentSection.makeupGuide:
        return content.makeupGuide
            .map((e) => (e.name, '${e.function} Finish: ${e.finish}.'))
            .toList();
      case ContentSection.skincareGuide:
        return content.skincareGuide.map((e) => (e.name, e.function)).toList();
      case ContentSection.ingredients:
        return content.ingredients.map((e) => (e.name, e.function)).toList();
    }
  }
}
