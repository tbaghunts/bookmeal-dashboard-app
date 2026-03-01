import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import '../theme/app_theme.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/business/presentation/screens/business_list_screen.dart';
import '../../features/business/presentation/screens/business_form_screen.dart';
import '../../features/business/presentation/providers/business_providers.dart';
import '../../features/menu/presentation/screens/menu_screen.dart';
import '../../features/menu/presentation/screens/dish_form_screen.dart';
import '../../features/hall/presentation/screens/hall_list_screen.dart';
import '../../features/hall/presentation/screens/hall_detail_screen.dart';
import '../../features/order/presentation/screens/order_list_screen.dart';
import '../../features/order/presentation/screens/order_create_screen.dart';
import '../../features/order/presentation/screens/order_kanban_screen.dart';
import '../../features/inventory/presentation/screens/inventory_screen.dart';
import '../../features/staff/presentation/screens/staff_list_screen.dart';
import '../../features/staff/presentation/screens/staff_form_screen.dart';
import '../../shared/widgets/app_sidebar.dart';

// ── Shell (sidebar + bottom-nav wrapper) ──────────────────────────────────────

class _AppShell extends ConsumerWidget {
  final Widget child;

  const _AppShell({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = MediaQuery.of(context).size.width >= 700;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            const AppSidebar(),
            Expanded(child: child),
          ],
        ),
      );
    }
    return _MobileShell(child: child);
  }
}

// ── Mobile shell ──────────────────────────────────────────────────────────────

class _MobileShell extends ConsumerWidget {
  final Widget child;

  const _MobileShell({required this.child});

  static const _items = [
    BottomNavigationBarItem(
        icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
    BottomNavigationBarItem(
        icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
    BottomNavigationBarItem(
        icon: Icon(Icons.restaurant_menu_outlined), label: 'Menu'),
    BottomNavigationBarItem(
        icon: Icon(Icons.table_restaurant_outlined), label: 'Halls'),
    BottomNavigationBarItem(
        icon: Icon(Icons.person_outline), label: 'Account'),
  ];

  static const _routes = [
    '/dashboard',
    '/orders',
    '/menu',
    '/halls',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    int index = _routes.indexWhere((r) => location.startsWith(r));
    if (index < 0) index = 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: index,
        onTap: (i) {
          if (i == 4) {
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(20))),
              builder: (_) => const _MobileAccountSheet(),
            );
          } else {
            GoRouter.of(context).go(_routes[i]);
          }
        },
        items: _items,
      ),
    );
  }
}

// ── Mobile account sheet ───────────────────────────────────────────────────────

class _MobileAccountSheet extends ConsumerWidget {
  const _MobileAccountSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;
    final businessesAsync = ref.watch(businessListProvider);
    final selectedId = ref.watch(selectedBusinessIdProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.60,
      maxChildSize: 0.92,
      minChildSize: 0.35,
      expand: false,
      builder: (ctx, scrollCtrl) {
        // Build business tiles inline so we never need `Expanded` inside
        // a Column — the whole sheet is one scrollable ListView.
        final businessTiles = businessesAsync.when<List<Widget>>(
          loading: () => [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          error: (e, _) => [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(e.toString(),
                  style: const TextStyle(color: Colors.red)),
            ),
          ],
          data: (businesses) {
            if (businesses.isEmpty) {
              return [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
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
                ),
              ];
            }

            return List.generate(businesses.length, (i) {
              final b = businesses[i];
              final isSelected =
                  b.id == selectedId || (selectedId == null && i == 0);

              return Dismissible(
                key: ValueKey(b.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) async =>
                    await showDialog<bool>(
                      context: ctx,
                      builder: (dCtx) => AlertDialog(
                        title: const Text('Delete Business'),
                        content: Text(
                            'Delete "${b.name}"? This cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dCtx, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                backgroundColor: Colors.red),
                            onPressed: () => Navigator.pop(dCtx, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ) ??
                    false,
                onDismissed: (_) =>
                    ref.read(businessListProvider.notifier).delete(b.id),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red.shade50,
                  child:
                      const Icon(Icons.delete_outline, color: Colors.red),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade50,
                    child: Text(
                      b.name.isNotEmpty ? b.name[0].toUpperCase() : '?',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue),
                    ),
                  ),
                  title: Text(b.name),
                  subtitle: Text(b.type),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isSelected)
                        const Icon(Icons.check_circle,
                            color: Colors.blue, size: 20),
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit_outlined,
                            size: 18, color: Colors.grey),
                        onPressed: () {
                          Navigator.pop(ctx);
                          ctx.go('/businesses/${b.id}');
                        },
                      ),
                    ],
                  ),
                  onTap: () {
                    ref
                        .read(selectedBusinessIdProvider.notifier)
                        .state = b.id;
                    Navigator.pop(ctx);
                  },
                ),
              );
            });
          },
        );

        return ListView(
          controller: scrollCtrl,
          children: [
            // ── Handle ────────────────────────────────────────────────
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // ── User info ─────────────────────────────────────────────
            if (user != null) ...[
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor:
                          AppColors.blue.withValues(alpha: 0.12),
                      child: Text(
                        user.name.isNotEmpty
                            ? user.name[0].toUpperCase()
                            : 'U',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.blue),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                          Text(user.email,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
            ],

            // ── Pages ─────────────────────────────────────────────────
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text('Pages',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15)),
            ),
            _SheetNavTile(
              icon: Icons.inventory_2_outlined,
              label: 'Inventory',
              onTap: () {
                Navigator.pop(ctx);
                ctx.go('/inventory');
              },
            ),
            _SheetNavTile(
              icon: Icons.people_outline,
              label: 'Staff',
              onTap: () {
                Navigator.pop(ctx);
                ctx.go('/staff');
              },
            ),
            const Divider(height: 1),

            // ── Business section ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Row(
                children: [
                  const Text('Business',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15)),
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

            // Business tiles (inline — no Expanded needed)
            ...businessTiles,

            // ── Logout ────────────────────────────────────────────────
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout_outlined, color: Colors.red),
              title: const Text('Logout',
                  style: TextStyle(
                      color: Colors.red, fontWeight: FontWeight.w500)),
              onTap: () => ref.read(authProvider.notifier).logout(),
            ),
            SizedBox(
                height: MediaQuery.of(ctx).padding.bottom + 8),
          ],
        );
      },
    );
  }
}

