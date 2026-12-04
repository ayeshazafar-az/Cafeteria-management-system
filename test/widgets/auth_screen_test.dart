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
import 'package:cafeteria_app/features/student/screens/student_main_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.init();
  });

  Widget buildTestableAuthScreen() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            themeMode: themeProvider.themeMode,
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            home: const AuthScreen(),
          );
        },
      ),
    );
  }

  group('AuthScreen Widget Tests', () {
    testWidgets('renders role options and switches selected role cleanly',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableAuthScreen());
      await tester.pumpAndSettle();

      // Verify all three portal roles are visible
      expect(find.textContaining('Student'), findsWidgets);
      expect(find.textContaining('Vendor'), findsWidgets);
      expect(find.textContaining('Admin'), findsWidgets);

      // Tap Vendor role selector
      await tester.tap(find.textContaining('Vendor').first);
      await tester.pumpAndSettle();

      // Tap Admin role selector
      await tester.tap(find.textContaining('Admin').first);
      await tester.pumpAndSettle();

      // Tap Student role selector back
      await tester.tap(find.textContaining('Student').first);
      await tester.pumpAndSettle();
    });

    testWidgets('toggles light and dark theme from AppBar action button',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableAuthScreen());
      await tester.pumpAndSettle();

      final themeToggleFinder = find.byIcon(Icons.dark_mode_rounded);
      expect(themeToggleFinder, findsOneWidget);

      await tester.tap(themeToggleFinder);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
    });

    testWidgets('navigates to StudentMainScreen when entering Student portal',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableAuthScreen());
      await tester.pumpAndSettle();

      // Ensure Student role is active
      await tester.tap(find.textContaining('Student').first);
      await tester.pumpAndSettle();

      // Tap primary login/continue button
      final submitButton = find.byType(ElevatedButton).first;
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(find.byType(StudentMainScreen), findsOneWidget);
    });
  });
}
