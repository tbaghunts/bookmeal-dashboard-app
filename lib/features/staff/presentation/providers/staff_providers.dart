import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../business/presentation/providers/business_providers.dart';
import '../../data/staff_repository.dart';
import '../../data/models/staff_model.dart';

final staffRepositoryProvider = Provider<StaffRepository>(
  (ref) => StaffRepository(ref.watch(dioProvider)),
);

final staffListProvider =
    AsyncNotifierProvider<StaffListNotifier, List<StaffMember>>(
  StaffListNotifier.new,
);

class StaffListNotifier extends AsyncNotifier<List<StaffMember>> {
  @override
  Future<List<StaffMember>> build() async {
    final businessId = ref.watch(selectedBusinessProvider)?.id;
    return ref
        .watch(staffRepositoryProvider)
        .getAll(businessId: businessId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final businessId = ref.read(selectedBusinessProvider)?.id;
    state = await AsyncValue.guard(
      () => ref
          .read(staffRepositoryProvider)
          .getAll(businessId: businessId),
    );
  }

  Future<void> create(Map<String, dynamic> body) async {
    final created =
        await ref.read(staffRepositoryProvider).create(body);
    state = AsyncData([...state.valueOrNull ?? [], created]);
  }

  Future<void> edit(String id, Map<String, dynamic> body) async {
    final updated =
        await ref.read(staffRepositoryProvider).update(id, body);
    state = AsyncData(
      state.valueOrNull?.map((s) => s.id == id ? updated : s).toList() ??
          [updated],
    );
  }

  Future<void> delete(String id) async {
    await ref.read(staffRepositoryProvider).delete(id);
    state = AsyncData(
        state.valueOrNull?.where((s) => s.id != id).toList() ?? []);
  }
}