// ── Router definition ──────────────────────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      // Read auth state at redirect-evaluation time (not at router-creation time).
      final authState = ref.read(authProvider);
      final isLoggedIn = authState.valueOrNull != null;
      final isLoading = authState.isLoading;
      final goingToAuth = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (isLoading) return null;
      if (!isLoggedIn && !goingToAuth) return '/login';
      if (isLoggedIn && goingToAuth) return '/dashboard';
      return null;
    },
    routes: [
      // ── Public auth routes (no shell) ──────────────────────────────
      GoRoute(
        path: '/login',
        builder: (_, _s) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _s) => const RegisterScreen(),
      ),

      // ── Protected shell routes ─────────────────────────────────────
      ShellRoute(
        builder: (_, _s, child) => _AppShell(child: child),
        routes: [
          // Dashboard
          GoRoute(
            path: '/dashboard',
            builder: (_, _s) => const DashboardScreen(),
          ),

          // Businesses
          GoRoute(
            path: '/businesses',
            builder: (_, _s) => const BusinessListScreen(),
            routes: [
              GoRoute(
                path: 'create',
                builder: (_, _s) =>
                    const BusinessFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (_, s) => BusinessFormScreen(
                    businessId: s.pathParameters['id']),
              ),
            ],
          ),

          // Orders
          GoRoute(
            path: '/orders',
            builder: (_, _s) => const OrderListScreen(),
            routes: [
              GoRoute(
                path: 'create',
                builder: (_, _s) => const OrderCreateScreen(),
              ),
              GoRoute(
                path: 'kanban',
                builder: (_, _s) => const OrderKanbanScreen(),
              ),
            ],
          ),

          // Menu
          GoRoute(
            path: '/menu',
            builder: (_, _s) => const MenuScreen(),
            routes: [
              GoRoute(
                path: 'dish/create',
                builder: (_, _s) => const DishFormScreen(),
              ),
              GoRoute(
                path: 'dish/:id',
                builder: (_, s) =>
                    DishFormScreen(dishId: s.pathParameters['id']),
              ),
              GoRoute(
                path: 'categories/create',
                builder: (_, _s) =>
                    const _PlaceholderScreen('Create Category'),
              ),
              GoRoute(
                path: 'categories/:id',
                builder: (_, s) => _PlaceholderScreen(
                    'Category ${s.pathParameters['id']}'),
              ),
              GoRoute(
                path: 'ingredients/create',
                builder: (_, _s) =>
                    const _PlaceholderScreen('Create Ingredient'),
              ),
              GoRoute(
                path: 'ingredients/:id',
                builder: (_, s) => _PlaceholderScreen(
                    'Ingredient ${s.pathParameters['id']}'),
              ),
            ],
          ),

          // Halls
          GoRoute(
            path: '/halls',
            builder: (_, _s) => const HallListScreen(),
            routes: [
              GoRoute(
                path: 'create',
                builder: (_, _s) =>
                    const _PlaceholderScreen('Create Hall'),
              ),
              GoRoute(
                path: ':id',
                builder: (_, s) =>
                    HallDetailScreen(hallId: s.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'editor',
                    builder: (_, s) => _PlaceholderScreen(
                        'Hall Editor — ${s.pathParameters['id']}'),
                  ),
                  GoRoute(
                    path: 'edit',
                    builder: (_, s) => _PlaceholderScreen(
                        'Edit Hall ${s.pathParameters['id']}'),
                  ),
                ],
              ),
            ],
          ),

          // Inventory
          GoRoute(
            path: '/inventory',
            builder: (_, _s) => const InventoryScreen(),
          ),

          // Staff
          GoRoute(
            path: '/staff',
            builder: (_, _s) => const StaffListScreen(),
            routes: [
              GoRoute(
                path: 'create',
                builder: (_, _s) => const StaffFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (_, s) =>
                    StaffFormScreen(staffId: s.pathParameters['id']),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (_, s) => Scaffold(
      body: Center(child: Text('Page not found: ${s.error}')),
    ),
  );

  return router;
});

/// Compact nav tile used inside the mobile account sheet.
class _SheetNavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SheetNavTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.gray600),
      title: Text(label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      trailing:
          const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
      onTap: onTap,
    );
  }
}

/// Placeholder for routes not yet fully implemented.
class _PlaceholderScreen extends StatelessWidget {
  final String title;

  const _PlaceholderScreen(this.title);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.construction_outlined,
                size: 48, color: Color(0xFF9CA3AF)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            const Text('Coming soon',
                style:
                    TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),
          ],
        ),
      ),
    );
  }
}
