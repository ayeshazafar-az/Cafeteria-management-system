import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/cafeteria_data_provider.dart';
import '../../../core/providers/order_provider.dart';
import '../../../core/widgets/interactive_widgets.dart';

class VendorKdsScreen extends StatefulWidget {
  const VendorKdsScreen({super.key});

  @override
  State<VendorKdsScreen> createState() => _VendorKdsScreenState();
}

class _VendorKdsScreenState extends State<VendorKdsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _activeStatusFilter = 'All';
  String _historyStatusFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  List<CafeteriaOrder> _applySearchAndFilter(
    List<CafeteriaOrder> source,
    String statusFilter,
  ) {
    final query = _searchQuery.trim().toLowerCase();
    return source.where((order) {
      final matchesStatus = statusFilter == 'All' ||
          order.status.toLowerCase() == statusFilter.toLowerCase();

      final matchesSearch = query.isEmpty ||
          order.tokenNumber.toLowerCase().contains(query) ||
          order.items.any((item) => item.name.toLowerCase().contains(query));

      return matchesStatus && matchesSearch;
    }).toList();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val),
        decoration: InputDecoration(
          hintText: 'Search by token # or dish name...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildFilterRow({
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final isSelected = selectedValue == option;
          return ChoiceChip(
            label: Text(option),
            selected: isSelected,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) => onSelected(option),
          );
        },
      ),
    );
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

    final allActiveOrders = stallOrders
        .where(
          (o) =>
              o.status.toLowerCase() != 'completed' &&
              o.status.toLowerCase() != 'cancelled',
        )
        .toList();

    final allHistoryOrders = stallOrders
        .where(
          (o) =>
              o.status.toLowerCase() == 'completed' ||
              o.status.toLowerCase() == 'cancelled',
        )
        .toList();

    final filteredActive =
        _applySearchAndFilter(allActiveOrders, _activeStatusFilter);
    final filteredHistory =
        _applySearchAndFilter(allHistoryOrders, _historyStatusFilter);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${stall.name} KDS'),
              Text(
                '${allActiveOrders.length} active ${allActiveOrders.length == 1 ? 'order' : 'orders'}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Active (${allActiveOrders.length})'),
              Tab(text: 'History (${allHistoryOrders.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: ACTIVE QUEUE WITH SEARCH + STATUS CHIPS
            Column(
              children: [
                _buildSearchBar(),
                _buildFilterRow(
                  options: const ['All', 'Placed', 'Preparing', 'Ready'],
                  selectedValue: _activeStatusFilter,
                  onSelected: (val) =>
                      setState(() => _activeStatusFilter = val),
                ),
                Expanded(
                  child: _OrderTicketList(
                    orders: filteredActive,
                    emptyTitle: allActiveOrders.isEmpty
                        ? 'No Active Kitchen Tickets'
                        : 'No Matching Orders',
                    emptySubtitle: allActiveOrders.isEmpty
                        ? 'Live orders placed by students for ${stall.name} will appear here automatically.'
                        : 'Try clearing your token search or switching the status filter.',
                    isActiveTab: true,
                    nextStatusResolver: _nextStatus,
                    nextActionResolver: _nextActionLabel,
                    statusColorResolver: _statusColor,
                  ),
                ),
              ],
            ),

            // TAB 2: ORDER HISTORY WITH SEARCH + STATUS CHIPS
            Column(
              children: [
                _buildSearchBar(),
                _buildFilterRow(
                  options: const ['All', 'Completed', 'Cancelled'],
                  selectedValue: _historyStatusFilter,
                  onSelected: (val) =>
                      setState(() => _historyStatusFilter = val),
                ),
                Expanded(
                  child: _OrderTicketList(
                    orders: filteredHistory,
                    emptyTitle: allHistoryOrders.isEmpty
                        ? 'No Completed Orders Yet'
                        : 'No Matching History',
                    emptySubtitle: allHistoryOrders.isEmpty
                        ? 'Orders you complete or cancel will be logged here.'
                        : 'Try clearing your token search or switching the status filter.',
                    isActiveTab: false,
                    nextStatusResolver: _nextStatus,
                    nextActionResolver: _nextActionLabel,
                    statusColorResolver: _statusColor,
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

class _OrderTicketList extends StatelessWidget {
  final List<CafeteriaOrder> orders;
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
                    isActiveTab
                        ? PulseBadge(
                            label: order.status.toUpperCase(),
                            color: statusColor,
                          )
                        : Container(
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
