import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_card.dart';
import '../providers/order_providers.dart';
import '../../data/models/order_model.dart';
import '../../../../features/business/presentation/providers/business_providers.dart';
import '../../../../shared/widgets/no_business.dart';

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  static const _statusTabs = [
    'All',
    'Pending',
    'Preparing',
    'Ready',
    'Delivered',
    'Paid',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: _statusTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Guard: require a selected business
    final selectedBusiness = ref.watch(selectedBusinessProvider);
    if (selectedBusiness == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Orders')),
        body: const NoBusiness(),
      );
    }

    final ordersAsync = ref.watch(orderListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'New Order',
            onPressed: () => context.push('/orders/create'),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: _statusTabs.map((s) => Tab(text: s)).toList(),
        ),
      ),
      body: ordersAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (orders) {
          return TabBarView(
            controller: _tabs,
            children: _statusTabs.map((tab) {
              final filtered = tab == 'All'
                  ? orders
                  : orders
                      .where((o) =>
                          o.status.label.toLowerCase() ==
                          tab.toLowerCase())
                      .toList();

              if (filtered.isEmpty) {
                return AppEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No $tab orders',
                );
              }
              return RefreshIndicator(
                onRefresh: () =>
                    ref.read(orderListProvider.notifier).refresh(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: 12),
                  itemBuilder: (_, i) =>
                      _OrderCard(order: filtered[i]),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  final Order order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Table #${order.tableNumber}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const Spacer(),
              AppBadge(
                label: order.status.label,
                color: orderStatusBadgeColor(order.status.name),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${order.items.length} item${order.items.length == 1 ? '' : 's'} · \$${order.total.toStringAsFixed(2)}',
            style: const TextStyle(
                fontSize: 13, color: AppColors.gray500),
          ),
          if (order.customerName != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                order.customerName!,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.gray400),
              ),
            ),
          const SizedBox(height: 12),
          // Items list
          ...order.items.take(3).map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    children: [
                      Text('${item.quantity}×',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: AppColors.blue)),
                      const SizedBox(width: 4),
                      Expanded(
                          child: Text(item.dishName,
                              style: const TextStyle(fontSize: 12))),
                      Text(
                          '\$${(item.unitPrice * item.quantity).toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.gray600)),
                    ],
                  ),
                ),
              ),
          if (order.items.length > 3)
            Text(
              '+ ${order.items.length - 3} more...',
              style: const TextStyle(
                  fontSize: 11, color: AppColors.gray400),
            ),
          const SizedBox(height: 10),
          // Quick status actions
          _StatusActions(order: order),
        ],
      ),
    );
  }
}

class _StatusActions extends ConsumerWidget {
  final Order order;

  const _StatusActions({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nextStatus = _nextStatus(order.status);
    if (nextStatus == null) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            textStyle: const TextStyle(fontSize: 12),
          ),
          onPressed: () => ref
              .read(orderListProvider.notifier)
              .updateStatus(order.id, nextStatus),
          child: Text('Mark as ${nextStatus.label}'),
        ),
      ],
    );
  }

  OrderStatus? _nextStatus(OrderStatus current) => switch (current) {
        OrderStatus.pending => OrderStatus.preparing,
        OrderStatus.preparing => OrderStatus.ready,
        OrderStatus.ready => OrderStatus.delivered,
        OrderStatus.delivered => OrderStatus.paid,
        _ => null,
      };
}
