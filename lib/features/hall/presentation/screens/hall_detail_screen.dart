import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../providers/hall_providers.dart';
import '../../data/models/hall_models.dart';

class HallDetailScreen extends ConsumerWidget {
  final String hallId;

  const HallDetailScreen({super.key, required this.hallId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hallsAsync = ref.watch(hallListProvider);
    final tablesAsync = ref.watch(hallTablesProvider(hallId));

    final hall = hallsAsync.valueOrNull
        ?.firstWhere((h) => h.id == hallId, orElse: () => throw '');

    return Scaffold(
      appBar: AppBar(
        title: Text(hall?.name ?? 'Hall'),
        actions: [
          IconButton(
            icon: const Icon(Icons.grid_view_outlined),
            tooltip: 'Open Editor',
            onPressed: () => context.push('/halls/$hallId/editor'),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Hall',
            onPressed: () =>
                context.push('/halls/$hallId/edit'),
          ),
        ],
      ),
      body: tablesAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (tables) {
          if (tables.isEmpty) {
            return AppEmptyState(
              icon: Icons.table_restaurant_outlined,
              title: 'No tables yet',
              subtitle: 'Use the hall editor to add tables.',
              actionLabel: 'Open Editor',
              onAction: () =>
                  context.push('/halls/$hallId/editor'),
            );
          }

          final available =
              tables.where((t) => t.status == 'available').length;
          final occupied =
              tables.where((t) => t.status == 'occupied').length;
          final reserved =
              tables.where((t) => t.status == 'reserved').length;

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(hallTablesProvider(hallId));
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ── Summary bar ─────────────────────────────────────
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatusCount(
                          'Available', available, AppColors.success),
                        _Divider(),
                        _StatusCount(
                            'Occupied', occupied, AppColors.error),
                        _Divider(),
                        _StatusCount(
                            'Reserved', reserved, AppColors.warning),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Table grid ──────────────────────────────────────
                Text(
                  '${tables.length} Tables',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.gray500),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: tables.length,
                  itemBuilder: (_, i) =>
                      _TableCard(table: tables[i], hallId: hallId),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusCount extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatusCount(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.gray500)),
        ],
      );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 32,
        color: AppColors.gray200,
      );
}

class _TableCard extends ConsumerWidget {
  final TableModel table;
  final String hallId;

  const _TableCard({required this.table, required this.hallId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _statusColor(table.status);

    return InkWell(
      onTap: () => _showTableActions(context, ref),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              table.shape == 'circle' || table.shape == 'oval'
                  ? Icons.circle_outlined
                  : Icons.rectangle_outlined,
              color: color,
              size: 28,
            ),
            const SizedBox(height: 6),
            Text(
              '#${table.number}',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: color),
            ),
            const SizedBox(height: 2),
            Text(
              '${table.seats} seats',
              style: const TextStyle(
                  fontSize: 10, color: AppColors.gray500),
            ),
            const SizedBox(height: 4),
            AppBadge(
              label: _capitalize(table.status),
              color: tableStatusBadgeColor(table.status),
            ),
          ],
        ),
      ),
    );
  }

  void _showTableActions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _TableActionsSheet(table: table, ref: ref),
    );
  }

  Color _statusColor(String status) => switch (status) {
        'available' => AppColors.success,
        'occupied' => AppColors.error,
        'reserved' => AppColors.warning,
        _ => AppColors.gray400,
      };

  String _capitalize(String s) =>
      s[0].toUpperCase() + s.substring(1);
}

class _TableActionsSheet extends ConsumerWidget {
  final TableModel table;
  final WidgetRef ref;

  const _TableActionsSheet({required this.table, required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Table #${table.number}',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text('${table.seats} seats · ${table.shape}',
                style: const TextStyle(color: AppColors.gray500)),
            const SizedBox(height: 16),
            const Text('Change Status',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.gray600,
                    fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['available', 'occupied', 'reserved'].map((s) {
                final isCurrent = table.status == s;
                return ActionChip(
                  label: Text(s[0].toUpperCase() + s.substring(1)),
                  backgroundColor: isCurrent
                      ? _statusColor(s).withValues(alpha: 0.15)
                      : null,
                  side: BorderSide(
                      color: isCurrent
                          ? _statusColor(s)
                          : AppColors.gray200),
                  labelStyle: TextStyle(
                      color: isCurrent ? _statusColor(s) : null),
                  onPressed: isCurrent
                      ? null
                      : () {
                          ref.read(hallRepositoryProvider).updateTable(
                              table.id, {'status': s});
                          ref.invalidate(
                              hallTablesProvider(table.hallId));
                          Navigator.pop(context);
                        },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) => switch (status) {
        'available' => AppColors.success,
        'occupied' => AppColors.error,
        'reserved' => AppColors.warning,
        _ => AppColors.gray400,
      };
}
