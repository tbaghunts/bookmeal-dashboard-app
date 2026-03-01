import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../business/presentation/providers/business_providers.dart';
import '../../data/inventory_repository.dart';
import '../../data/models/stock_item_model.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepository(ref.watch(dioProvider)),
);

final inventoryListProvider =
    AsyncNotifierProvider<InventoryListNotifier, List<StockItem>>(
  InventoryListNotifier.new,
);

class InventoryListNotifier extends AsyncNotifier<List<StockItem>> {
  @override
  Future<List<StockItem>> build() async {
    final businessId = ref.watch(selectedBusinessProvider)?.id;
    return ref
        .watch(inventoryRepositoryProvider)
        .getAll(businessId: businessId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final businessId = ref.read(selectedBusinessProvider)?.id;
    state = await AsyncValue.guard(
      () => ref
          .read(inventoryRepositoryProvider)
          .getAll(businessId: businessId),
    );
  }

  Future<void> create(Map<String, dynamic> body) async {
    final created =
        await ref.read(inventoryRepositoryProvider).create(body);
    state = AsyncData([...state.valueOrNull ?? [], created]);
  }

  Future<void> adjust(String id, double amount) async {
    final updated =
        await ref.read(inventoryRepositoryProvider).adjust(id, amount);
    state = AsyncData(
      state.valueOrNull?.map((s) => s.id == id ? updated : s).toList() ??
          [updated],
    );
  }

  Future<void> delete(String id) async {
    await ref.read(inventoryRepositoryProvider).delete(id);
    state = AsyncData(
        state.valueOrNull?.where((s) => s.id != id).toList() ?? []);
  }
}

final lowStockProvider = Provider<List<StockItem>>((ref) {
  return ref
      .watch(inventoryListProvider)
      .valueOrNull
      ?.where((s) => s.isLow)
      .toList() ?? [];
});
