import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/cafeteria_data_provider.dart';
import '../../../core/providers/order_provider.dart';
import '../../../core/widgets/interactive_widgets.dart';

class VendorAnalyticsScreen extends StatelessWidget {
  const VendorAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final dataProvider = context.watch<CafeteriaDataProvider>();
    final orderProvider = context.watch<OrderProvider>();

    final currentUser = dataProvider.currentUser;
    final stall = currentUser != null
        ? dataProvider.getStallForOwner(currentUser.id)
        : null;

    if (stall == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Stall Analytics')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No stall linked to this account. Register as a Vendor to track sales analytics.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final stallOrders = orderProvider.allOrders
        .where(
          (o) => o.shopName.toLowerCase() == stall.name.toLowerCase(),
        )
        .toList();

    final validOrders = stallOrders
        .where((o) => o.status.toLowerCase() != 'cancelled')
        .toList();

    final completedOrders = stallOrders
        .where((o) => o.status.toLowerCase() == 'completed')
        .toList();

    final totalRevenue = validOrders.fold<double>(
      0.0,
      (sum, o) => sum + o.totalAmount,
    );

    final avgOrderValue =
        validOrders.isNotEmpty ? totalRevenue / validOrders.length : 0.0;

    // Aggregate real student ratings & reviews
    final reviewedOrders =
        stallOrders.where((o) => o.rating != null).toList();
    final avgRating = reviewedOrders.isNotEmpty
        ? reviewedOrders.fold<int>(0, (sum, o) => sum + (o.rating ?? 0)) /
            reviewedOrders.length
        : 0.0;

    // Aggregate top-selling dishes from real order line items
    final Map<String, _ItemSalesSummary> itemStats = {};
    for (final order in validOrders) {
      for (final item in order.items) {
        final existing = itemStats[item.name];
        if (existing == null) {
          itemStats[item.name] = _ItemSalesSummary(
            name: item.name,
            quantitySold: item.quantity,
            revenue: item.price * item.quantity,
          );
        } else {
          itemStats[item.name] = _ItemSalesSummary(
            name: item.name,
            quantitySold: existing.quantitySold + item.quantity,
            revenue: existing.revenue + (item.price * item.quantity),
          );
        }
      }
    }

    final topItems = itemStats.values.toList()
      ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${stall.name} Analytics'),
            Text(
              'Live sales, ratings & order performance',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: [
              _AnalyticsKpiCard(
                title: 'Gross Revenue',
                value: 'PKR ${totalRevenue.toStringAsFixed(0)}',
                icon: Icons.payments_outlined,
                accentColor: primaryColor,
              ),
              _AnalyticsKpiCard(
                title: 'Active & Past Orders',
                value: '${validOrders.length}',
                icon: Icons.receipt_long_rounded,
                accentColor: primaryColor,
              ),
              _AnalyticsKpiCard(
                title: 'Completed Handovers',
                value: '${completedOrders.length}',
                icon: Icons.check_circle_outline_rounded,
                accentColor: Colors.green.shade700,
              ),
              _AnalyticsKpiCard(
                title: 'Avg Order Value',
                value: 'PKR ${avgOrderValue.toStringAsFixed(0)}',
                icon: Icons.trending_up_rounded,
                accentColor: primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Stall Star Rating Summary Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.star_rounded,
                      color: Colors.amber.shade700,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reviewedOrders.isEmpty
                              ? 'No Ratings Yet'
                              : '${avgRating.toStringAsFixed(1)} / 5.0',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          reviewedOrders.isEmpty
                              ? 'Average student rating will appear after the first review.'
                              : 'Based on ${reviewedOrders.length} student ${reviewedOrders.length == 1 ? 'review' : 'reviews'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (reviewedOrders.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        final star = index + 1;
                        return Icon(
                          star <= avgRating.round()
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 18,
                          color: Colors.amber.shade600,
                        );
                      }),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),
          Text(
            'Top Selling Dishes',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (topItems.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No Sales Data Yet',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Once students place orders from ${stall.name}, your top-performing dishes and revenue breakdown will appear here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...topItems.asMap().entries.map((entry) {
              final rank = entry.key + 1;
              final item = entry.value;
              final share = totalRevenue > 0 ? item.revenue / totalRevenue : 0.0;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor:
                                primaryColor.withValues(alpha: 0.14),
                            child: Text(
                              '#$rank',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            'PKR ${item.revenue.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '${item.quantitySold} ${item.quantitySold == 1 ? 'unit' : 'units'} sold',
                            style: theme.textTheme.bodySmall,
                          ),
                          const Spacer(),
                          Text(
                            '${(share * 100).toStringAsFixed(0)}% of revenue',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: share.clamp(0.0, 1.0),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 22),
          Text(
            'Recent Student Reviews',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (reviewedOrders.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(
                      Icons.rate_review_outlined,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No student reviews yet. Ratings submitted after pickup will show up here.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...reviewedOrders.map((order) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Token #${order.tokenNumber}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(5, (index) {
                              final star = index + 1;
                              return Icon(
                                star <= (order.rating ?? 0)
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 16,
                                color: Colors.amber.shade600,
                              );
                            }),
                          ),
                        ],
                      ),
                      if (order.reviewComment != null &&
                          order.reviewComment!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          '"${order.reviewComment}"',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 4),
                        Text(
                          'Rated ${order.rating}/5 stars (no comment left).',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _AnalyticsKpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _AnalyticsKpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return TapScale(
      child: Card(
        child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: accentColor),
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
      ),
    );
  }
}

class _ItemSalesSummary {
  final String name;
  final int quantitySold;
  final double revenue;

  const _ItemSalesSummary({
    required this.name,
    required this.quantitySold,
    required this.revenue,
  });
}
