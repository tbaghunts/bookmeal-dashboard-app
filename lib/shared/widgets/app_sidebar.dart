import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../features/business/data/models/business_model.dart';
import '../../features/business/presentation/providers/business_providers.dart';

// ── Navigation items ───────────────────────────────────────────────────────────

class _NavItem {
  final String label;
  final IconData icon;
  final String route;

  const _NavItem(this.label, this.icon, this.route);
}

const _navItems = [
  _NavItem('Dashboard', Icons.dashboard_outlined, '/dashboard'),
  _NavItem('Orders', Icons.receipt_long_outlined, '/orders'),
  _NavItem('Menu', Icons.restaurant_menu_outlined, '/menu'),
  _NavItem('Halls', Icons.table_restaurant_outlined, '/halls'),
  _NavItem('Inventory', Icons.inventory_2_outlined, '/inventory'),
  _NavItem('Staff', Icons.people_outline, '/staff'),
  _NavItem('Businesses', Icons.business_outlined, '/businesses'),
];

// ── Sidebar ────────────────────────────────────────────────────────────────────

class AppSidebar extends ConsumerWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final user = ref.watch(authProvider).valueOrNull;

    Business? selectedBusiness;
    try {
      selectedBusiness = ref.watch(selectedBusinessProvider);
    } catch (_) {}

    return Container(
      width: 220,
      color: AppColors.navy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Logo ──────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.restaurant,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Bookmeal',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          // ── Business picker ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _BusinessPickerButton(
              business: selectedBusiness,
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20))),
                builder: (_) => const BusinessPickerSheet(),
              ),
            ),
          ),

          const SizedBox(height: 10),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 6),

          // ── Nav items ─────────────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 4),
              children: _navItems.map((item) {
                final isActive = location.startsWith(item.route);
                return _SidebarItem(
                  item: item,
                  isActive: isActive,
                  onTap: () => context.go(item.route),
                );
              }).toList(),
            ),
          ),

          const Divider(color: Colors.white12, height: 1),

          // ── Current user info ─────────────────────────────────────────────
          if (user != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: AppColors.blue.withValues(alpha: 0.45),
                    child: Text(
                      user.name.isNotEmpty
                          ? user.name[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          user.email,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // ── Logout ────────────────────────────────────────────────────────
          _SidebarItem(
            item: const _NavItem('Logout', Icons.logout_outlined, ''),
            isActive: false,
            onTap: () => ref.read(authProvider.notifier).logout(),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ── Business picker button (sidebar) ──────────────────────────────────────────

class _BusinessPickerButton extends StatelessWidget {
  final Business? business;
  final VoidCallback onTap;

  const _BusinessPickerButton(
      {required this.business, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.blue.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Icon(Icons.store_outlined,
                    color: Colors.white, size: 15),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      business?.name ?? 'Select Business',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (business != null)
                      Text(
                        business!.type,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 10),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.unfold_more,
                  color: Colors.white38, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Business picker sheet (public – reused from sidebar & mobile) ──────────────

class BusinessPickerSheet extends ConsumerWidget {
  const BusinessPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businessesAsync = ref.watch(businessListProvider);
    final selectedId = ref.watch(selectedBusinessIdProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      maxChildSize: 0.92,
      minChildSize: 0.35,
      expand: false,
      builder: (ctx, scrollCtrl) {
        return Column(
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  const Text('Select Business',
                      style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  TextButton.icon(
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('New'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      ctx.go('/businesses/create');
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Business list
            Expanded(
              child: businessesAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text(e.toString())),
                data: (businesses) {
                  if (businesses.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.business_outlined,
                              size: 48, color: Colors.grey),
                          const SizedBox(height: 12),
                          const Text('No businesses yet',
                              style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text('Create Business'),
                            onPressed: () {
                              Navigator.pop(ctx);
                              ctx.go('/businesses/create');
                            },
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: scrollCtrl,
                    itemCount: businesses.length,
                    itemBuilder: (_, i) {
                      final b = businesses[i];
                      final isSelected = b.id == selectedId ||
                          (selectedId == null && i == 0);
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade50,
                          child: Text(
                            b.name.isNotEmpty
                                ? b.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue),
                          ),
                        ),
                        title: Text(b.name),
                        subtitle: Text(b.type),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle,
                                color: Colors.blue)
                            : null,
                        onTap: () {
                          ref
                              .read(selectedBusinessIdProvider.notifier)
                              .state = b.id;
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Sidebar nav item ───────────────────────────────────────────────────────────

class _SidebarItem extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: isActive
            ? AppColors.blue.withValues(alpha: 0.25)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  color: isActive ? Colors.white : Colors.white54,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  item.label,
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.white70,
                    fontSize: 14,
                    fontWeight:
                        isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
