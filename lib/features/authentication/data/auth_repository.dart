import 'package:dio/dio.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_storage.dart';
import '../../../core/constants/api_constants.dart';
import 'models/auth_models.dart';

class AuthRepository {
  final Dio _dio;
  final AuthStorage _storage;

  AuthRepository(this._dio, this._storage);

  Future<AuthUser> login(LoginRequest request) =>
      ApiException.guard(() async {
        final response = await _dio.post(
          ApiConstants.login,
          data: request.toJson(),
        );
        final data = response.data['data'] as Map<String, dynamic>;
        final tokens = AuthTokens.fromJson(data);
        await _storage.saveTokens(
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
        );
        return AuthUser.fromJson(data['user'] as Map<String, dynamic>);
      });

  Future<AuthUser> register(RegisterRequest request) =>
      ApiException.guard(() async {
        final response = await _dio.post(
          ApiConstants.register,
          data: request.toJson(),
        );
        final data = response.data['data'] as Map<String, dynamic>;
        final tokens = AuthTokens.fromJson(data);
        await _storage.saveTokens(
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
        );
        return AuthUser.fromJson(data['user'] as Map<String, dynamic>);
      });

  Future<AuthUser> me() => ApiException.guard(() async {
        final response = await _dio.get(ApiConstants.me);
        return AuthUser.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> logout() async {
    try {
      await _dio.post(ApiConstants.logout);
    } on DioException catch (_) {
      // Ignore logout API errors — always clear local tokens.
    } finally {
      await _storage.clearTokens();
    }
  }

  Future<bool> isAuthenticated() => _storage.hasTokens();
}
