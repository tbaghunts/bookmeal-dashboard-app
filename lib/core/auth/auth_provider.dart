import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../api/api_client.dart';
import 'auth_storage.dart';
import '../../features/authentication/data/models/auth_models.dart';
import '../../features/authentication/data/auth_repository.dart';

// ── Infrastructure providers ───────────────────────────────────────────────────

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(),
);

final authStorageProvider = Provider<AuthStorage>(
  (ref) => AuthStorage(ref.watch(secureStorageProvider)),
);

final dioProvider = Provider<Dio>(
  (ref) => ApiClient.create(ref.watch(authStorageProvider)),
);

// ── Auth repository ────────────────────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(dioProvider),
    ref.watch(authStorageProvider),
  ),
);

// ── Auth state ─────────────────────────────────────────────────────────────────

class AuthNotifier extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    final repo = ref.watch(authRepositoryProvider);
    final hasToken = await repo.isAuthenticated();
    if (!hasToken) return null;
    try {
      return await repo.me();
    } catch (_) {
      return null;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .login(LoginRequest(email: email, password: password)),
    );
  }

  Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).register(
            RegisterRequest(
              name: name,
              email: email,
              password: password,
              passwordConfirmation: password,
            ),
          ),
    );
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthUser?>(
  AuthNotifier.new,
);

/// Simple bool convenience provider — true when user is authenticated.
final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authProvider).valueOrNull != null,
);
