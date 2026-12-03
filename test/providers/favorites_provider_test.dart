import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cafeteria_app/core/providers/favorites_provider.dart';
import 'package:cafeteria_app/core/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sampleDish = FavoriteDish(
    id: 'm1',
    name: 'Zinger Burger',
    description: 'Crispy fried chicken fillet',
    shopId: 's1',
    shopName: 'Central Fast Food',
    category: 'Burgers',
    price: 350.0,
    prepMinutes: 12,
  );

  const secondDish = FavoriteDish(
    id: 'm4',
    name: 'Doodh Patti Chai',
    description: 'Cardamom milk tea',
    shopId: 's2',
    shopName: 'Campus Chai & Snacks',
    category: 'Tea & Coffee',
    price: 80.0,
    prepMinutes: 5,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.init();
  });

  group('FavoritesProvider Unit Tests', () {
    test('toggleFavorite adds and removes dish cleanly', () {
      final provider = FavoritesProvider();

      expect(provider.isFavorite('m1'), isFalse);
      expect(provider.count, 0);

      provider.toggleFavorite(sampleDish);
      expect(provider.isFavorite('m1'), isTrue);
      expect(provider.count, 1);

      provider.toggleFavorite(sampleDish);
      expect(provider.isFavorite('m1'), isFalse);
      expect(provider.count, 0);
    });

    test('removeFavorite deletes only the targeted dish ID', () {
      final provider = FavoritesProvider();
      provider.toggleFavorite(sampleDish);
      provider.toggleFavorite(secondDish);

      provider.removeFavorite('m1');

      expect(provider.count, 1);
      expect(provider.isFavorite('m1'), isFalse);
      expect(provider.isFavorite('m4'), isTrue);
    });

    test('persists bookmarked dishes across provider reloads', () async {
      final provider1 = FavoritesProvider();
      provider1.toggleFavorite(sampleDish);
      provider1.toggleFavorite(secondDish);

      await Future<void>.delayed(const Duration(milliseconds: 50));

      final provider2 = FavoritesProvider();
      await provider2.loadPersistedFavorites();

      expect(provider2.count, 2);
      expect(provider2.isFavorite('m1'), isTrue);
      expect(provider2.isFavorite('m4'), isTrue);
      expect(provider2.favorites.first.shopName, 'Central Fast Food');
    });
  });
}
