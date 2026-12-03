import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cafeteria_app/core/providers/cart_provider.dart';
import 'package:cafeteria_app/core/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.init();
  });

  group('CartProvider Unit Tests', () {
    test('starts empty with zero items and zero total', () {
      final cart = CartProvider();

      expect(cart.items, isEmpty);
      expect(cart.itemCount, 0);
      expect(cart.totalAmount, 0.0);
      expect(cart.currentShopId, isNull);
    });

    test('adds new item and increments quantity for identical itemId', () {
      final cart = CartProvider();

      cart.addItem(
        shopId: 's1',
        shopName: 'Central Fast Food',
        itemId: 'm1',
        name: 'Zinger Burger',
        price: 350.0,
      );
      cart.addItem(
        shopId: 's1',
        shopName: 'Central Fast Food',
        itemId: 'm1',
        name: 'Zinger Burger',
        price: 350.0,
      );

      expect(cart.items.length, 1);
      expect(cart.items['m1']!.quantity, 2);
      expect(cart.itemCount, 2);
      expect(cart.totalAmount, 700.0);
      expect(cart.currentShopId, 's1');
    });

    test('decrements quantity and removes item when quantity reaches zero', () {
      final cart = CartProvider();

      cart.addItem(
        shopId: 's1',
        shopName: 'Central Fast Food',
        itemId: 'm1',
        name: 'Zinger Burger',
        price: 350.0,
      );
      cart.addItem(
        shopId: 's1',
        shopName: 'Central Fast Food',
        itemId: 'm1',
        name: 'Zinger Burger',
        price: 350.0,
      );

      cart.removeSingleItem('m1');
      expect(cart.items['m1']!.quantity, 1);
      expect(cart.totalAmount, 350.0);

      cart.removeSingleItem('m1');
      expect(cart.items, isEmpty);
      expect(cart.totalAmount, 0.0);
    });

    test('replaces previous shop items when adding from a different stall', () {
      final cart = CartProvider();

      cart.addItem(
        shopId: 's1',
        shopName: 'Central Fast Food',
        itemId: 'm1',
        name: 'Zinger Burger',
        price: 350.0,
      );
      cart.addItem(
        shopId: 's2',
        shopName: 'Campus Chai & Snacks',
        itemId: 'm4',
        name: 'Doodh Patti Chai',
        price: 80.0,
      );

      expect(cart.items.length, 1);
      expect(cart.currentShopId, 's2');
      expect(cart.items.containsKey('m1'), isFalse);
      expect(cart.items['m4']!.name, 'Doodh Patti Chai');
    });

    test('persists cart state and restores it in a new provider instance', () async {
      final cart1 = CartProvider();
      cart1.addItem(
        shopId: 's1',
        shopName: 'Central Fast Food',
        itemId: 'm2',
        name: 'Club Sandwich',
        price: 280.0,
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));

      final cart2 = CartProvider();
      await cart2.loadPersistedCart();

      expect(cart2.items.length, 1);
      expect(cart2.items['m2']!.name, 'Club Sandwich');
      expect(cart2.totalAmount, 280.0);
    });

    test('clearCart empties all items and resets shop state', () {
      final cart = CartProvider();
      cart.addItem(
        shopId: 's1',
        shopName: 'Central Fast Food',
        itemId: 'm1',
        name: 'Zinger Burger',
        price: 350.0,
      );

      cart.clearCart();

      expect(cart.items, isEmpty);
      expect(cart.totalAmount, 0.0);
      expect(cart.currentShopId, isNull);
    });
  });
}
