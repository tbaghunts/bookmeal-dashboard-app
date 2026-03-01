import 'package:dio/dio.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/api_constants.dart';
import 'models/menu_models.dart';

class MenuRepository {
  final Dio _dio;

  MenuRepository(this._dio);

  // ── Categories ─────────────────────────────────────────────────────────

  Future<List<Category>> getCategories({String? businessId}) =>
      ApiException.guard(() async {
        final response = await _dio.get(
          ApiConstants.categories,
          queryParameters:
              businessId != null ? {'businessId': businessId} : null,
        );
        return (response.data['data'] as List)
            .map((e) => Category.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<Category> createCategory(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.post(ApiConstants.categories, data: body);
        return Category.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Category> updateCategory(String id, Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.put('${ApiConstants.categories}/$id', data: body);
        return Category.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> deleteCategory(String id) => ApiException.guard(
      () => _dio.delete('${ApiConstants.categories}/$id'));

  // ── Ingredients ────────────────────────────────────────────────────────

  Future<List<Ingredient>> getIngredients({String? businessId}) =>
      ApiException.guard(() async {
        final response = await _dio.get(
          ApiConstants.ingredients,
          queryParameters:
              businessId != null ? {'businessId': businessId} : null,
        );
        return (response.data['data'] as List)
            .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<Ingredient> createIngredient(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.post(ApiConstants.ingredients, data: body);
        return Ingredient.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Ingredient> updateIngredient(
          String id, Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.put('${ApiConstants.ingredients}/$id', data: body);
        return Ingredient.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> deleteIngredient(String id) => ApiException.guard(
      () => _dio.delete('${ApiConstants.ingredients}/$id'));

  // ── Dishes ─────────────────────────────────────────────────────────────

  Future<List<Dish>> getDishes({String? businessId}) =>
      ApiException.guard(() async {
        final response = await _dio.get(
          ApiConstants.dishes,
          queryParameters:
              businessId != null ? {'businessId': businessId} : null,
        );
        return (response.data['data'] as List)
            .map((e) => Dish.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<Dish> getDish(String id) => ApiException.guard(() async {
        final response = await _dio.get('${ApiConstants.dishes}/$id');
        return Dish.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Dish> createDish(Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.post(ApiConstants.dishes, data: body);
        return Dish.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<Dish> updateDish(String id, Map<String, dynamic> body) =>
      ApiException.guard(() async {
        final response =
            await _dio.put('${ApiConstants.dishes}/$id', data: body);
        return Dish.fromJson(
            response.data['data'] as Map<String, dynamic>);
      });

  Future<void> deleteDish(String id) =>
      ApiException.guard(() => _dio.delete('${ApiConstants.dishes}/$id'));
}
