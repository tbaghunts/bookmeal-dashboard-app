import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_card.dart';
import '../providers/inventory_providers.dart';
import '../../data/models/stock_item_model.dart';
import '../../../../features/business/presentation/providers/business_providers.dart';
import '../../../../shared/widgets/no_business.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Guard: require a selected business
    final selectedBusiness = ref.watch(selectedBusinessProvider);
    if (selectedBusiness == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inventory')),
        body: const NoBusiness(),
      );
    }

    final stockAsync = ref.watch(inventoryListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            onPressed: () =>
                ref.read(inventoryListProvider.notifier).refresh(),
          ),
        ],
      ),
      body: stockAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const AppEmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No stock items',
              subtitle: 'Add ingredients to start tracking inventory.',
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(inventoryListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) =>
                  _StockRow(item: items[i]),
            ),
          );
        },
      ),
    );
  }
}

class _StockRow extends ConsumerWidget {
  final StockItem item;

  const _StockRow({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.isLow
                  ? AppColors.error.withValues(alpha: 0.1)
                  : AppColors.gray100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: item.isLow ? AppColors.error : AppColors.gray400,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.ingredientName ?? item.ingredientId,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                ),
                Text(
                  'Threshold: ${item.threshold} ${item.unit}',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.gray400),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item.quantity} ${item.unit}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: item.isLow ? AppColors.error : AppColors.gray800,
                ),
              ),
              if (item.isLow)
                const Text(
                  'LOW STOCK',
                  style: TextStyle(
                      fontSize: 10,
                      color: AppColors.error,
                      fontWeight: FontWeight.w700),
                ),
            ],
          ),
          const SizedBox(width: 8),
          // Quick adjust button
          IconButton(
            icon: const Icon(Icons.edit_outlined,
                size: 18, color: AppColors.blue),
            onPressed: () => _showAdjustDialog(context, ref, item),
          ),
        ],
      ),
    );
  }

  void _showAdjustDialog(
      BuildContext context, WidgetRef ref, StockItem item) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Adjust Stock'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                'Current: ${item.quantity} ${item.unit}',
                style: const TextStyle(color: AppColors.gray500)),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Adjustment amount (+/-)',
                hintText: 'e.g. 10 or -5',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(ctrl.text);
              if (amount != null) {
                ref
                    .read(inventoryListProvider.notifier)
                    .adjust(item.id, amount);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Adjust'),
          ),
        ],
      ),
    );
  }
}
