import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cafeteria_app/core/providers/cart_provider.dart';
import 'package:cafeteria_app/core/providers/favorites_provider.dart';
import 'package:cafeteria_app/core/providers/order_provider.dart';
import 'package:cafeteria_app/core/providers/theme_provider.dart';
import 'package:cafeteria_app/core/services/local_storage_service.dart';
import 'package:cafeteria_app/features/student/screens/notification_center_screen.dart';
import 'package:cafeteria_app/features/student/screens/student_main_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.init();
  });

  Widget buildTestableStudentMain({FavoritesProvider? favoritesProvider}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(
          create: (_) => favoritesProvider ?? FavoritesProvider(),
        ),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MaterialApp(
        home: StudentMainScreen(),
      ),
    );
  }

  group('StudentMainScreen Tab Navigation Tests', () {
    testWidgets('displays all 5 bottom navigation destinations and defaults to Explore',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableStudentMain());
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Track'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Support'), findsOneWidget);

      // Default tab (index 0) displays Explore Campus Menu
      expect(find.text('Explore Campus Menu'), findsOneWidget);
    });

    testWidgets('switches across Favorites, Track, History, and Support tabs',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableStudentMain());
      await tester.pumpAndSettle();

      // Switch to Favorites tab
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Saved Favorites'), findsOneWidget);

      // Switch to Track tab
      await tester.tap(find.text('Track'));
      await tester.pumpAndSettle();
      expect(find.text('Live Order Tracking'), findsOneWidget);

      // Switch to History tab
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('My Order History'), findsOneWidget);

      // Switch to Support tab
      await tester.tap(find.text('Support'));
      await tester.pumpAndSettle();
      expect(find.text('Help & Cafeteria Support'), findsOneWidget);
    });

    testWidgets('updates Favorites badge count dynamically and opens NotificationCenterScreen',
        (WidgetTester tester) async {
      final favoritesProvider = FavoritesProvider();
      await tester.pumpWidget(
        buildTestableStudentMain(favoritesProvider: favoritesProvider),
      );
      await tester.pumpAndSettle();

      // Bookmark a dish in FavoritesProvider
      favoritesProvider.toggleFavorite(
        const FavoriteDish(
          id: 'm1',
          name: 'Zinger Burger',
          description: 'Crispy fried chicken fillet',
          shopId: 's1',
          shopName: 'Central Fast Food',
          category: 'Burgers',
          price: 350.0,
          prepMinutes: 12,
        ),
      );
      await tester.pumpAndSettle();

      // Badge on Favorites destination reflects count '1'
      expect(find.text('1'), findsWidgets);

      // Tap top-right notification bell icon
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(NotificationCenterScreen), findsOneWidget);
    });
  });
}
