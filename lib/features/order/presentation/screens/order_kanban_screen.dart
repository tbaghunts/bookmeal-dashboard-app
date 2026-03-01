import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/order_providers.dart';
import '../../data/models/order_model.dart';

/// Kanban board view — one column per active order status.
class OrderKanbanScreen extends ConsumerWidget {
  const OrderKanbanScreen({super.key});

  static const _activeStatuses = [
    OrderStatus.pending,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.delivering,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byStatus = ref.watch(ordersByStatusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders Kanban'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            onPressed: () => ref.read(orderListProvider.notifier).refresh(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(orderListProvider.notifier).refresh(),
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(12),
          children: _activeStatuses.map((status) {
            final orders = byStatus[status] ?? [];
            return _KanbanColumn(status: status, orders: orders);
          }).toList(),
        ),
      ),
    );
  }
}

class _KanbanColumn extends ConsumerWidget {
  final OrderStatus status;
  final List<Order> orders;

  const _KanbanColumn({required this.status, required this.orders});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _columnColor(status);

    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Column header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              border: Border.all(
                  color: color.withValues(alpha: 0.3), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  status.label,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 13),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${orders.length}',
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          // Cards
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(12)),
                border: Border(
                  left: BorderSide(
                      color: color.withValues(alpha: 0.3), width: 1),
                  right: BorderSide(
                      color: color.withValues(alpha: 0.3), width: 1),
                  bottom: BorderSide(
                      color: color.withValues(alpha: 0.3), width: 1),
                ),
              ),
              child: orders.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('No orders',
                            style: TextStyle(
                                color: AppColors.gray400, fontSize: 13)),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(8),
                      itemCount: orders.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) => _KanbanCard(
                        order: orders[i],
                        statusColor: color,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Color _columnColor(OrderStatus s) => switch (s) {
        OrderStatus.pending => AppColors.warning,
        OrderStatus.preparing => AppColors.blue,
        OrderStatus.ready => AppColors.success,
        OrderStatus.delivering => const Color(0xFF8B5CF6), // purple
        _ => AppColors.gray500,
      };
}

class _KanbanCard extends ConsumerWidget {
  final Order order;
  final Color statusColor;

  const _KanbanCard({required this.order, required this.statusColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = _nextStatus(order.status);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: AppColors.gray200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color:
                        statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Table #${order.tableNumber}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: statusColor),
                  ),
                ),
                const Spacer(),
                Text(
                  '\$${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Items
            ...order.items.take(3).map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: [
                      Text(
                        '${item.quantity}× ',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.blue),
                      ),
                      Expanded(
                        child: Text(
                          item.dishName,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )),
            if (order.items.length > 3)
              Text(
                '+ ${order.items.length - 3} more',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.gray400),
              ),

            // Time
            const SizedBox(height: 6),
            Text(
              _formatTime(order.placedAt),
              style: const TextStyle(
                  fontSize: 10, color: AppColors.gray400),
            ),

            // Action button
            if (next != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    textStyle: const TextStyle(fontSize: 11),
                    side:
                        BorderSide(color: statusColor.withValues(alpha: 0.5)),
                    foregroundColor: statusColor,
                  ),
                  onPressed: () => ref
                      .read(orderListProvider.notifier)
                      .updateStatus(order.id, next),
                  child: Text('→ ${next.label}'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  OrderStatus? _nextStatus(OrderStatus current) => switch (current) {
        OrderStatus.pending => OrderStatus.preparing,
        OrderStatus.preparing => OrderStatus.ready,
        OrderStatus.ready => OrderStatus.delivering,
        OrderStatus.delivering => OrderStatus.delivered,
        _ => null,
      };

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${dt.day}/${dt.month}';
    } catch (_) {
      return iso;
    }
  }
}
