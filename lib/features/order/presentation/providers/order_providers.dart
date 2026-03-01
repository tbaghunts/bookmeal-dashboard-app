import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../business/presentation/providers/business_providers.dart';
import '../../data/order_repository.dart';
import '../../data/models/order_model.dart';

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => OrderRepository(ref.watch(dioProvider)),
);

// ── Order list ─────────────────────────────────────────────────────────────────

final orderListProvider =
    AsyncNotifierProvider<OrderListNotifier, List<Order>>(
  OrderListNotifier.new,
);

class OrderListNotifier extends AsyncNotifier<List<Order>> {
  @override
  Future<List<Order>> build() async {
    final businessId = ref.watch(selectedBusinessProvider)?.id;
    return ref
        .watch(orderRepositoryProvider)
        .getOrders(businessId: businessId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final businessId = ref.read(selectedBusinessProvider)?.id;
    state = await AsyncValue.guard(
      () => ref
          .read(orderRepositoryProvider)
          .getOrders(businessId: businessId),
    );
  }

  Future<void> create(Map<String, dynamic> body) async {
    final created =
        await ref.read(orderRepositoryProvider).createOrder(body);
    state = AsyncData([created, ...state.valueOrNull ?? []]);
  }

  Future<void> updateStatus(String id, OrderStatus status) async {
    final updated =
        await ref.read(orderRepositoryProvider).updateStatus(id, status);
    state = AsyncData(
      state.valueOrNull?.map((o) => o.id == id ? updated : o).toList() ??
          [updated],
    );
  }

  Future<void> delete(String id) async {
    await ref.read(orderRepositoryProvider).deleteOrder(id);
    state = AsyncData(
        state.valueOrNull?.where((o) => o.id != id).toList() ?? []);
  }
}

/// Groups orders by status — used by the Kanban view.
final ordersByStatusProvider =
    Provider<Map<OrderStatus, List<Order>>>((ref) {
  final orders = ref.watch(orderListProvider).valueOrNull ?? [];
  final Map<OrderStatus, List<Order>> grouped = {};
  for (final status in OrderStatus.values) {
    grouped[status] = orders.where((o) => o.status == status).toList();
  }
  return grouped;
});
