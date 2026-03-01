import 'package:dio/dio.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/api_constants.dart';
import 'models/hall_models.dart';

class HallRepository {
  final Dio _dio;

  HallRepository(this._dio);

  // ── Halls ──────────────────────────────────────────────────────────────

  Future<List<Hall>> getHalls({String? businessId}) =>
      ApiException.guard(() async {
        final response = await _dio.get(
          ApiConstants.halls,
          queryParameters:
              businessId != null ? {'businessId': businessId} : null,
        );
        return (response.data['data'] as List)
            .map((e) => Hall.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<Hall> getHall(String id) => ApiException.guard(() async {
        final response = await _dio.get('${ApiConstants.halls}/$id');
        return Hall.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Hall> createHall(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response = await _dio.post(ApiConstants.halls, data: body);
        return Hall.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Hall> updateHall(String id, Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.put('${ApiConstants.halls}/$id', data: body);
        return Hall.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> deleteHall(String id) =>
      ApiException.guard(() => _dio.delete('${ApiConstants.halls}/$id'));

  Future<void> saveLayout(String hallId, Map<String, dynamic> layout) =>
      ApiException.guard(() =>
          _dio.put('${ApiConstants.halls}/$hallId/layout', data: layout));

  // ── Tables ─────────────────────────────────────────────────────────────

  Future<List<TableModel>> getTables(String hallId) =>
      ApiException.guard(() async {
        final response =
            await _dio.get('${ApiConstants.halls}/$hallId/tables');
        return (response.data['data'] as List)
            .map((e) => TableModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<TableModel> createTable(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response = await _dio.post(ApiConstants.tables, data: body);
        return TableModel.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<TableModel> updateTable(String id, Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.put('${ApiConstants.tables}/$id', data: body);
        return TableModel.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> deleteTable(String id) =>
      ApiException.guard(() => _dio.delete('${ApiConstants.tables}/$id'));

  // ── Hall Objects ───────────────────────────────────────────────────────

  Future<List<HallObject>> getHallObjects(String hallId) =>
      ApiException.guard(() async {
        final response =
            await _dio.get('${ApiConstants.halls}/$hallId/objects');
        return (response.data['data'] as List)
            .map((e) => HallObject.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<HallObject> createHallObject(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.post(ApiConstants.hallObjects, data: body);
        return HallObject.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<HallObject> updateHallObject(
          String id, Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.put('${ApiConstants.hallObjects}/$id', data: body);
        return HallObject.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> deleteHallObject(String id) => ApiException.guard(
      () => _dio.delete('${ApiConstants.hallObjects}/$id'));
}
