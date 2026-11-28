import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

class FavoriteDish {
  final String id;
  final String name;
  final String description;
  final String shopId;
  final String shopName;
  final String category;
  final double price;
  final int prepMinutes;

  const FavoriteDish({
    required this.id,
    required this.name,
    required this.description,
    required this.shopId,
    required this.shopName,
    required this.category,
    required this.price,
    required this.prepMinutes,
  });

  JsonMap toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'shopId': shopId,
        'shopName': shopName,
        'category': category,
        'price': price,
        'prepMinutes': prepMinutes,
      };

  factory FavoriteDish.fromJson(JsonMap json) {
    return FavoriteDish(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      shopId: json['shopId'] as String,
      shopName: json['shopName'] as String,
      category: json['category'] as String? ?? 'General',
      price: (json['price'] as num).toDouble(),
      prepMinutes: json['prepMinutes'] as int? ?? 10,
    );
  }
}

class FavoritesProvider extends ChangeNotifier {
  static const String _storageKey = 'campus_cafeteria_favorites_v1';

  final Map<String, FavoriteDish> _favorites = {};

  FavoritesProvider() {
    loadPersistedFavorites();
  }

  List<FavoriteDish> get favorites => _favorites.values.toList();

  int get count => _favorites.length;

  bool isFavorite(String dishId) => _favorites.containsKey(dishId);

  Future<void> loadPersistedFavorites() async {
    final savedList = await LocalStorageService.loadJsonList(_storageKey);
    if (savedList != null) {
      _favorites.clear();
      for (final raw in savedList) {
        final dish = FavoriteDish.fromJson(raw);
        _favorites[dish.id] = dish;
      }
      notifyListeners();
    }
  }

  Future<void> _persistFavorites() async {
    await LocalStorageService.saveJsonList(
      _storageKey,
      _favorites.values.map((d) => d.toJson()).toList(),
    );
  }

  void toggleFavorite(FavoriteDish dish) {
    if (_favorites.containsKey(dish.id)) {
      _favorites.remove(dish.id);
    } else {
      _favorites[dish.id] = dish;
    }
    _persistFavorites();
    notifyListeners();
  }

  void removeFavorite(String dishId) {
    if (_favorites.remove(dishId) != null) {
      _persistFavorites();
      notifyListeners();
    }
  }
}
