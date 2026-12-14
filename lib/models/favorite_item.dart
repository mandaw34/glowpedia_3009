// Bentuk data satu item favorit.
// Dipakai sama untuk produk makeup, skincare, panduan, dan ingredient.

class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    this.imageUrl = '',
  });

  final String id;

  final String kind;

  final String title;
  final String subtitle;
  final String imageUrl;

  String get kindLabel {
    switch (kind) {
      case 'product':
        return 'Produk makeup';
      case 'local_product':
        return 'Skincare lokal';
      case 'ingredient':
        return 'Ingredient';
      case 'guide':
        return 'Guide';
      default:
        return kind;
    }
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'kind': kind,
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
    };
  }

  factory FavoriteItem.fromMap(Map<String, Object?> map) {
    return FavoriteItem(
      id: (map['id'] as String?) ?? '',
      kind: (map['kind'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      subtitle: (map['subtitle'] as String?) ?? '',
      imageUrl: (map['image_url'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FavoriteItem &&
      other.id == id &&
      other.kind == kind &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.imageUrl == imageUrl;

  @override
  int get hashCode => Object.hash(id, kind, title, subtitle, imageUrl);
}
