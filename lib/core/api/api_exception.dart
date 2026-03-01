import 'package:dio/dio.dart';

/// A typed exception that carries a human-readable message extracted from the
/// API response body. Unlike [Exception], its [toString] returns the message
/// directly — no "Exception: " prefix — so it can be displayed in the UI
/// without any string manipulation.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  /// Extracts the `message` field from the API response body when available,
  /// falling back to Dio's own message or a generic string.
  factory ApiException.fromDio(DioException e) {
    final body = e.response?.data;
    if (body is Map) {
      final msg = body['message'] as String?;
      if (msg != null && msg.isNotEmpty) return ApiException(msg);
    }
    return ApiException(e.message ?? 'Network error. Please try again.');
  }

  /// Wraps [fn] in a try/catch that converts [DioException] → [ApiException].
  /// Use this in every repository method to guarantee readable error messages.
  static Future<T> guard<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  String toString() => message;
}
