import 'package:dio/dio.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/api_constants.dart';
import 'models/stock_item_model.dart';

class InventoryRepository {
  final Dio _dio;

  InventoryRepository(this._dio);

  Future<List<StockItem>> getAll({String? businessId}) =>
      ApiException.guard(() async {
        final response = await _dio.get(
          ApiConstants.inventory,
          queryParameters:
              businessId != null ? {'businessId': businessId} : null,
        );
        return (response.data['data'] as List)
            .map((e) => StockItem.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<List<StockItem>> getLowStock({String? businessId}) =>
      ApiException.guard(() async {
        final response = await _dio.get(
          ApiConstants.inventoryLow,
          queryParameters:
              businessId != null ? {'businessId': businessId} : null,
        );
        return (response.data['data'] as List)
            .map((e) => StockItem.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<StockItem> create(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.post(ApiConstants.inventory, data: body);
        return StockItem.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<StockItem> update(String id, Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.put('${ApiConstants.inventory}/$id', data: body);
        return StockItem.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<StockItem> adjust(String id, double amount) =>
      ApiException.guard(() async {
        final response = await _dio.post(
          '${ApiConstants.inventory}/$id/adjust',
          data: {'amount': amount},
        );
        return StockItem.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> delete(String id) => ApiException.guard(
      () => _dio.delete('${ApiConstants.inventory}/$id'));
}
