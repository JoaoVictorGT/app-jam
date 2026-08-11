import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../utils/api_config.dart';
import 'storage_service.dart';

/// Client HTTP central da aplicação. Anexa o access token nas requisições
/// autenticadas e tenta renovar via refresh token automaticamente em 401.
class ApiService {
  ApiService(this._storageService) {
    dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (!options.path.contains('/auth/')) {
          final token = await _storageService.readAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final isAuthRoute = error.requestOptions.path.contains('/auth/');
        if (error.response?.statusCode == 401 && !isAuthRoute) {
          final newAccessToken = await _tryRefresh();
          if (newAccessToken != null) {
            final retryOptions = error.requestOptions;
            retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
            try {
              final response = await dio.fetch(retryOptions);
              return handler.resolve(response);
            } catch (_) {
              // cai para o handler.next abaixo
            }
          } else {
            await _storageService.clearTokens();
            onSessionExpired?.call();
          }
        }
        handler.next(error);
      },
    ));
  }

  late final Dio dio;
  final StorageService _storageService;

  /// Chamado quando o refresh token também expirou/é inválido.
  VoidCallback? onSessionExpired;

  Future<String?> _tryRefresh() async {
    final refreshToken = await _storageService.readRefreshToken();
    if (refreshToken == null) return null;

    try {
      final response = await dio.post('/auth/refresh', data: {'refreshToken': refreshToken});
      final data = response.data as Map<String, dynamic>;
      final newAccess = data['accessToken'] as String;
      final newRefresh = data['refreshToken'] as String;
      await _storageService.saveTokens(accessToken: newAccess, refreshToken: newRefresh);
      return newAccess;
    } catch (_) {
      return null;
    }
  }
}
