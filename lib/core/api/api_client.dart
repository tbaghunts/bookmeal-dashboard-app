import 'package:dio/dio.dart';
import '../auth/auth_storage.dart';
import '../constants/api_constants.dart';
import 'api_interceptors.dart';

/// Singleton Dio client pre-configured for BookmealDashboardApi.
class ApiClient {
  ApiClient._();

  static Dio create(AuthStorage storage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(dio, storage),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
      ),
    ]);

    return dio;
  }
}
