import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_card.dart';
import '../providers/staff_providers.dart';
import '../../data/models/staff_model.dart';
import '../../../../features/business/presentation/providers/business_providers.dart';
import '../../../../shared/widgets/no_business.dart';

class StaffListScreen extends ConsumerWidget {
  const StaffListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Guard: require a selected business
    final selectedBusiness = ref.watch(selectedBusinessProvider);
    if (selectedBusiness == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Staff')),
        body: const NoBusiness(),
      );
    }

    final staffAsync = ref.watch(staffListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () => context.push('/staff/create'),
          ),
        ],
      ),
      body: staffAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (members) {
          if (members.isEmpty) {
            return AppEmptyState(
              icon: Icons.people_outline,
              title: 'No staff members',
              subtitle: 'Add your team to get started.',
              actionLabel: 'Add Staff',
              onAction: () => context.push('/staff/create'),
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(staffListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: members.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) =>
                  _StaffCard(member: members[i]),
            ),
          );
        },
      ),
    );
  }
}

class _StaffCard extends ConsumerWidget {
  final StaffMember member;

  const _StaffCard({required this.member});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      onTap: () => context.push('/staff/${member.id}'),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 24,
            backgroundColor: _roleColor(member.role).withValues(alpha: 0.15),
            backgroundImage:
                member.photo != null ? NetworkImage(member.photo!) : null,
            child: member.photo == null
                ? Text(
                    member.name[0].toUpperCase(),
                    style: TextStyle(
                      color: _roleColor(member.role),
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.fullName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    AppBadge(
                      label: member.role.label,
                      color: _roleBadgeColor(member.role),
                    ),
                    const SizedBox(width: 6),
                    AppBadge(
                      label: member.isActive ? 'Active' : 'Inactive',
                      color: member.isActive
                          ? BadgeColor.green
                          : BadgeColor.gray,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.gray400),
        ],
      ),
    );
  }

  Color _roleColor(StaffRole role) => switch (role) {
        StaffRole.manager => AppColors.blue,
        StaffRole.chef => AppColors.warning,
        StaffRole.waiter => AppColors.success,
        StaffRole.cashier => AppColors.navy,
        StaffRole.cleaner => AppColors.gray500,
      };

  BadgeColor _roleBadgeColor(StaffRole role) => switch (role) {
        StaffRole.manager => BadgeColor.blue,
        StaffRole.chef => BadgeColor.yellow,
        StaffRole.waiter => BadgeColor.green,
        StaffRole.cashier => BadgeColor.navy,
        StaffRole.cleaner => BadgeColor.gray,
      };
}
