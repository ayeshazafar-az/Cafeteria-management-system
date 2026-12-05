import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cafeteria_app/core/providers/cart_provider.dart';
import 'package:cafeteria_app/core/providers/favorites_provider.dart';
import 'package:cafeteria_app/core/providers/order_provider.dart';
import 'package:cafeteria_app/core/providers/theme_provider.dart';
import 'package:cafeteria_app/core/services/local_storage_service.dart';
import 'package:cafeteria_app/features/auth/screens/auth_screen.dart';
import 'package:cafeteria_app/features/vendor/screens/vendor_analytics_screen.dart';
import 'package:cafeteria_app/features/vendor/screens/vendor_kds_screen.dart';
import 'package:cafeteria_app/features/vendor/screens/vendor_main_screen.dart';
import 'package:cafeteria_app/features/vendor/screens/vendor_menu_management_screen.dart';
import 'package:cafeteria_app/features/vendor/screens/vendor_profile_screen.dart';
import 'package:cafeteria_app/features/vendor/screens/vendor_schedule_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.init();
  });

  Widget buildTestableVendorMain() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MaterialApp(
        home: VendorMainScreen(),
      ),
    );
  }

  group('VendorMainScreen Widget Tests', () {
    testWidgets('renders all 6 navigation destinations and defaults to Live KDS',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableVendorMain());
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('KDS'), findsOneWidget);
      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text('Hours'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Exit'), findsOneWidget);

      expect(find.byType(VendorKdsScreen), findsOneWidget);
    });

    testWidgets('switches cleanly between Menu, Analytics, Hours, and Profile tabs',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableVendorMain());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.byType(VendorMenuManagementScreen), findsOneWidget);

      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();
      expect(find.byType(VendorAnalyticsScreen), findsOneWidget);

      await tester.tap(find.text('Hours'));
      await tester.pumpAndSettle();
      expect(find.byType(VendorScheduleScreen), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(VendorProfileScreen), findsOneWidget);
    });

    testWidgets('tapping Exit navigates back to AuthScreen',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableVendorMain());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Exit'));
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
    });
  });
}
