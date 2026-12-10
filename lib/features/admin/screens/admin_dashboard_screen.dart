import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/cafeteria_data_provider.dart';
import '../../../core/providers/order_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../auth/screens/auth_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    await context.read<CafeteriaDataProvider>().logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  void _showApplicationInspectionSheet(
    BuildContext context,
    CafeteriaStall stall,
  ) {
    bool cnicVerified = stall.cnic.isNotEmpty;
    bool hygieneVerified = false;
    bool nocVerified = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final allVerified = cnicVerified && hygieneVerified && nocVerified;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user_outlined, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Inspect Stall Application',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(sheetContext),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'Stall Name', value: stall.name),
                  _InfoRow(label: 'Owner', value: stall.ownerName),
                  _InfoRow(label: 'Category', value: stall.category),
                  _InfoRow(
                    label: 'CNIC',
                    value: stall.cnic.isEmpty ? 'Not Provided' : stall.cnic,
                  ),
                  if (stall.description.isNotEmpty)
                    _InfoRow(label: 'Description', value: stall.description),
                  const SizedBox(height: 12),
                  Text(
                    'Compliance Verification Checklist',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: cnicVerified,
                    title: const Text('Owner CNIC Verified'),
                    onChanged: (val) =>
                        setModalState(() => cnicVerified = val ?? false),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: hygieneVerified,
                    title: const Text('Food Hygiene & Safety Cleared'),
                    onChanged: (val) =>
                        setModalState(() => hygieneVerified = val ?? false),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: nocVerified,
                    title: const Text('Campus Cafeteria NOC & Lease Approved'),
                    onChanged: (val) =>
                        setModalState(() => nocVerified = val ?? false),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                          onPressed: () async {
                            await context
                                .read<CafeteriaDataProvider>()
                                .updateStallStatus(stall.id, 'suspended');
                            if (!sheetContext.mounted) return;
                            Navigator.pop(sheetContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${stall.name} rejected/suspended.'),
                              ),
                            );
                          },
                          child: const Text('Reject'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: const Text('Approve Stall'),
                          onPressed: allVerified
                              ? () async {
                                  await context
                                      .read<CafeteriaDataProvider>()
                                      .updateStallStatus(stall.id, 'approved');
                                  if (!sheetContext.mounted) return;
                                  Navigator.pop(sheetContext);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${stall.name} approved and live for students!',
                                      ),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<CafeteriaDataProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final adminUser = dataProvider.currentUser;

    final pendingStalls = dataProvider.pendingStalls;
    final allStalls = dataProvider.allStalls;
    final approvedStalls = dataProvider.approvedStalls;
    final totalOrders = orderProvider.allOrders.length;
    final totalSales = orderProvider.allOrders.fold<double>(
      0.0,
      (sum, order) => sum + order.totalAmount,
    );

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Campus Super Admin'),
              if (adminUser != null)
                Text(
                  'Signed in as ${adminUser.fullName}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
            ],
          ),
          actions: [
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) {
                final isDark = themeProvider.themeMode == ThemeMode.dark;
                return IconButton(
                  tooltip:
                      isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                  ),
                  onPressed: () => themeProvider.toggleTheme(!isDark),
                );
              },
            ),
            IconButton(
              tooltip: 'Sign Out Admin',
              icon: const Icon(Icons.logout_rounded, color: Colors.red),
              onPressed: () => _signOut(context),
            ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            tabs: [
              const Tab(text: 'Overview'),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Approvals'),
                    if (pendingStalls.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Badge(label: Text('${pendingStalls.length}')),
                    ],
                  ],
                ),
              ),
              Tab(text: 'All Stalls (${allStalls.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: REAL CAMPUS OVERVIEW
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Campus Cafeteria Summary',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.55,
                  children: [
                    _KpiCard(
                      title: 'Total Campus Orders',
                      value: '$totalOrders',
                      icon: Icons.receipt_long_rounded,
                    ),
                    _KpiCard(
                      title: 'Total Campus Sales',
                      value: 'PKR ${totalSales.toStringAsFixed(0)}',
                      icon: Icons.payments_outlined,
                    ),
                    _KpiCard(
                      title: 'Approved Stalls',
                      value: '${approvedStalls.length}',
                      icon: Icons.storefront_rounded,
                    ),
                    _KpiCard(
                      title: 'Pending Approvals',
                      value: '${pendingStalls.length}',
                      icon: Icons.pending_actions_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Registered Users (${dataProvider.users.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                if (dataProvider.users.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No registered users yet. Create Student, Vendor, or Admin accounts from the Register screen.',
                      ),
                    ),
                  )
                else
                  ...dataProvider.users.map(
                    (user) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            user.fullName.isNotEmpty
                                ? user.fullName[0].toUpperCase()
                                : '?',
                          ),
                        ),
                        title: Text(user.fullName),
                        subtitle: Text(user.email),
                        trailing: Chip(
                          label: Text(user.role.toUpperCase()),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // TAB 2: REAL PENDING VENDOR APPROVALS
            pendingStalls.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 56,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No Pending Stall Applications',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'When a user registers a new Vendor account, their stall application will appear here for inspection.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: pendingStalls.length,
                    itemBuilder: (context, index) {
                      final stall = pendingStalls[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      stall.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  Chip(label: Text(stall.category)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('Applicant: ${stall.ownerName}'),
                              Text(
                                'CNIC: ${stall.cnic.isEmpty ? 'Not Provided' : stall.cnic}',
                              ),
                              if (stall.description.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  stall.description,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: const Icon(
                                    Icons.fact_check_outlined,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Inspect Documents & Review',
                                  ),
                                  onPressed: () =>
                                      _showApplicationInspectionSheet(
                                    context,
                                    stall,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // TAB 3: ALL REGISTERED STALLS DIRECTORY
            allStalls.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No stalls registered yet.',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: allStalls.length,
                    itemBuilder: (context, index) {
                      final stall = allStalls[index];
                      final isApproved = stall.status == 'approved';
                      final dishCount =
                          dataProvider.getMenuForStall(stall.id).length;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(
                            stall.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${stall.category} • Owner: ${stall.ownerName} • $dishCount dishes\nStatus: ${stall.status.toUpperCase()}',
                          ),
                          isThreeLine: true,
                          trailing: Switch(
                            value: isApproved,
                            onChanged: (active) async {
                              final nextStatus =
                                  active ? 'approved' : 'suspended';
                              await context
                                  .read<CafeteriaDataProvider>()
                                  .updateStallStatus(stall.id, nextStatus);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${stall.name} set to $nextStatus',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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
