import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
import 'token_storage.dart';

class ApiClient {
  ApiClient({required TokenStorage tokenStorage})
    : _tokenStorage = tokenStorage,
      _dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {'Accept': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: false,
        requestHeader: false,
      ),
    );
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _send(
      () => _dio.get<dynamic>(path, queryParameters: queryParameters),
    );
  }

  Future<dynamic> post(String path, {Object? data}) async {
    return _send(() => _dio.post<dynamic>(path, data: data));
  }

  Future<dynamic> patch(String path, {Object? data}) async {
    return _send(() => _dio.patch<dynamic>(path, data: data));
  }

  Future<dynamic> delete(String path) async {
    return _send(() => _dio.delete<dynamic>(path));
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return _decodeJson(response.data);
    } on DioException catch (error) {
      final responseData = error.response?.data;
      throw ApiException(
        message: responseData is Map<String, dynamic>
            ? (responseData['detail']?.toString() ?? 'Request failed')
            : (error.message ?? 'Request failed'),
        statusCode: error.response?.statusCode,
        isNetworkError:
            error.type == DioExceptionType.connectionError ||
            error.type == DioExceptionType.connectionTimeout,
      );
    } on FormatException catch (error) {
      throw ApiException(message: 'Invalid JSON response: ${error.message}');
    }
  }

  dynamic _decodeJson(dynamic data) {
    if (data is String && data.isNotEmpty) {
      return jsonDecode(data);
    }
    return data;
  }
}

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(tokenStorage: ref.watch(tokenStorageProvider)),
);
