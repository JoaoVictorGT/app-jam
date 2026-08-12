import 'package:dio/dio.dart';

import '../models/favorite_model.dart';
import '../utils/api_exception.dart';
import 'api_service.dart';

class FavoriteService {
  FavoriteService(this._apiService);

  final ApiService _apiService;

  Future<FavoriteModel> create({required String placeId, required String placeName}) async {
    try {
      final response = await _apiService.dio.post('/favorites', data: {
        'placeId': placeId,
        'placeName': placeName,
      });
      return FavoriteModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> remove(String favoriteId) async {
    try {
      await _apiService.dio.delete('/favorites/$favoriteId');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<FavoriteModel>> fetchMine() async {
    try {
      final response = await _apiService.dio.get('/favorites/me');
      final list = response.data as List<dynamic>;
      return list.map((e) => FavoriteModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
