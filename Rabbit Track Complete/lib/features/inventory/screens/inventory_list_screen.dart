import '../../../widgets/journal_app_bar.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../models/inventory_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../widgets/common_widgets.dart';

class InventoryListScreen extends ConsumerStatefulWidget {
  const InventoryListScreen({super.key});

  @override
  ConsumerState<InventoryListScreen> createState() =>
      _InventoryListScreenState();
}

class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
  String _statusFilter = 'All';

  Color _stockColor(StockStatus s) {
    switch (s) {
      case StockStatus.inStock:
        return AppColors.success;
      case StockStatus.lowStock:
        return AppColors.warning;
      case StockStatus.outOfStock:
        return AppColors.error;
    }
  }

  String _stockLabel(StockStatus s) {
    switch (s) {
      case StockStatus.inStock:
        return 'In Stock';
      case StockStatus.lowStock:
        return 'Low Stock';
      case StockStatus.outOfStock:
        return 'Out of Stock';
    }
  }

  Future<void> _adjust(InventoryItemModel item, double delta) async {
    if (item.quantity + delta < 0) return;
    await ref
        .read(inventoryNotifierProvider.notifier)
        .adjustQuantity(item.id, delta);
  }

  Future<void> _delete(InventoryItemModel item) async {
    final confirm = await showConfirmationDialog(
      context,
      title: 'Delete ${item.name}?',
      content: 'Remove this item from farm inventory?',
    );
    if (!confirm || !mounted) return;
    final ok =
        await ref.read(inventoryNotifierProvider.notifier).deleteItem(item.id);
    if (mounted && ok) {
      showSuccessSnackbar(context, '${item.name} deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final invAsync = ref.watch(inventoryStreamProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: journalAppBar(section: 'FARM OPERATIONS', subtitle: 'Supplies and stock levels.', title: const Text('Farm Inventory')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_inventory_fab',
        onPressed: () => context.push('/inventory/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: invAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading inventory: $e')),
        data: (items) {
          final lowCount = items
              .where((i) =>
                  i.stockStatus == StockStatus.lowStock ||
                  i.stockStatus == StockStatus.outOfStock)
              .length;
          final totalValue = items.fold<double>(0, (s, i) => s + i.totalValue);

          final filtered = items.where((i) {
            if (_statusFilter == 'Low Stock') {
              return i.stockStatus == StockStatus.lowStock ||
                  i.stockStatus == StockStatus.outOfStock;
            }
            if (_statusFilter == 'Expiring') {
              return i.isExpiringSoon || i.isExpired;
            }
            return true;
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              FadeInDown(
                duration: const Duration(milliseconds: 360),
                child: Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Stock Value',
                        value: AppUtils.formatCurrency(totalValue),
                        icon: Icons.inventory_2_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Low / Empty',
                        value: '$lowCount',
                        icon: Icons.warning_amber_rounded,
                        color: lowCount > 0 ? AppColors.warning : AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: ['All', 'Low Stock', 'Expiring'].map((f) {
                  final selected = _statusFilter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(f),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color:
                            selected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _statusFilter = f),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'No inventory items',
                  subtitle: items.isEmpty
                      ? 'Add feed, vaccines, equipment and supplies to track stock.'
                      : 'No items match "$_statusFilter".',
                  buttonLabel: items.isEmpty ? 'Add Inventory Item' : null,
                  onButton:
                      items.isEmpty ? () => context.push('/inventory/add') : null,
                )
              else
                ...filtered.asMap().entries.map((entry) {
                  final item = entry.value;
                  final statusColor = _stockColor(item.stockStatus);
                  return FadeInUp(
                    delay: Duration(milliseconds: (entry.key % 6) * 45),
                    duration: const Duration(milliseconds: 340),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item.name,
                                          style: AppTextStyles.titleLarge),
                                      Text(
                                        '${item.category.displayName}'
                                        '${item.location?.isNotEmpty == true ? ' • ${item.location}' : ''}',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: _stockLabel(item.stockStatus),
                                  color: statusColor,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      size: 18, color: AppColors.textHint),
                                  onPressed: () => _delete(item),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Text(
                                  '${item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 1)} ${item.unit}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '(Min: ${item.minimumStockLevel} ${item.unit})',
                                  style: AppTextStyles.bodySmall,
                                ),
                                const Spacer(),
                                IconButton.outlined(
                                  onPressed: () => _adjust(item, -1),
                                  icon: const Icon(Icons.remove, size: 16),
                                  visualDensity: VisualDensity.compact,
                                ),
                                const SizedBox(width: 4),
                                IconButton.filled(
                                  onPressed: () => _adjust(item, 1),
                                  icon: const Icon(Icons.add, size: 16),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            if (item.isExpiringSoon || item.isExpired)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  item.isExpired
                                      ? 'Expired on ${AppUtils.formatDate(item.expiryDate!)}'
                                      : 'Expires soon: ${AppUtils.formatDate(item.expiryDate!)}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
