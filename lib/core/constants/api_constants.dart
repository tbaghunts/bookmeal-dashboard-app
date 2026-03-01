import 'dart:io' show Platform;

/// Base URL and path constants for BookmealDashboardApi.
class ApiConstants {
  ApiConstants._();

  /// Resolves the API base URL for the current runtime environment.
  ///
  /// • iOS Simulator  → localhost works (traffic routes to the Mac).
  /// • Android Emulator → 10.0.2.2 is the special alias for the host machine.
  /// • Physical device → set [_deviceHost] to your Mac's LAN IP, e.g.
  ///   '192.168.1.42', and run `php artisan serve --host 0.0.0.0` on the API.
  static const String _port = '80';
  static const String _deviceHost = 'localhost'; // ← replace with Mac LAN IP when testing on device

  static String get baseUrl {
    if (Platform.isAndroid) {
      // Android emulator maps host loopback to 10.0.2.2
      return 'http://10.0.2.2:$_port/api/v1';
    }
    // iOS Simulator shares the host network stack; physical iOS device needs
    // the Mac's actual LAN IP set in _deviceHost above.
    return 'http://$_deviceHost:$_port/api/v1';
  }

  // ── Auth ──────────────────────────────────────────────────────────────
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // ── Business ──────────────────────────────────────────────────────────
  static const String businesses = '/businesses';

  // ── Menu ──────────────────────────────────────────────────────────────
  static const String dishes = '/dishes';
  static const String categories = '/categories';
  static const String ingredients = '/ingredients';

  // ── Hall ──────────────────────────────────────────────────────────────
  static const String halls = '/halls';
  static const String tables = '/tables';
  static const String hallObjects = '/hall-objects';

  // ── Order ─────────────────────────────────────────────────────────────
  static const String orders = '/orders';
  static const String customerOrder = '/orders/customer';

  // ── Inventory ─────────────────────────────────────────────────────────
  static const String inventory = '/inventory';
  static const String inventoryLow = '/inventory/low';

  // ── Staff ─────────────────────────────────────────────────────────────
  static const String staff = '/staff';

  // ── Public Menu ───────────────────────────────────────────────────────
  static const String publicMenu = '/menu/public';

  // ── Upload ────────────────────────────────────────────────────────────
  static const String uploadImage = '/upload/image';

  // ── Events (SSE) ──────────────────────────────────────────────────────
  static const String eventsConfig = '/events/config';
}
