import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cafeteria_app/core/providers/cart_provider.dart';
import 'package:cafeteria_app/core/providers/order_provider.dart';
import 'package:cafeteria_app/core/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.init();
  });

  group('OrderProvider Unit Tests', () {
    test('placeOrder creates an active order with token and items', () {
      final orderProvider = OrderProvider();
      final cartItems = [
        CartItem(
          id: 'm1',
          shopId: 's1',
          shopName: 'Central Fast Food',
          name: 'Zinger Burger',
          price: 350.0,
          quantity: 2,
        ),
      ];

      final placedOrder = orderProvider.placeOrder(
        shopName: 'Central Fast Food',
        items: cartItems,
        totalAmount: 700.0,
        paymentMethod: 'Cash on Pickup',
        estimatedPrepMinutes: 12,
      );

      expect(placedOrder.tokenNumber.startsWith('#'), isTrue);
      expect(placedOrder.status, 'placed');
      expect(placedOrder.totalAmount, 700.0);
      expect(orderProvider.activeOrders.length, 1);
      expect(orderProvider.allOrders.length, 1);
    });

    test('updateOrderStatus transitions order through KDS stages and archives on completion', () {
      final orderProvider = OrderProvider();
      final order = orderProvider.placeOrder(
        shopName: 'Campus Chai & Snacks',
        items: [
          CartItem(
            id: 'm4',
            shopId: 's2',
            shopName: 'Campus Chai & Snacks',
            name: 'Doodh Patti Chai',
            price: 80.0,
            quantity: 1,
          ),
        ],
        totalAmount: 80.0,
        paymentMethod: 'Online Payment',
        estimatedPrepMinutes: 5,
      );

      orderProvider.updateOrderStatus(order.id, 'preparing');
      expect(orderProvider.activeOrders.first.status, 'preparing');

      orderProvider.updateOrderStatus(order.id, 'ready');
      expect(orderProvider.activeOrders.first.status, 'ready');

      orderProvider.updateOrderStatus(order.id, 'completed');
      expect(orderProvider.activeOrders, isEmpty);
      expect(orderProvider.allOrders.first.status, 'completed');
    });

    test('persists orders and reloads them cleanly', () async {
      final provider1 = OrderProvider();
      provider1.placeOrder(
        shopName: 'Lahori Biryani & Karahi Corner',
        items: [
          CartItem(
            id: 'm6',
            shopId: 's4',
            shopName: 'Lahori Biryani & Karahi Corner',
            name: 'Chicken Biryani Single',
            price: 300.0,
            quantity: 1,
          ),
        ],
        totalAmount: 300.0,
        paymentMethod: 'Cash on Pickup',
        estimatedPrepMinutes: 7,
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));

      final provider2 = OrderProvider();
      await provider2.loadPersistedOrders();

      expect(provider2.allOrders.length, 1);
      expect(
        provider2.allOrders.first.shopName,
        'Lahori Biryani & Karahi Corner',
      );
      expect(provider2.allOrders.first.totalAmount, 300.0);
    });
  });
}
