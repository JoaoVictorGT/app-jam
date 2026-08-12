import 'package:dio/dio.dart';

import '../models/interest_model.dart';
import '../utils/api_exception.dart';
import 'api_service.dart';

class InterestService {
  InterestService(this._apiService);

  final ApiService _apiService;

  Future<InterestModel> create({
    required String placeId,
    required String placeName,
    required DateTime date,
    required String time,
  }) async {
    try {
      final response = await _apiService.dio.post('/interests', data: {
        'placeId': placeId,
        'placeName': placeName,
        'date': date.toIso8601String(),
        'time': time,
      });
      return InterestModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> cancel(String interestId) async {
    try {
      await _apiService.dio.delete('/interests/$interestId');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<InterestModel>> fetchMine() async {
    try {
      final response = await _apiService.dio.get('/interests/me');
      final list = response.data as List<dynamic>;
      return list.map((e) => InterestModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<ParticipantModel>> fetchParticipants({
    required String placeId,
    required DateTime date,
    required String time,
  }) async {
    try {
      final response = await _apiService.dio.get('/interests/by-place', queryParameters: {
        'placeId': placeId,
        'date': date.toIso8601String(),
        'time': time,
      });
      final list = response.data as List<dynamic>;
      return list.map((e) => ParticipantModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
