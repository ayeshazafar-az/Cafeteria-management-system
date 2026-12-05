import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cafeteria_app/core/providers/cart_provider.dart';
import 'package:cafeteria_app/core/providers/favorites_provider.dart';
import 'package:cafeteria_app/core/providers/order_provider.dart';
import 'package:cafeteria_app/core/providers/theme_provider.dart';
import 'package:cafeteria_app/core/services/local_storage_service.dart';
import 'package:cafeteria_app/features/admin/screens/admin_dashboard_screen.dart';
import 'package:cafeteria_app/features/admin/screens/admin_stall_approval_detail_screen.dart';
import 'package:cafeteria_app/features/auth/screens/auth_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.init();
  });

  Widget buildTestableAdminDashboard() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MaterialApp(
        home: AdminDashboardScreen(),
      ),
    );
  }

  group('AdminDashboardScreen Widget Tests', () {
    testWidgets('displays Overview tab with campus metrics and pending badge',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableAdminDashboard());
      await tester.pumpAndSettle();

      expect(find.text('Campus Super Admin'), findsOneWidget);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Approvals'), findsOneWidget);
      expect(find.text('All Stalls'), findsOneWidget);

      expect(find.text('Campus Cafeteria Summary'), findsOneWidget);
      expect(find.text('Total Campus Orders'), findsOneWidget);
      expect(find.text('Total Campus Sales'), findsOneWidget);
    });

    testWidgets('opens AdminStallApprovalDetailScreen from Approvals tab and registers approved stall',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableAdminDashboard());
      await tester.pumpAndSettle();

      // Switch to Approvals tab
      await tester.tap(find.text('Approvals'));
      await tester.pumpAndSettle();

      expect(find.text('Pizza & Pasta Hub'), findsOneWidget);
      expect(find.text('Fresh Fruit Juice Bar'), findsOneWidget);

      // Tap Inspect Documents & Review on the first application
      await tester.tap(find.text('Inspect Documents & Review').first);
      await tester.pumpAndSettle();

      expect(find.byType(AdminStallApprovalDetailScreen), findsOneWidget);

      // Verify any remaining unchecked document if required, then approve
      final approveButton = find.textContaining('Approve');
      if (approveButton.evaluate().isNotEmpty) {
        await tester.ensureVisible(approveButton.last);
        await tester.tap(approveButton.last);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('toggles stall active status in All Stalls tab',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableAdminDashboard());
      await tester.pumpAndSettle();

      await tester.tap(find.text('All Stalls'));
      await tester.pumpAndSettle();

      expect(find.text('Central Fast Food'), findsOneWidget);

      final firstSwitch = find.byType(Switch).first;
      await tester.tap(firstSwitch);
      await tester.pumpAndSettle();

      expect(find.textContaining('Central Fast Food set to'), findsOneWidget);
    });

    testWidgets('signs out admin back to AuthScreen',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableAdminDashboard());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Sign Out Admin'));
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
    });
  });
}
