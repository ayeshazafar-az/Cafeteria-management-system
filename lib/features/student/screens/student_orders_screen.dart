import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/cafeteria_data_provider.dart';
import '../../../core/providers/order_provider.dart';
import '../widgets/order_review_dialog.dart';
import 'student_live_tracking_screen.dart';

class StudentOrdersScreen extends StatelessWidget {
  const StudentOrdersScreen({super.key});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'placed':
        return Colors.blue;
      case 'preparing':
        return Colors.orange;
      case 'ready':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<CafeteriaDataProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final studentUser = dataProvider.currentUser;

    final allOrders = orderProvider.allOrders;
    final activeOrders = allOrders
        .where(
          (o) =>
              o.status.toLowerCase() != 'completed' &&
              o.status.toLowerCase() != 'cancelled',
        )
        .toList();
    final pastOrders = allOrders
        .where(
          (o) =>
              o.status.toLowerCase() == 'completed' ||
              o.status.toLowerCase() == 'cancelled',
        )
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('My Orders'),
              Text(
                studentUser != null
                    ? '${studentUser.fullName} • ${allOrders.length} total ${allOrders.length == 1 ? 'order' : 'orders'}'
                    : '${allOrders.length} total orders',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Active (${activeOrders.length})'),
              Tab(text: 'History (${pastOrders.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _StudentOrdersList(
              orders: activeOrders,
              isActiveTab: true,
              emptyTitle: 'No Active Orders',
              emptySubtitle:
                  'Orders you place from approved cafeteria stalls will appear here with live kitchen tracking.',
              statusColorResolver: _statusColor,
            ),
            _StudentOrdersList(
              orders: pastOrders,
              isActiveTab: false,
              emptyTitle: 'No Past Orders Yet',
              emptySubtitle:
                  'Completed and cancelled orders will be logged here for quick reference.',
              statusColorResolver: _statusColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentOrdersList extends StatelessWidget {
  final List<CafeteriaOrder> orders;
  final bool isActiveTab;
  final String emptyTitle;
  final String emptySubtitle;
  final Color Function(String) statusColorResolver;

  const _StudentOrdersList({
    required this.orders,
    required this.isActiveTab,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.statusColorResolver,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 56,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                emptyTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                emptySubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final statusColor = statusColorResolver(order.status);
        final isCompleted = order.status.toLowerCase() == 'completed';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Token #${order.tokenNumber}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        order.status.toUpperCase(),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  order.shopName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
                Text(
                  'Payment: ${order.paymentMethod}',
                  style: theme.textTheme.bodySmall,
                ),
                const Divider(height: 18),
                ...order.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Text(
                          '${item.quantity}x ',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Expanded(child: Text(item.name)),
                        Text(
                          'PKR ${(item.price * item.quantity).toStringAsFixed(0)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 18),
                Row(
                  children: [
                    Text(
                      'Total: PKR ${order.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    if (isActiveTab)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.timer_outlined, size: 18),
                        label: const Text('Track Live'),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StudentLiveTrackingScreen(
                                orderId: order.id,
                              ),
                            ),
                          );
                        },
                      )
                    else if (isCompleted && order.rating == null)
                      OutlinedButton.icon(
                        icon: Icon(
                          Icons.star_outline_rounded,
                          size: 18,
                          color: Colors.amber.shade700,
                        ),
                        label: const Text('Rate Order'),
                        onPressed: () => OrderReviewDialog.show(
                          context,
                          orderId: order.id,
                          tokenNumber: order.tokenNumber,
                          shopName: order.shopName,
                        ),
                      )
                    else if (order.rating != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: Colors.amber.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${order.rating}/5',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                  ],
                ),
                if (order.reviewComment != null &&
                    order.reviewComment!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '"${order.reviewComment}"',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
