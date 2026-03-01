import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_card.dart';
import '../providers/business_providers.dart';
import '../../data/models/business_model.dart';

class BusinessListScreen extends ConsumerWidget {
  const BusinessListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businessesAsync = ref.watch(businessListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Businesses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/businesses/create'),
          ),
        ],
      ),
      body: businessesAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (businesses) {
          if (businesses.isEmpty) {
            return AppEmptyState(
              icon: Icons.business_outlined,
              title: 'No businesses yet',
              subtitle: 'Add your first business to get started.',
              actionLabel: 'Add Business',
              onAction: () => context.push('/businesses/create'),
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(businessListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: businesses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) =>
                  _BusinessCard(business: businesses[i]),
            ),
          );
        },
      ),
    );
  }
}

class _BusinessCard extends ConsumerWidget {
  final Business business;

  const _BusinessCard({required this.business});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected =
        ref.watch(selectedBusinessIdProvider) == business.id;

    return AppCard(
      onTap: () {
        ref.read(selectedBusinessIdProvider.notifier).state =
            business.id;
        context.push('/businesses/${business.id}');
      },
      child: Row(
        children: [
          // Logo / avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: business.logo != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(business.logo!,
                        fit: BoxFit.cover),
                  )
                : const Icon(Icons.business_outlined,
                    color: AppColors.blue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        business.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.blue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Active',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.blue,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${business.type} · ${business.currency}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.gray500),
                ),
                if (business.city != null)
                  Text(
                    business.city!,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.gray400),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.gray400),
        ],
      ),
    );
  }
}
