import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDioException(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['error'] is String) {
      return ApiException(data['error'] as String, statusCode: e.response?.statusCode);
    }
    return ApiException('network_error', statusCode: e.response?.statusCode);
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
