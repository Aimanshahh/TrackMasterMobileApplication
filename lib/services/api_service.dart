import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';

/// The ONLY class in the app that owns a [Dio] instance.
///
/// Responsibilities:
///  - Configure Dio (base URL, timeouts, default headers)
///  - Attach interceptors (logging, auth token injection)
///  - Expose GET / POST / PUT / PATCH / DELETE / multipart methods
///  - Convert every [DioException] into [AppException]
///
/// Nothing else in the app may import or instantiate Dio directly.
class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  // ─── Dio instance ──────────────────────────────────────────────────────────

  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: const <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )
    ..transformer = SyncTransformer()
    ..interceptors.addAll([
      _LoggingInterceptor(),
      _ErrorInterceptor(),
    ]);

  // ─── Token injection ───────────────────────────────────────────────────────

  /// Attaches a Bearer token to every subsequent request.
  /// Call this after a successful login / token refresh.
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Removes the Authorization header (logout / token expiry).
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  // ─── HTTP Methods ──────────────────────────────────────────────────────────

  /// GET request. Returns the decoded response body.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return _toMap(response);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw AppException(e.message ?? 'An unexpected error occurred.');
    }
  }

  /// GET request that returns [dynamic] — handles both JSON arrays and maps.
  ///
  /// Use this when the API endpoint may return a top-level JSON array
  /// (e.g. GPSWOX get_devices returns `[{...}, {...}]`).
  Future<dynamic> getRaw(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw AppException(e.message ?? 'An unexpected error occurred.');
    }
  }

  /// POST request. [data] is the JSON body.
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _toMap(response);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw AppException(e.message ?? 'An unexpected error occurred.');
    }
  }

  /// PUT request.
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final Response<dynamic> response = await _dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _toMap(response);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw AppException(e.message ?? 'An unexpected error occurred.');
    }
  }

  /// PATCH request.
  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final Response<dynamic> response = await _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _toMap(response);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw AppException(e.message ?? 'An unexpected error occurred.');
    }
  }

  /// DELETE request.
  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final Response<dynamic> response = await _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _toMap(response);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw AppException(e.message ?? 'An unexpected error occurred.');
    }
  }

  /// Multipart / file-upload request.
  Future<Map<String, dynamic>> upload(
    String path, {
    required FormData formData,
    Map<String, dynamic>? queryParameters,
    void Function(int sent, int total)? onSendProgress,
    Options? options,
  }) async {
    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        path,
        data: formData,
        queryParameters: queryParameters,
        onSendProgress: onSendProgress,
        options: options,
      );
      return _toMap(response);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw AppException(e.message ?? 'An unexpected error occurred.');
    }
  }

  // ─── Internal helpers ──────────────────────────────────────────────────────

  /// Safely casts Dio response data to [Map<String, dynamic>].
  /// Never throws a TypeError regardless of what the server sends.
  Map<String, dynamic> _toMap(Response<dynamic> response) {
    final dynamic raw = response.data;
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return raw.cast<String, dynamic>();
    return <String, dynamic>{};
  }
}

// ─── Logging Interceptor ──────────────────────────────────────────────────────

/// Logs every request and response via [AppLogger].
/// Active in debug mode only (enforced by [AppLogger]'s [_DebugOnlyFilter]).
class _LoggingInterceptor extends Interceptor {
  static const String _sep =
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      AppLogger.i(
        '$_sep\n'
        'API REQUEST\n'
        'METHOD : ${options.method}\n'
        'URL    : ${options.baseUrl}${options.path}\n'
        'HEADERS: ${options.headers}\n'
        'BODY   : ${options.data}\n'
        'PARAMS : ${options.queryParameters}\n'
        '$_sep',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(
      Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      final String path = response.requestOptions.path;
      final dynamic responseData = path.contains('/get_devices')
          ? '<large payload hidden>'
          : response.data;

      AppLogger.i(
        '$_sep\n'
        'API RESPONSE\n'
        'STATUS : ${response.statusCode}\n'
        'URL    : ${response.requestOptions.baseUrl}${response.requestOptions.path}\n'
        'DATA   : $responseData\n'
        '$_sep',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      AppLogger.e(
        '$_sep\n'
        'API ERROR\n'
        'STATUS : ${err.response?.statusCode}\n'
        'URL    : ${err.requestOptions.baseUrl}${err.requestOptions.path}\n'
        'MESSAGE: ${err.message}\n'
        'BODY   : ${err.response?.data}\n'
        '$_sep',
        error: err,
        stackTrace: err.stackTrace,
      );
    }
    handler.next(err);
  }
}

// ─── Error Interceptor ────────────────────────────────────────────────────────

/// Converts every [DioException] into an [AppException] so the rest of the
/// app never needs to know about Dio.
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final AppException appException = _convert(err);
    // Reject with a wrapped DioException carrying our AppException as the
    // error object so callers can simply catch AppException.
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: appException,
        message: appException.message,
        stackTrace: err.stackTrace,
      ),
    );
  }

  AppException _convert(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppException(
          'Request timed out. Check your internet connection.',
        );

      case DioExceptionType.connectionError:
        return const AppException('No internet connection. Please try again.');

      case DioExceptionType.badResponse:
        return _handleHttpError(e);

      case DioExceptionType.cancel:
        return const AppException('Request was cancelled.');

      default:
        return AppException(
            e.message ?? 'Something went wrong. Please try again.');
    }
  }

  AppException _handleHttpError(DioException e) {
    final int? code = e.response?.statusCode;
    final dynamic body = e.response?.data;

    // Try to extract a message from the server body.
    String? serverMessage;
    if (body is Map) {
      // Laravel / most REST APIs return {"message": "..."} or {"errors": {...}}
      final dynamic errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final dynamic firstField = errors.values.first;
        if (firstField is List && firstField.isNotEmpty) {
          serverMessage = firstField.first.toString();
        }
      }
      serverMessage ??= body['message']?.toString();
    }

    switch (code) {
      case 400:
        return AppException(serverMessage ?? 'Bad request.', statusCode: code);
      case 401:
        return AppException(
          serverMessage ?? 'Unauthorized. Please log in again.',
          statusCode: code,
        );
      case 403:
        return AppException(
          serverMessage ?? 'Forbidden. You do not have permission.',
          statusCode: code,
        );
      case 404:
        return AppException(
          serverMessage ?? 'Resource not found.',
          statusCode: code,
        );
      case 409:
        return AppException(
          serverMessage ?? 'Conflict. This resource already exists.',
          statusCode: code,
        );
      case 422:
        return AppException(
          serverMessage ?? 'Validation failed. Please check your inputs.',
          statusCode: code,
        );
      default:
        if (code != null && code >= 500) {
          return AppException(
            serverMessage ?? 'Server error. Please try again later.',
            statusCode: code,
          );
        }
        return AppException(
          serverMessage ?? 'An unexpected error occurred.',
          statusCode: code,
        );
    }
  }
}
