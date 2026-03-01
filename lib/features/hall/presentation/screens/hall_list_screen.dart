import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_card.dart';
import '../providers/hall_providers.dart';
import '../../data/models/hall_models.dart';
import '../../../../features/business/presentation/providers/business_providers.dart';
import '../../../../shared/widgets/no_business.dart';

class HallListScreen extends ConsumerWidget {
  const HallListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Guard: require a selected business
    final selectedBusiness = ref.watch(selectedBusinessProvider);
    if (selectedBusiness == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Halls')),
        body: const NoBusiness(),
      );
    }

    final hallsAsync = ref.watch(hallListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Halls'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/halls/create'),
          ),
        ],
      ),
      body: hallsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (halls) {
          if (halls.isEmpty) {
            return AppEmptyState(
              icon: Icons.table_restaurant_outlined,
              title: 'No halls yet',
              subtitle: 'Add a hall to manage your dining areas.',
              actionLabel: 'Add Hall',
              onAction: () => context.push('/halls/create'),
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(hallListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: halls.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _HallCard(hall: halls[i]),
            ),
          );
        },
      ),
    );
  }
}

class _HallCard extends ConsumerWidget {
  final Hall hall;

  const _HallCard({required this.hall});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tablesAsync = ref.watch(hallTablesProvider(hall.id));

    return AppCard(
      onTap: () => context.push('/halls/${hall.id}'),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.navy.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.table_restaurant_outlined,
                color: AppColors.navy),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hall.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 2),
                tablesAsync.when(
                  loading: () => const Text('Loading tables...',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.gray400)),
                  error: (_, __) => const Text('—',
                      style: TextStyle(fontSize: 12)),
                  data: (tables) => Text(
                    '${tables.length} table${tables.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.gray500),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.grid_view_outlined,
                    size: 18, color: AppColors.blue),
                tooltip: 'Open Editor',
                onPressed: () =>
                    context.push('/halls/${hall.id}/editor'),
              ),
              const Icon(Icons.chevron_right,
                  color: AppColors.gray400),
            ],
          ),
        ],
      ),
    );
  }
}
