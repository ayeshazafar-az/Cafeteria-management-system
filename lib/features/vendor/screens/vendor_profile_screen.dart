import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/cafeteria_data_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../auth/screens/auth_screen.dart';

class VendorProfileScreen extends StatelessWidget {
  const VendorProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    await context.read<CafeteriaDataProvider>().logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<CafeteriaDataProvider>();
    final user = dataProvider.currentUser;
    final stall =
        user != null ? dataProvider.getStallForOwner(user.id) : null;
    final dishCount =
        stall != null ? dataProvider.getMenuForStall(stall.id).length : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stall & Vendor Profile'),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              final isDark = themeProvider.themeMode == ThemeMode.dark;
              return IconButton(
                tooltip:
                    isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                ),
                onPressed: () => themeProvider.toggleTheme(!isDark),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        child: Text(
                          (stall?.name ?? user?.fullName ?? 'V')[0]
                              .toUpperCase(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stall?.name ?? 'Unassigned Stall',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Owner: ${user?.fullName ?? 'Vendor'}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      if (stall != null)
                        Chip(
                          label: Text(stall.status.toUpperCase()),
                        ),
                    ],
                  ),
                  const Divider(height: 24),
                  _ProfileDetailRow(
                    label: 'Email',
                    value: user?.email ?? 'N/A',
                  ),
                  _ProfileDetailRow(
                    label: 'Category',
                    value: stall?.category ?? 'N/A',
                  ),
                  _ProfileDetailRow(
                    label: 'Owner CNIC',
                    value: (stall?.cnic.isNotEmpty ?? false)
                        ? stall!.cnic
                        : 'Not Provided',
                  ),
                  _ProfileDetailRow(
                    label: 'Published Dishes',
                    value: '$dishCount items',
                  ),
                  if (stall != null && stall.description.isNotEmpty)
                    _ProfileDetailRow(
                      label: 'Description',
                      value: stall.description,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign Out of Vendor Portal'),
            onPressed: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileDetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
