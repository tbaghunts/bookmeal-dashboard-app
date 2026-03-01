import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../business/presentation/providers/business_providers.dart';
import '../../data/hall_repository.dart';
import '../../data/models/hall_models.dart';

final hallRepositoryProvider = Provider<HallRepository>(
  (ref) => HallRepository(ref.watch(dioProvider)),
);

// ── Halls ──────────────────────────────────────────────────────────────────────

final hallListProvider =
    AsyncNotifierProvider<HallListNotifier, List<Hall>>(
  HallListNotifier.new,
);

class HallListNotifier extends AsyncNotifier<List<Hall>> {
  @override
  Future<List<Hall>> build() async {
    final businessId = ref.watch(selectedBusinessProvider)?.id;
    return ref
        .watch(hallRepositoryProvider)
        .getHalls(businessId: businessId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final businessId = ref.read(selectedBusinessProvider)?.id;
    state = await AsyncValue.guard(
      () => ref
          .read(hallRepositoryProvider)
          .getHalls(businessId: businessId),
    );
  }

  Future<void> create(Map<String, dynamic> body) async {
    final created =
        await ref.read(hallRepositoryProvider).createHall(body);
    state = AsyncData([...state.valueOrNull ?? [], created]);
  }

  Future<void> edit(String id, Map<String, dynamic> body) async {
    final updated =
        await ref.read(hallRepositoryProvider).updateHall(id, body);
    state = AsyncData(
      state.valueOrNull?.map((h) => h.id == id ? updated : h).toList() ??
          [updated],
    );
  }

  Future<void> delete(String id) async {
    await ref.read(hallRepositoryProvider).deleteHall(id);
    state = AsyncData(
        state.valueOrNull?.where((h) => h.id != id).toList() ?? []);
  }
}

// ── Tables (per hall) ──────────────────────────────────────────────────────────

final hallTablesProvider =
    FutureProviderFamily<List<TableModel>, String>((ref, hallId) async {
  return ref.watch(hallRepositoryProvider).getTables(hallId);
});
