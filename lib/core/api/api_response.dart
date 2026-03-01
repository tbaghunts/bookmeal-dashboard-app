/// Wraps the BookmealDashboardApi standard response envelope.
///
/// Success:  { "data": <T>, "success": true, "message": "optional" }
/// Paginated:{ "data": [...], "meta": {...}, "success": true }
/// Error:    { "success": false, "message": "...", "errors": { "field": [...] } }
class ApiResponse<T> {
  final T? data;
  final bool success;
  final String? message;
  final PaginationMeta? meta;

  const ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.meta,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromData,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      meta: json['meta'] != null
          ? PaginationMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
      data: json['data'] != null ? fromData(json['data']) : null,
    );
  }
}

class PaginationMeta {
  final int total;
  final int page;
  final int limit;
  final int pages;

  const PaginationMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.pages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 20,
      pages: json['pages'] as int? ?? 1,
    );
  }
}
