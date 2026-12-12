import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/cafeteria_data_provider.dart';
import '../../../core/providers/cart_provider.dart';
import '../../../core/providers/favorites_provider.dart';
import '../widgets/dish_customization_sheet.dart';
import '../widgets/floating_cart_bar.dart';

class StudentGlobalSearchScreen extends StatefulWidget {
  const StudentGlobalSearchScreen({super.key});

  @override
  State<StudentGlobalSearchScreen> createState() =>
      _StudentGlobalSearchScreenState();
}

class _StudentGlobalSearchScreenState extends State<StudentGlobalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _inStockOnly = false;
  String _sortBy = 'Default';

  final List<String> _categories = const [
    'All',
    'Burgers',
    'Desi',
    'Snacks & Sides',
    'Tea & Coffee',
    'Drinks',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCustomizationOrAdd(
    BuildContext context,
    CafeteriaMenuItem item,
  ) {
    final cartProvider = context.read<CartProvider>();
    final dishMap = {
      'id': item.id,
      'name': item.name,
      'description': item.description,
      'shopId': item.stallId,
      'shopName': item.stallName,
      'category': item.category,
      'price': item.price,
      'prepMinutes': item.prepMinutes,
      'inStock': item.inStock,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DishCustomizationSheet(
        dish: dishMap,
        onAddToCart: ({
          required String customizedName,
          required double finalUnitPrice,
          required int quantity,
        }) {
          final currentShopId = cartProvider.currentShopId;
          if (currentShopId != null &&
              currentShopId != item.stallId &&
              cartProvider.items.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Cart switched to ${item.stallName} (single-stall order rule).',
                ),
              ),
            );
          }

          for (int i = 0; i < quantity; i++) {
            cartProvider.addItem(
              shopId: item.stallId,
              shopName: item.stallName,
              itemId: '${item.id}_${customizedName.hashCode}',
              name: customizedName,
              price: finalUnitPrice,
            );
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Added $quantity x $customizedName to cart'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final dataProvider = context.watch<CafeteriaDataProvider>();
    final favoritesProvider = context.watch<FavoritesProvider>();
    final studentUser = dataProvider.currentUser;

    // Real dishes belonging exclusively to Super Admin-approved stalls
    final allLiveItems = dataProvider.liveStudentMenuItems;

    final filteredItems = allLiveItems.where((item) {
      final matchesQuery = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.stallName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;

      final matchesStock = !_inStockOnly || item.inStock;

      return matchesQuery && matchesCategory && matchesStock;
    }).toList();

    if (_sortBy == 'Price: Low to High') {
      filteredItems.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortBy == 'Price: High to Low') {
      filteredItems.sort((a, b) => b.price.compareTo(a.price));
    } else if (_sortBy == 'Fastest Prep') {
      filteredItems.sort((a, b) => a.prepMinutes.compareTo(b.prepMinutes));
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 108, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Explore Campus Menu',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        studentUser != null
                            ? 'Welcome, ${studentUser.fullName} • ${dataProvider.approvedStalls.length} approved ${dataProvider.approvedStalls.length == 1 ? 'stall' : 'stalls'} live'
                            : '${dataProvider.approvedStalls.length} approved stalls live',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search dishes or approved stalls...',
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
                ),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedCategory = cat);
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('In Stock Only'),
                        selected: _inStockOnly,
                        onSelected: (val) =>
                            setState(() => _inStockOnly = val),
                      ),
                      const Spacer(),
                      DropdownButton<String>(
                        value: _sortBy,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(
                            value: 'Default',
                            child: Text('Sort: Default'),
                          ),
                          DropdownMenuItem(
                            value: 'Price: Low to High',
                            child: Text('Price: Low to High'),
                          ),
                          DropdownMenuItem(
                            value: 'Price: High to Low',
                            child: Text('Price: High to Low'),
                          ),
                          DropdownMenuItem(
                            value: 'Fastest Prep',
                            child: Text('Fastest Prep'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _sortBy = val);
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: allLiveItems.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.store_mall_directory_outlined,
                                  size: 60,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No Live Dishes Available Yet',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Dishes will appear here once a registered Vendor stall is approved by Super Admin and adds items to its menu.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : filteredItems.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  'No dishes match your current search or filters.',
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 8, 16, 100),
                              itemCount: filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                final isFav =
                                    favoritesProvider.isFavorite(item.id);

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: primaryColor
                                                          .withValues(
                                                        alpha: 0.1,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        6,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      item.stallName,
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: primaryColor,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '~${item.prepMinutes}m',
                                                    style: theme
                                                        .textTheme.bodySmall,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                item.name,
                                                style: theme
                                                    .textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              if (item.description.isNotEmpty)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    top: 4,
                                                  ),
                                                  child: Text(
                                                    item.description,
                                                    style: theme
                                                        .textTheme.bodySmall,
                                                  ),
                                                ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'PKR ${item.price.toStringAsFixed(0)}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                  color: primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              tooltip: isFav
                                                  ? 'Remove Favorite'
                                                  : 'Save Favorite',
                                              icon: Icon(
                                                isFav
                                                    ? Icons.favorite_rounded
                                                    : Icons
                                                        .favorite_border_rounded,
                                                color: isFav
                                                    ? Colors.red
                                                    : theme.colorScheme
                                                        .onSurfaceVariant,
                                              ),
                                              onPressed: () {
                                                favoritesProvider
                                                    .toggleFavorite(
                                                  FavoriteDish(
                                                    id: item.id,
                                                    name: item.name,
                                                    description:
                                                        item.description,
                                                    shopId: item.stallId,
                                                    shopName: item.stallName,
                                                    category: item.category,
                                                    price: item.price,
                                                    prepMinutes:
                                                        item.prepMinutes,
                                                  ),
                                                );
                                              },
                                            ),
                                            const SizedBox(height: 6),
                                            ElevatedButton(
                                              onPressed: item.inStock
                                                  ? () =>
                                                      _openCustomizationOrAdd(
                                                        context,
                                                        item,
                                                      )
                                                  : null,
                                              child: Text(
                                                item.inStock
                                                    ? '+ Add'
                                                    : 'Sold Out',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingCartBar(),
            ),
          ],
        ),
      ),
    );
  }
}
