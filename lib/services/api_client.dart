import 'dart:io';
import 'package:dio/dio.dart';
import '../core/config/env.dart';
import 'api_exception.dart';
import 'token_storage.dart';

/// Singleton-ish HTTP client. Pre-wired interceptors for:
/// - Bearer token injection from secure storage
/// - Error normalization to ApiException
/// Replace baseUrl via --dart-define=API_BASE_URL.
class ApiClient {
  ApiClient._(this._dio);

  final Dio _dio;

  static ApiClient? _instance;
  static ApiClient get instance => _instance ??= _build();

  static ApiClient _build() {
    final dio = Dio(BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: Env.apiTimeout,
      receiveTimeout: Env.apiTimeout,
      sendTimeout: Env.apiTimeout,
      responseType: ResponseType.json,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenStorage.instance.readAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (e, handler) => handler.next(_normalizeError(e)),
    ));

    return ApiClient._(dio);
  }

  static DioException _normalizeError(DioException e) => e;

  Dio get raw => _dio;

  Future<T> _wrap<T>(Future<Response<dynamic>> Function() call, T Function(dynamic) parser) async {
    try {
      final r = await call();
      return parser(r.data);
    } on DioException catch (e) {
      throw _toApiException(e);
    } on SocketException {
      throw const NetworkException();
    }
  }

  ApiException _toApiException(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const NetworkException();
    }
    final status = e.response?.statusCode;
    if (status == 401) return const UnauthorizedException();
    if (status == 422) {
      final data = e.response?.data;
      final errs = <String, String>{};
      if (data is Map && data['errors'] is Map) {
        (data['errors'] as Map).forEach((k, v) {
          if (v is List && v.isNotEmpty) errs[k.toString()] = v.first.toString();
          if (v is String) errs[k.toString()] = v;
        });
      }
      return ValidationException(
        data is Map && data['message'] is String ? data['message'] as String : 'Datos inválidos',
        fieldErrors: errs,
      );
    }
    final msg = (e.response?.data is Map && (e.response?.data as Map)['message'] is String)
        ? (e.response?.data as Map)['message'] as String
        : 'Error inesperado. Intenta de nuevo.';
    return ApiException(msg, statusCode: status);
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? query, required T Function(dynamic) parser}) =>
      _wrap(() => _dio.get(path, queryParameters: query), parser);

  Future<T> post<T>(String path, {Object? body, required T Function(dynamic) parser}) =>
      _wrap(() => _dio.post(path, data: body), parser);

  Future<T> put<T>(String path, {Object? body, required T Function(dynamic) parser}) =>
      _wrap(() => _dio.put(path, data: body), parser);

  Future<void> delete(String path) async {
    try {
      await _dio.delete(path);
    } on DioException catch (e) {
      throw _toApiException(e);
    } on SocketException {
      throw const NetworkException();
    }
  }
}
