/// The single exception type thrown by [ApiService] for all API errors.
///
/// Rules:
///  - [ApiService] converts every Dio error into [AppException].
///  - Providers catch [AppException] only — never [DioException].
///  - UI never catches any exception.
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => 'AppException(statusCode: $statusCode, message: $message)';
}
