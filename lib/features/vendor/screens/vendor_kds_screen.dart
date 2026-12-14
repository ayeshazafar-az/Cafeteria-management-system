import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/cafeteria_data_provider.dart';
import '../../../core/providers/order_provider.dart';

class VendorKdsScreen extends StatelessWidget {
  const VendorKdsScreen({super.key});

  String? _nextStatus(String currentStatus) {
    switch (currentStatus.toLowerCase()) {
      case 'placed':
        return 'Preparing';
      case 'preparing':
        return 'Ready';
      case 'ready':
        return 'Completed';
      default:
        return null;
    }
  }

  String _nextActionLabel(String currentStatus) {
    switch (currentStatus.toLowerCase()) {
      case 'placed':
        return 'Accept & Start Preparing';
      case 'preparing':
        return 'Mark Ready for Pickup';
      case 'ready':
        return 'Complete Handover';
      default:
        return 'Completed';
    }
  }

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
    final currentUser = dataProvider.currentUser;
    final stall = currentUser != null
        ? dataProvider.getStallForOwner(currentUser.id)
        : null;

    if (stall == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kitchen Display (KDS)')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No stall linked to this account. Register as a Vendor to receive orders.',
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

    final activeOrders = stallOrders
        .where(
          (o) =>
              o.status.toLowerCase() != 'completed' &&
              o.status.toLowerCase() != 'cancelled',
        )
        .toList();

    final completedOrders = stallOrders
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
              Text('${stall.name} KDS'),
              Text(
                '${activeOrders.length} active ${activeOrders.length == 1 ? 'order' : 'orders'}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Active (${activeOrders.length})'),
              Tab(text: 'History (${completedOrders.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OrderTicketList(
              orders: activeOrders,
              emptyTitle: 'No Active Kitchen Tickets',
              emptySubtitle:
                  'Live orders placed by students for ${stall.name} will appear here automatically.',
              isActiveTab: true,
              nextStatusResolver: _nextStatus,
              nextActionResolver: _nextActionLabel,
              statusColorResolver: _statusColor,
            ),
            _OrderTicketList(
              orders: completedOrders,
              emptyTitle: 'No Completed Orders Yet',
              emptySubtitle:
                  'Orders you complete or cancel will be logged here.',
              isActiveTab: false,
              nextStatusResolver: _nextStatus,
              nextActionResolver: _nextActionLabel,
              statusColorResolver: _statusColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderTicketList extends StatelessWidget {
  final List<dynamic> orders;
  final String emptyTitle;
  final String emptySubtitle;
  final bool isActiveTab;
  final String? Function(String) nextStatusResolver;
  final String Function(String) nextActionResolver;
  final Color Function(String) statusColorResolver;

  const _OrderTicketList({
    required this.orders,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.isActiveTab,
    required this.nextStatusResolver,
    required this.nextActionResolver,
    required this.statusColorResolver,
  });

  @override
  Widget build(BuildContext context) {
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
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                emptyTitle,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                emptySubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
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
        final nextStatus = nextStatusResolver(order.status);
        final statusColor = statusColorResolver(order.status);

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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
                const SizedBox(height: 8),
                Text(
                  'Payment: ${order.paymentMethod} • PKR ${order.totalAmount.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Divider(height: 18),
                ...order.items.map<Widget>(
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
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isActiveTab && nextStatus != null) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (order.status.toLowerCase() == 'placed') ...[
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                          onPressed: () {
                            context
                                .read<OrderProvider>()
                                .updateOrderStatus(order.id, 'Cancelled');
                          },
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            context
                                .read<OrderProvider>()
                                .updateOrderStatus(order.id, nextStatus);
                          },
                          child: Text(nextActionResolver(order.status)),
                        ),
                      ),
                    ],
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
