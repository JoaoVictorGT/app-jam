import 'package:dio/dio.dart';

import '../models/place_model.dart';
import '../utils/api_config.dart';
import '../utils/api_exception.dart';
import 'api_service.dart';

class PlacesService {
  PlacesService(this._apiService);

  final ApiService _apiService;

  String _resolvePhotoUrl(String relativeOrAbsolute) {
    if (relativeOrAbsolute.startsWith('http')) return relativeOrAbsolute;
    return '${ApiConfig.origin}$relativeOrAbsolute';
  }

  Future<List<PlaceModel>> search({
    required double lat,
    required double lng,
    required double radiusKm,
    String? query,
  }) async {
    try {
      final response = await _apiService.dio.get('/places/search', queryParameters: {
        'lat': lat,
        'lng': lng,
        'radiusKm': radiusKm,
        if (query != null && query.isNotEmpty) 'query': query,
      });
      final list = response.data as List<dynamic>;
      return list
          .map((e) => PlaceModel.fromJson(e as Map<String, dynamic>, resolvePhotoUrl: _resolvePhotoUrl))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
