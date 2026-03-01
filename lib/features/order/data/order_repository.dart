import 'package:dio/dio.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/api_constants.dart';
import 'models/order_model.dart';

class OrderRepository {
  final Dio _dio;

  OrderRepository(this._dio);

  Future<List<Order>> getOrders({
    String? businessId,
    OrderStatus? status,
  }) =>
      ApiException.guard(() async {
        final response = await _dio.get(
          ApiConstants.orders,
          queryParameters: {
            if (businessId != null) 'businessId': businessId,
            if (status != null) 'status': status.name,
          },
        );
        return (response.data['data'] as List)
            .map((e) => Order.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<Order> getOrder(String id) => ApiException.guard(() async {
        final response = await _dio.get('${ApiConstants.orders}/$id');
        return Order.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Order> createOrder(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.post(ApiConstants.orders, data: body);
        return Order.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Order> updateStatus(String id, OrderStatus status) =>
      ApiException.guard(() async {
        final response = await _dio.put(
          '${ApiConstants.orders}/$id/status',
          data: {'status': status.name},
        );
        return Order.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> deleteOrder(String id) =>
      ApiException.guard(() => _dio.delete('${ApiConstants.orders}/$id'));
}
