import 'package:dio/dio.dart';
import '../auth/auth_storage.dart';
import '../constants/api_constants.dart';

/// Attaches the JWT access token to every request that requires auth.
/// On 401 for protected endpoints, attempts a token refresh once before
/// propagating the error. Auth endpoints (login / register / refresh) are
/// excluded so a bad-credentials 401 is never mistaken for an expired token.
class AuthInterceptor extends Interceptor {
  final Dio _dio;
  final AuthStorage _storage;

  // Paths that must never trigger a token-refresh retry.
  static const _authPaths = {
    ApiConstants.login,
    ApiConstants.register,
    ApiConstants.refresh,
    ApiConstants.logout,
  };

  AuthInterceptor(this._dio, this._storage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final path = err.requestOptions.path;

    // Never intercept auth-related endpoints.
    if (_authPaths.contains(path)) {
      return handler.next(err);
    }

    if (err.response?.statusCode == 401) {
      try {
        final refreshToken = await _storage.getRefreshToken();
        if (refreshToken != null) {
          // Use a clean Dio instance to avoid re-entering this interceptor.
          final refreshDio = Dio(BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ));
          final response = await refreshDio.post(
            ApiConstants.refresh,
            data: {'refresh_token': refreshToken},
          );
          final d = response.data['data'] as Map<String, dynamic>;
          // API returns camelCase; fall back to snake_case for safety.
          final newAccess =
              (d['accessToken'] ?? d['access_token']) as String;
          final newRefresh =
              (d['refreshToken'] ?? d['refresh_token']) as String?;
          await _storage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh ?? refreshToken,
          );
          // Retry the original request with the new token.
          final retryOptions = err.requestOptions
            ..headers['Authorization'] = 'Bearer $newAccess';
          final retryResponse = await _dio.fetch(retryOptions);
          return handler.resolve(retryResponse);
        }
      } catch (_) {
        await _storage.clearTokens();
      }
    }
    handler.next(err);
  }
}
