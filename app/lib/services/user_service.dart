import 'package:dio/dio.dart';

import '../models/instrument_model.dart';
import '../models/user_model.dart';
import '../utils/api_exception.dart';
import 'api_service.dart';

class UserService {
  UserService(this._apiService);

  final ApiService _apiService;

  Future<UserModel> fetchProfile() async {
    try {
      final response = await _apiService.dio.get('/users/me');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UserModel> updateProfile({
    required String nickname,
    required bool playsInBand,
    String? bandName,
    required List<UserInstrument> instruments,
  }) async {
    try {
      final response = await _apiService.dio.patch('/users/me', data: {
        'nickname': nickname,
        'playsInBand': playsInBand,
        if (bandName != null && bandName.isNotEmpty) 'bandName': bandName,
        'instruments': instruments.map((i) => i.toJson()).toList(),
      });
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await _apiService.dio.patch('/users/me/password', data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _apiService.dio.delete('/users/me');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
