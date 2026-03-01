import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../business/presentation/providers/business_providers.dart';
import '../../data/menu_repository.dart';
import '../../data/models/menu_models.dart';

final menuRepositoryProvider = Provider<MenuRepository>(
  (ref) => MenuRepository(ref.watch(dioProvider)),
);

// ── Categories ─────────────────────────────────────────────────────────────────

final categoryListProvider =
    AsyncNotifierProvider<CategoryListNotifier, List<Category>>(
  CategoryListNotifier.new,
);

class CategoryListNotifier extends AsyncNotifier<List<Category>> {
  @override
  Future<List<Category>> build() async {
    final businessId =
        ref.watch(selectedBusinessProvider)?.id;
    return ref
        .watch(menuRepositoryProvider)
        .getCategories(businessId: businessId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final businessId = ref.read(selectedBusinessProvider)?.id;
    state = await AsyncValue.guard(
      () => ref
          .read(menuRepositoryProvider)
          .getCategories(businessId: businessId),
    );
  }

  Future<void> create(Map<String, dynamic> body) async {
    final created =
        await ref.read(menuRepositoryProvider).createCategory(body);
    state = AsyncData([...state.valueOrNull ?? [], created]);
  }

  Future<void> edit(String id, Map<String, dynamic> body) async {
    final updated =
        await ref.read(menuRepositoryProvider).updateCategory(id, body);
    state = AsyncData(
      state.valueOrNull?.map((c) => c.id == id ? updated : c).toList() ??
          [updated],
    );
  }

  Future<void> delete(String id) async {
    await ref.read(menuRepositoryProvider).deleteCategory(id);
    state = AsyncData(
        state.valueOrNull?.where((c) => c.id != id).toList() ?? []);
  }
}

// ── Dishes ─────────────────────────────────────────────────────────────────────

final dishListProvider =
    AsyncNotifierProvider<DishListNotifier, List<Dish>>(
  DishListNotifier.new,
);

class DishListNotifier extends AsyncNotifier<List<Dish>> {
  @override
  Future<List<Dish>> build() async {
    final businessId = ref.watch(selectedBusinessProvider)?.id;
    return ref
        .watch(menuRepositoryProvider)
        .getDishes(businessId: businessId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final businessId = ref.read(selectedBusinessProvider)?.id;
    state = await AsyncValue.guard(
      () =>
          ref.read(menuRepositoryProvider).getDishes(businessId: businessId),
    );
  }

  Future<void> create(Map<String, dynamic> body) async {
    final created =
        await ref.read(menuRepositoryProvider).createDish(body);
    state = AsyncData([...state.valueOrNull ?? [], created]);
  }

  Future<void> edit(String id, Map<String, dynamic> body) async {
    final updated =
        await ref.read(menuRepositoryProvider).updateDish(id, body);
    state = AsyncData(
      state.valueOrNull?.map((d) => d.id == id ? updated : d).toList() ??
          [updated],
    );
  }

  Future<void> delete(String id) async {
    await ref.read(menuRepositoryProvider).deleteDish(id);
    state = AsyncData(
        state.valueOrNull?.where((d) => d.id != id).toList() ?? []);
  }
}

// ── Ingredients ────────────────────────────────────────────────────────────────

final ingredientListProvider =
    AsyncNotifierProvider<IngredientListNotifier, List<Ingredient>>(
  IngredientListNotifier.new,
);

class IngredientListNotifier extends AsyncNotifier<List<Ingredient>> {
  @override
  Future<List<Ingredient>> build() async {
    final businessId = ref.watch(selectedBusinessProvider)?.id;
    return ref
        .watch(menuRepositoryProvider)
        .getIngredients(businessId: businessId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final businessId = ref.read(selectedBusinessProvider)?.id;
    state = await AsyncValue.guard(
      () => ref
          .read(menuRepositoryProvider)
          .getIngredients(businessId: businessId),
    );
  }

  Future<void> create(Map<String, dynamic> body) async {
    final created =
        await ref.read(menuRepositoryProvider).createIngredient(body);
    state = AsyncData([...state.valueOrNull ?? [], created]);
  }

  Future<void> edit(String id, Map<String, dynamic> body) async {
    final updated =
        await ref.read(menuRepositoryProvider).updateIngredient(id, body);
    state = AsyncData(
      state.valueOrNull?.map((i) => i.id == id ? updated : i).toList() ??
          [updated],
    );
  }

  Future<void> delete(String id) async {
    await ref.read(menuRepositoryProvider).deleteIngredient(id);
    state = AsyncData(
        state.valueOrNull?.where((i) => i.id != id).toList() ?? []);
  }
}
