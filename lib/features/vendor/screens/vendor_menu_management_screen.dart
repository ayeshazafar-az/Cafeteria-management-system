import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/cafeteria_data_provider.dart';

class VendorMenuManagementScreen extends StatelessWidget {
  const VendorMenuManagementScreen({super.key});

  void _showDishSheet(
    BuildContext context,
    CafeteriaStall stall, {
    CafeteriaMenuItem? existingItem,
  }) {
    final isEditing = existingItem != null;
    final formKey = GlobalKey<FormState>();
    final nameController =
        TextEditingController(text: existingItem?.name ?? '');
    final descController =
        TextEditingController(text: existingItem?.description ?? '');
    final priceController = TextEditingController(
      text: existingItem != null ? existingItem.price.toStringAsFixed(0) : '',
    );
    final prepController = TextEditingController(
      text: (existingItem?.prepMinutes ?? 10).toString(),
    );

    const categories = [
      'Burgers',
      'Desi',
      'Snacks & Sides',
      'Tea & Coffee',
      'Drinks',
    ];

    String selectedCategory =
        existingItem != null && categories.contains(existingItem.category)
            ? existingItem.category
            : 'Burgers';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isEditing
                              ? Icons.edit_rounded
                              : Icons.restaurant_menu_rounded,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEditing
                                ? 'Edit Dish Details'
                                : 'Add Dish to ${stall.name}',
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
                    TextFormField(
                      controller: nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Dish Name',
                        hintText: 'e.g. Zinger Burger, Chicken Biryani',
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Enter dish name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                      ),
                      items: categories
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedCategory = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Price (PKR)',
                              hintText: '350',
                            ),
                            validator: (val) {
                              final parsed = double.tryParse(val ?? '');
                              if (parsed == null || parsed <= 0) {
                                return 'Enter valid price';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: prepController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Prep Time (mins)',
                              hintText: '10',
                            ),
                            validator: (val) {
                              final parsed = int.tryParse(val ?? '');
                              if (parsed == null || parsed <= 0) {
                                return 'Enter valid mins';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description / Ingredients',
                        hintText: 'Short summary for students',
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      icon: Icon(
                        isEditing ? Icons.save_rounded : Icons.add_rounded,
                      ),
                      label: Text(
                        isEditing ? 'Save Changes' : 'Save Dish to Menu',
                      ),
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;

                        final dataProvider =
                            context.read<CafeteriaDataProvider>();

                        if (isEditing) {
                          await dataProvider.updateMenuItem(
                            itemId: existingItem.id,
                            name: nameController.text,
                            description: descController.text,
                            category: selectedCategory,
                            price: double.parse(priceController.text.trim()),
                            prepMinutes: int.parse(prepController.text.trim()),
                          );
                        } else {
                          await dataProvider.addMenuItem(
                            stallId: stall.id,
                            stallName: stall.name,
                            name: nameController.text,
                            description: descController.text,
                            category: selectedCategory,
                            price: double.parse(priceController.text.trim()),
                            prepMinutes: int.parse(prepController.text.trim()),
                          );
                        }

                        if (!sheetContext.mounted) return;
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isEditing
                                  ? 'Updated "${nameController.text.trim()}".'
                                  : 'Added "${nameController.text.trim()}" to ${stall.name}.',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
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
    final currentUser = dataProvider.currentUser;
    final stall = currentUser != null
        ? dataProvider.getStallForOwner(currentUser.id)
        : null;

    if (stall == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Menu Management')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No cafeteria stall is linked to this account. Register as a Vendor with your stall details to manage a menu.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final stallItems = dataProvider.getMenuForStall(stall.id);
    final isApproved = stall.status == 'approved';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${stall.name} Menu'),
            Text(
              '${stallItems.length} ${stallItems.length == 1 ? 'dish' : 'dishes'} • Status: ${stall.status.toUpperCase()}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDishSheet(context, stall),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Dish'),
      ),
      body: Column(
        children: [
          if (!isApproved)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade700),
              ),
              child: Row(
                children: [
                  Icon(Icons.hourglass_top_rounded, color: Colors.amber.shade800),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      stall.status == 'pending'
                          ? 'Your stall is awaiting Super Admin approval. You can build your menu now—it will go live to students once approved.'
                          : 'Your stall is currently suspended by Super Admin.',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: stallItems.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.restaurant_menu_outlined,
                            size: 56,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Your Menu is Empty',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap "Add Dish" below to publish your first real item for campus students.',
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
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: stallItems.length,
                    itemBuilder: (context, index) {
                      final item = stallItems[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            item.name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Chip(
                                          label: Text(
                                            item.category,
                                            style:
                                                const TextStyle(fontSize: 11),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                    if (item.description.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        item.description,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                    const SizedBox(height: 6),
                                    Text(
                                      'PKR ${item.price.toStringAsFixed(0)} • ~${item.prepMinutes} mins prep',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.inStock ? 'In Stock' : 'Sold Out',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: item.inStock
                                              ? Colors.green.shade700
                                              : Colors.red.shade700,
                                        ),
                                      ),
                                      Switch(
                                        value: item.inStock,
                                        onChanged: (val) => context
                                            .read<CafeteriaDataProvider>()
                                            .toggleMenuItemStock(item.id, val),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Edit Dish',
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          size: 20,
                                        ),
                                        onPressed: () => _showDishSheet(
                                          context,
                                          stall,
                                          existingItem: item,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete Dish',
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        onPressed: () => context
                                            .read<CafeteriaDataProvider>()
                                            .deleteMenuItem(item.id),
                                      ),
                                    ],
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
    );
  }
}
