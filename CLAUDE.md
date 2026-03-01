# CLAUDE.md

This file provides guidance to Claude Code when working with the **Bookmeal Dashboard Flutter** app.

## Commands

```bash
# Install dependencies
flutter pub get

# Run the app (pick a device first: flutter devices)
flutter run

# Run on a specific device
flutter run -d <device-id>

# Build
flutter build apk          # Android
flutter build ios          # iOS (requires Xcode)
flutter build web          # Web

# Code generation (Riverpod / JSON serializable)
dart run build_runner build --delete-conflicting-outputs
dart run build_runner watch --delete-conflicting-outputs

# Analyze & format
flutter analyze
dart format lib/
```

## Architecture

**Feature-Driven Development (FDD)** — one directory per feature, mirroring the `BookmealDashboardApi` feature structure.

```
lib/
  core/
    api/          Dio client, interceptors, response envelope
    auth/         AuthStorage (SecureStorage), AuthProvider (Riverpod)
    router/       GoRouter definition + shell layout
    theme/        AppTheme, AppColors
    constants/    ApiConstants (base URL + all endpoints)
  features/
    authentication/   Login/Register screens, AuthRepository
    business/         Business list/detail screens, BusinessRepository
    menu/             Dishes, Categories, Ingredients — MenuRepository
    hall/             Hall list, editor, tables — HallRepository
    order/            Order list (tabs), kanban — OrderRepository
    inventory/        Stock table with adjust dialog — InventoryRepository
    staff/            Staff list/detail — StaffRepository
    dashboard/        Stats + recent orders overview
  shared/
    widgets/      AppButton, AppCard, StatCard, AppBadge, AppEmptyState, AppSidebar
    utils/        (format helpers)
  main.dart       ProviderScope → BookmealApp → GoRouter
```

Each feature follows:
```
feature/
  data/
    models/          Plain Dart model classes with fromJson/toJson
    *_repository.dart  Dio-based API calls
  presentation/
    providers/       Riverpod AsyncNotifier providers
    screens/         Flutter Screens (ConsumerWidget / ConsumerStatefulWidget)
```

## State Management

**Riverpod** (`flutter_riverpod` ^2.6). All domain state uses `AsyncNotifierProvider`.

- `authProvider` — current `AuthUser?`, handles login/logout/register
- `businessListProvider` — list + CRUD; `selectedBusinessIdProvider` tracks active business
- `dishListProvider`, `categoryListProvider`, `ingredientListProvider` — scoped to selected business
- `hallListProvider`, `hallTablesProvider(hallId)` — hall + tables
- `orderListProvider`, `ordersByStatusProvider` — orders + kanban grouping
- `inventoryListProvider`, `lowStockProvider` — stock with low-stock derived state
- `staffListProvider` — staff members

## Navigation

**GoRouter** with a `ShellRoute` wrapping all authenticated routes.

- Mobile (< 700 px): `BottomNavigationBar` shell
- Tablet/Desktop (≥ 700 px): `AppSidebar` (navy sidebar) + content

| Route | Screen |
|-------|--------|
| `/login` | LoginScreen |
| `/dashboard` | DashboardScreen |
| `/businesses` | BusinessListScreen |
| `/orders` | OrderListScreen (tab per status) |
| `/menu` | MenuScreen (Dishes / Categories / Ingredients tabs) |
| `/halls` | HallListScreen |
| `/inventory` | InventoryScreen |
| `/staff` | StaffListScreen |

## Auth

JWT tokens stored in `flutter_secure_storage`. `AuthInterceptor` (Dio) attaches the `Bearer` token and silently refreshes on 401. `GoRouter` redirect guards all `/dashboard/*` routes — unauthenticated users are sent to `/login`.

## API

Connects to **BookmealDashboardApi** (Laravel 12 + JWT).

Base URL: `http://localhost:8000/api` — change in `lib/core/constants/api_constants.dart`.

Response envelope:
```json
{ "data": <T>, "success": true }                              // single
{ "data": [...], "meta": { "total", "page", "limit", "pages" }, "success": true }  // list
{ "success": false, "message": "...", "errors": {} }           // error
```

## Theme

Mirrors the Nuxt dashboard theme (`tailwind.config.ts`):
- `AppColors.navy` / `navyLight` — sidebar
- `AppColors.blue` — primary
- `AppColors.success/warning/error` — semantic
- Responsive breakpoint: `700 px` (sidebar vs bottom-nav)

## Adding a new Feature

1. Create `lib/features/<name>/data/models/<name>_model.dart`
2. Create `lib/features/<name>/data/<name>_repository.dart`
3. Create `lib/features/<name>/presentation/providers/<name>_providers.dart`
4. Create `lib/features/<name>/presentation/screens/<name>_screen.dart`
5. Register route in `lib/core/router/app_router.dart`
6. Add nav item to `lib/shared/widgets/app_sidebar.dart`
