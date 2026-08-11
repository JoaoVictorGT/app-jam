import 'package:dio/dio.dart';

import '../models/instrument_model.dart';
import '../models/user_model.dart';
import '../utils/api_exception.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  AuthService(this._apiService, this._storageService);

  final ApiService _apiService;
  final StorageService _storageService;

  Future<UserModel> register({
    required String email,
    required String password,
    required String nickname,
  }) async {
    try {
      final response = await _apiService.dio.post('/auth/register', data: {
        'email': email,
        'password': password,
        'nickname': nickname,
      });
      return _persistAuthResponse(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UserModel> login({required String email, required String password}) async {
    try {
      final response = await _apiService.dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return _persistAuthResponse(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UserModel> _persistAuthResponse(Map<String, dynamic> data) async {
    await _storageService.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Retorna o usuário atual se houver um token salvo válido, ou `null`
  /// se não houver sessão (sem lançar erro).
  Future<UserModel?> fetchCurrentUser() async {
    final token = await _storageService.readAccessToken();
    if (token == null) return null;

    try {
      final response = await _apiService.dio.get('/users/me');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _storageService.clearTokens();
        return null;
      }
      throw ApiException.fromDioException(e);
    }
  }

  Future<UserModel> submitOnboarding({
    required bool playsInBand,
    String? bandName,
    required List<UserInstrument> instruments,
  }) async {
    try {
      final response = await _apiService.dio.patch('/users/me/onboarding', data: {
        'playsInBand': playsInBand,
        if (bandName != null && bandName.isNotEmpty) 'bandName': bandName,
        'instruments': instruments.map((i) => i.toJson()).toList(),
      });
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> logout() => _storageService.clearTokens();
}
