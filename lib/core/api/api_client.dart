// ignore_for_file: prefer_initializing_formals
import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_exception.dart';

typedef TokenReader = String? Function();

/// Single HTTP entry point to the existing NestJS backend.
///
/// - Adds `Authorization: Bearer` (the backend accepts it alongside cookies).
/// - Maps failures to [ApiException].
/// - Calls [onUnauthorized] on a 401 from an authenticated request. The
///   backend issues no refresh token (JWT lifetime defaults to 2h), so the
///   only recovery is signing in again.
class ApiClient {
  ApiClient({
    required TokenReader tokenReader,
    void Function()? onUnauthorized,
    Dio? dio,
  })  : _tokenReader = tokenReader,
        _onUnauthorized = onUnauthorized,
        dio = dio ??
            Dio(BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
              headers: {'Accept': 'application/json'},
            )) {
    this.dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = _tokenReader();
        if (token != null && options.extra['auth'] != false) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));
  }

  final Dio dio;
  final TokenReader _tokenReader;
  final void Function()? _onUnauthorized;

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _run(() => dio.get<Object?>(path, queryParameters: query));

  /// [auth] false is for public endpoints (login, forgot-password): no bearer
  /// header, and a 401 does not trigger the session-expired callback.
  Future<T> post<T>(String path, {Object? body, bool auth = true}) => _run(
        () => dio.post<Object?>(path,
            data: body, options: Options(extra: {'auth': auth})),
        isAuthRequest: auth,
      );

  Future<T> patch<T>(String path, {Object? body}) =>
      _run(() => dio.patch<Object?>(path, data: body));

  Future<T> delete<T>(String path) => _run(() => dio.delete<Object?>(path));

  Future<T> _run<T>(Future<Response<Object?>> Function() call,
      {bool isAuthRequest = true}) async {
    try {
      final res = await call();
      return res.data as T;
    } on DioException catch (e) {
      final ex = _map(e);
      if (ex.kind == ApiErrorKind.unauthorized && isAuthRequest) {
        _onUnauthorized?.call();
      }
      throw ex;
    }
  }

  ApiException _map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(ApiErrorKind.timeout, 'Request timed out');
      case DioExceptionType.connectionError:
        return const ApiException(ApiErrorKind.network, 'No connection');
      default:
        break;
    }
    final status = e.response?.statusCode;
    final message = _messageOf(e.response?.data) ?? e.message ?? 'Error';
    final kind = switch (status) {
      401 => ApiErrorKind.unauthorized,
      403 => ApiErrorKind.forbidden,
      404 => ApiErrorKind.notFound,
      400 || 422 => ApiErrorKind.validation,
      409 => ApiErrorKind.conflict,
      final s? when s >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.unknown,
    };
    return ApiException(kind, message, statusCode: status);
  }

  /// Nest's filter returns `{statusCode, message, path}` where message is a
  /// string or a list of validation strings.
  static String? _messageOf(Object? data) {
    if (data is Map && data['message'] != null) {
      final m = data['message'];
      return m is List ? m.join('\n') : m.toString();
    }
    return null;
  }
}

/// The backend wraps lists as `{data: [...]}` but some endpoints return a bare
/// array; accept both.
List<Map<String, dynamic>> unwrapList(Object? body) {
  final list = body is List ? body : (body is Map ? body['data'] : null);
  return (list as List? ?? const []).cast<Map<String, dynamic>>();
}
