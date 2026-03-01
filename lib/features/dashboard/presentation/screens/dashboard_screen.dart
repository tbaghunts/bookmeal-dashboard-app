import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../order/presentation/providers/order_providers.dart';
import '../../../inventory/presentation/providers/inventory_providers.dart';
import '../../../order/data/models/order_model.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(orderListProvider);
    final lowStock = ref.watch(lowStockProvider);

    return Scaffold(
      backgroundColor: AppColors.gray100,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            onPressed: () {
              ref.read(orderListProvider.notifier).refresh();
              ref.read(inventoryListProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body: ordersAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (orders) {
          final pending = orders
              .where((o) => o.status == OrderStatus.pending)
              .length;
          final preparing = orders
              .where((o) => o.status == OrderStatus.preparing)
              .length;
          final ready =
              orders.where((o) => o.status == OrderStatus.ready).length;
          final todayRevenue = orders
              .where((o) =>
                  o.status == OrderStatus.paid ||
                  o.status == OrderStatus.delivered)
              .fold<double>(0, (sum, o) => sum + o.total);

          return RefreshIndicator(
            onRefresh: () async {
              await ref.read(orderListProvider.notifier).refresh();
              await ref.read(inventoryListProvider.notifier).refresh();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ── Stats ─────────────────────────────────────────────
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    StatCard(
                      title: 'Total Orders',
                      value: orders.length.toString(),
                      icon: Icons.receipt_long_outlined,
                      iconColor: AppColors.blue,
                    ),
                    StatCard(
                      title: "Today's Revenue",
                      value: '\$${todayRevenue.toStringAsFixed(2)}',
                      icon: Icons.attach_money,
                      iconColor: AppColors.success,
                    ),
                    StatCard(
                      title: 'Pending',
                      value: pending.toString(),
                      icon: Icons.hourglass_empty,
                      iconColor: AppColors.warning,
                    ),
                    StatCard(
                      title: 'Low Stock Items',
                      value: lowStock.length.toString(),
                      icon: Icons.inventory_2_outlined,
                      iconColor: AppColors.error,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Order Status Overview ──────────────────────────────
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order Status Overview',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatusPill('Pending', pending, AppColors.warning),
                          _StatusPill(
                              'Preparing', preparing, AppColors.blue),
                          _StatusPill('Ready', ready, AppColors.success),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Recent Orders ─────────────────────────────────────
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recent Orders',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (orders.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text('No orders yet',
                                style: TextStyle(
                                    color: AppColors.gray400)),
                          ),
                        )
                      else
                        ...orders.take(5).map(
                              (order) => _OrderRow(order: order),
                            ),
                    ],
                  ),
                ),

                // ── Low Stock Alert ───────────────────────────────────
                if (lowStock.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.warning_amber_outlined,
                                color: AppColors.warning, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'Low Stock Alert (${lowStock.length})',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...lowStock.take(5).map(
                              (item) => Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 4),
                                child: Row(
                                  children: [
                                    const Icon(Icons.circle,
                                        size: 6, color: AppColors.warning),
                                    const SizedBox(width: 8),
                                    Text(
                                        item.ingredientName ??
                                            item.ingredientId,
                                        style: const TextStyle(
                                            fontSize: 13)),
                                    const Spacer(),
                                    Text(
                                        '${item.quantity} ${item.unit}',
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: AppColors.error,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatusPill(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: AppColors.gray500)),
      ],
    );
  }
}

class _OrderRow extends StatelessWidget {
  final Order order;

  const _OrderRow({required this.order});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Table #${order.tableNumber}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13)),
              Text('${order.items.length} items',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.gray500)),
            ],
          ),
          const Spacer(),
          AppBadge(
            label: order.status.label,
            color: orderStatusBadgeColor(order.status.name),
          ),
          const SizedBox(width: 10),
          Text('\$${order.total.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}
