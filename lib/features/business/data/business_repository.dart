import '../../../core/api/api_exception.dart';
import '../../../core/constants/api_constants.dart';
import 'package:dio/dio.dart';
import 'models/business_model.dart';

class BusinessRepository {
  final Dio _dio;

  BusinessRepository(this._dio);

  Future<List<Business>> getAll() => ApiException.guard(() async {
        final response = await _dio.get(ApiConstants.businesses);
        return (response.data['data'] as List)
            .map((e) => Business.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<Business> getById(String id) => ApiException.guard(() async {
        final response =
            await _dio.get('${ApiConstants.businesses}/$id');
        return Business.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Business> create(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.post(ApiConstants.businesses, data: body);
        return Business.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Business> update(String id, Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.put('${ApiConstants.businesses}/$id', data: body);
        return Business.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> delete(String id) =>
      ApiException.guard(() => _dio.delete('${ApiConstants.businesses}/$id'));
}
