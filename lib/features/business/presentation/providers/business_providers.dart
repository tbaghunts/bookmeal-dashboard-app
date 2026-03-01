import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../data/business_repository.dart';
import '../../data/models/business_model.dart';

final businessRepositoryProvider = Provider<BusinessRepository>(
  (ref) => BusinessRepository(ref.watch(dioProvider)),
);

// ── List ───────────────────────────────────────────────────────────────────────

final businessListProvider =
    AsyncNotifierProvider<BusinessListNotifier, List<Business>>(
  BusinessListNotifier.new,
);

class BusinessListNotifier extends AsyncNotifier<List<Business>> {
  @override
  Future<List<Business>> build() async {
    return ref.watch(businessRepositoryProvider).getAll();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(businessRepositoryProvider).getAll(),
    );
  }

  Future<void> create(Map<String, dynamic> body) async {
    final created =
        await ref.read(businessRepositoryProvider).create(body);
    state = AsyncData([...state.valueOrNull ?? [], created]);
  }

  Future<void> edit(String id, Map<String, dynamic> body) async {
    final updated =
        await ref.read(businessRepositoryProvider).update(id, body);
    state = AsyncData(
      state.valueOrNull
              ?.map((b) => b.id == id ? updated : b)
              .toList() ??
          [updated],
    );
  }

  Future<void> delete(String id) async {
    await ref.read(businessRepositoryProvider).delete(id);
    state = AsyncData(
      state.valueOrNull?.where((b) => b.id != id).toList() ?? [],
    );
  }
}

// ── Selected business (persisted across screens) ──────────────────────────────

final selectedBusinessIdProvider =
    StateProvider<String?>((ref) => null);

final selectedBusinessProvider = Provider<Business?>((ref) {
  final id = ref.watch(selectedBusinessIdProvider);
  final businesses = ref.watch(businessListProvider).valueOrNull ?? [];
  if (businesses.isEmpty) return null;
  if (id == null) return businesses.first;
  return businesses.firstWhere((b) => b.id == id,
      orElse: () => businesses.first);
});
