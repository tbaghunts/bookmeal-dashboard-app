import 'package:dio/dio.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/api_constants.dart';
import 'models/staff_model.dart';

class StaffRepository {
  final Dio _dio;

  StaffRepository(this._dio);

  Future<List<StaffMember>> getAll({String? businessId}) =>
      ApiException.guard(() async {
        final response = await _dio.get(
          ApiConstants.staff,
          queryParameters:
              businessId != null ? {'businessId': businessId} : null,
        );
        return (response.data['data'] as List)
            .map((e) => StaffMember.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<StaffMember> getById(String id) => ApiException.guard(() async {
        final response = await _dio.get('${ApiConstants.staff}/$id');
        return StaffMember.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<StaffMember> create(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response = await _dio.post(ApiConstants.staff, data: body);
        return StaffMember.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<StaffMember> update(String id, Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.put('${ApiConstants.staff}/$id', data: body);
        return StaffMember.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> delete(String id) =>
      ApiException.guard(() => _dio.delete('${ApiConstants.staff}/$id'));
}
