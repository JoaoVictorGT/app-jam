import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;

  /// Código de erro estruturado opcional (ex: "INTEREST_CANCELLATION_TOO_LATE"),
  /// usado para mapear mensagens localizadas sem depender do texto vindo do backend.
  final String? code;

  factory ApiException.fromDioException(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['error'] is String) {
      return ApiException(
        data['error'] as String,
        statusCode: e.response?.statusCode,
        code: data['code'] as String?,
      );
    }
    return ApiException('network_error', statusCode: e.response?.statusCode);
  }

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
