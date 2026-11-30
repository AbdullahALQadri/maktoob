import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import '../../injection_container.dart' as di;
import '../constants/app_constants.dart';
import '../error/exceptions.dart';
import '../utils/storage/secure_storage_service.dart';
import 'api_consumer.dart';
import 'app_interceptors.dart';
import 'auth_interceptor.dart';
import 'end_points.dart';
import 'offline_interceptors.dart';
import 'status_code.dart';

part 'dio_consumer_errors.dart';

class DioConsumer implements ApiConsumer {
  final Dio client;
  final SecureStorageService _secureStorage = SecureStorageService();

  DioConsumer({required this.client}) {
    // Certificate pinning: only allow self-signed certs in debug mode.
    // The browser owns TLS on the web, where the adapter is not an
    // IOHttpClientAdapter.
    final adapter = client.httpClientAdapter;
    if (adapter is IOHttpClientAdapter) {
      adapter.createHttpClient = () {
        final httpClient = HttpClient();
        if (kReleaseMode) {
          // In release mode, enforce strict SSL validation
          httpClient.badCertificateCallback = (cert, host, port) => false;
        } else {
          // In debug mode, allow self-signed certificates for local dev
          httpClient.badCertificateCallback = (cert, host, port) => true;
        }
        return httpClient;
      };
    }

    // Enforce HTTPS in release mode
    final baseUrl = Endpoints.baseUrl;
    if (kReleaseMode && !baseUrl.startsWith('https://')) {
      throw StateError('API base URL must use HTTPS in release mode: $baseUrl');
    }

    client.options
      ..baseUrl = baseUrl
      ..responseType = ResponseType.plain
      ..followRedirects = false
      ..connectTimeout = Duration(milliseconds: AppConstants.apiTimeout)
      ..receiveTimeout = Duration(milliseconds: AppConstants.apiTimeout)
      ..sendTimeout = Duration(milliseconds: AppConstants.uploadTimeout)
      // Only 2xx counts as success. Anything else raises a DioException so
      // _handleDioError can throw a typed exception and AuthInterceptor can
      // react to 401s (clear credentials + force re-login). A permissive
      // threshold here silently passes 4xx bodies through as "success",
      // which crashes JSON parsing (e.g. fromJson(null)) and defeats the
      // 401 logout flow entirely.
      ..validateStatus = (status) =>
          status != null && status >= StatusCode.ok && status < 300;

    client.interceptors.add(di.sl<AppIntercepters>());
    // Weak networks: a write is never applied twice, a dropped request is
    // retried, and a screen opened offline shows its last good answer.
    // Order matters for errors: retry first, then fall back to the cache.
    client.interceptors.add(IdempotencyInterceptor());
    client.interceptors.add(di.sl<AuthInterceptor>());
    client.interceptors.add(RetryInterceptor(client));
    client.interceptors.add(OfflineCacheInterceptor(_secureStorage.httpCache));
    if (kDebugMode) {
      client.interceptors.add(di.sl<LogInterceptor>());
    }
  }

  /// Get authorization headers with async token retrieval from secure storage.
  Future<Map<String, dynamic>> _getHeaders() async {
    final token = await _secureStorage.getToken();
    return {
      "Accept": "application/json",
      "Content-Type": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
    };
  }

  // ========== GET ==========
  @override
  Future get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await client.get(
        path,
        queryParameters: queryParameters,
        options: Options(headers: await _getHeaders()),
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  // ========== POST ==========
  @override
  Future post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      // A body carrying a MultipartFile (e.g. an institution logo) is sent as
      // multipart automatically, so callers stay on the ApiConsumer interface.
      final multipart = formDataIsEnabled ||
          (body?.values.any((v) => v is MultipartFile) ?? false);
      final headers = await _getHeaders();
      if (multipart) headers['Content-Type'] = 'multipart/form-data';
      final response = await client.post(
        path,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        data: multipart ? FormData.fromMap(body!) : body,
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  // ========== POST WITH IMAGE ==========
  @override
  Future postWithImage(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = true,
    Map<String, dynamic>? queryParameters,
    dynamic params,
  }) async {
    try {
      String? fileName;
      if (params.image != null) {
        fileName = params.image.path.split('/').last;
      }

      FormData formData = FormData.fromMap({
        "image": params.image != null
            ? await MultipartFile.fromFile(
                params.image.path,
                filename: fileName,
              )
            : null,
        ...?body,
      });

      final headers = await _getHeaders();
      final response = await client.post(
        path,
        queryParameters: queryParameters,
        options: Options(
          headers: {
            ...headers,
            "Content-Type": "multipart/form-data",
          },
        ),
        data: formData,
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  // ========== PUT ==========
  @override
  Future put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await client.put(
        path,
        queryParameters: queryParameters,
        data: body,
        options: Options(headers: await _getHeaders()),
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  // ========== DELETE ==========
  @override
  Future delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await client.delete(
        path,
        queryParameters: queryParameters,
        options: Options(headers: await _getHeaders()),
        data: body,
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  // ========== HANDLE RESPONSE ==========
  dynamic _handleResponseAsJson(Response<dynamic> response) {
    final responseJson = jsonDecode(response.data.toString());
    return responseJson;
  }

  /// Laravel's `errors` (`{field: [msg, ...]}`) as a typed map; tolerates a
  /// single string per field and ignores anything else.
  static Map<String, List<String>> parseValidationErrors(dynamic errors) {
    if (errors is! Map) return const {};
    final out = <String, List<String>>{};
    errors.forEach((key, value) {
      if (value is List) {
        out['$key'] = value.map((v) => v.toString()).toList();
      } else if (value != null) {
        out['$key'] = [value.toString()];
      }
    });
    return out;
  }
}
