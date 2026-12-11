import 'package:flutter/foundation.dart';

import '../models/favorite_item.dart';

class FavoritesProvider extends ChangeNotifier {
  final List<FavoriteItem> _items = <FavoriteItem>[];

  List<FavoriteItem> get items => List<FavoriteItem>.unmodifiable(_items);

  int get count => _items.length;

  bool get isEmpty => _items.isEmpty;

  bool isFavorite(String id) => _items.any((item) => item.id == id);

  bool toggle(FavoriteItem item) {
    if (isFavorite(item.id)) {
      remove(item.id);
      return false;
    }
    _items.insert(0, item);
    notifyListeners();
    return true;
  }

  void remove(String id) {
    final before = _items.length;
    _items.removeWhere((item) => item.id == id);
    if (_items.length != before) {
      notifyListeners();
    }
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
