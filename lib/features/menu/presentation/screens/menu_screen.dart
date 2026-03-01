import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../providers/menu_providers.dart';
import '../../data/models/menu_models.dart';
import '../../../../features/business/presentation/providers/business_providers.dart';
import '../../../../shared/widgets/no_business.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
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
        appBar: AppBar(title: const Text('Menu')),
        body: const NoBusiness(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Dishes'),
            Tab(text: 'Categories'),
            Tab(text: 'Ingredients'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          switch (_tabs.index) {
            case 0:
              context.push('/menu/dish/create');
            case 1:
              context.push('/menu/categories/create');
            case 2:
              context.push('/menu/ingredients/create');
          }
        },
        child: const Icon(Icons.add),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          _DishesTab(),
          _CategoriesTab(),
          _IngredientsTab(),
        ],
      ),
    );
  }
}

// ── Dishes ─────────────────────────────────────────────────────────────────────

class _DishesTab extends ConsumerWidget {
  const _DishesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dishesAsync = ref.watch(dishListProvider);

    return dishesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (dishes) {
        if (dishes.isEmpty) {
          return const AppEmptyState(
            icon: Icons.restaurant_menu_outlined,
            title: 'No dishes yet',
            subtitle: 'Tap + to add your first dish.',
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.read(dishListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: dishes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _DishTile(dish: dishes[i]),
          ),
        );
      },
    );
  }
}

class _DishTile extends ConsumerWidget {
  final Dish dish;

  const _DishTile({required this.dish});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      onTap: () => context.push('/menu/dish/${dish.id}'),
      child: Row(
        children: [
          // Image or placeholder
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: dish.images != null && dish.images!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(dish.images!.first,
                        fit: BoxFit.cover),
                  )
                : const Icon(Icons.fastfood_outlined,
                    color: AppColors.gray400),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dish.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  '\$${dish.effectivePrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: AppColors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ],
            ),
          ),
          AppBadge(
            label: dish.isAvailable ? 'Available' : 'Hidden',
            color: dish.isAvailable ? BadgeColor.green : BadgeColor.gray,
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, color: AppColors.gray400),
        ],
      ),
    );
  }
}

// ── Categories ─────────────────────────────────────────────────────────────────

class _CategoriesTab extends ConsumerWidget {
  const _CategoriesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoryListProvider);

    return catsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (cats) {
        if (cats.isEmpty) {
          return const AppEmptyState(
            icon: Icons.category_outlined,
            title: 'No categories yet',
            subtitle: 'Tap + to add a category.',
          );
        }
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(categoryListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cats.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _CategoryTile(category: cats[i]),
          ),
        );
      },
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  final Category category;

  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color dotColor;
    try {
      final hex =
          category.color.replaceFirst('#', '');
      dotColor = Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      dotColor = AppColors.blue;
    }

    return AppCard(
      onTap: () => context.push('/menu/categories/${category.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(category.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          const Icon(Icons.chevron_right, color: AppColors.gray400),
        ],
      ),
    );
  }
}

// ── Ingredients ────────────────────────────────────────────────────────────────

class _IngredientsTab extends ConsumerWidget {
  const _IngredientsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ingAsync = ref.watch(ingredientListProvider);

    return ingAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (ings) {
        if (ings.isEmpty) {
          return const AppEmptyState(
            icon: Icons.eco_outlined,
            title: 'No ingredients yet',
            subtitle: 'Tap + to add an ingredient.',
          );
        }
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(ingredientListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: ings.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => AppCard(
              onTap: () =>
                  context.push('/menu/ingredients/${ings[i].id}'),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.eco_outlined,
                      color: AppColors.success, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ings[i].name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                        Text(ings[i].unit,
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.gray500)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      color: AppColors.gray400),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
