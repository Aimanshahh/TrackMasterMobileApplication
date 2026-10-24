import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/login_model.dart';
import 'package:track_master/models/register_model.dart';
import 'package:track_master/services/api_service.dart';

/// Handles all authentication-related API calls.
///
/// Rules:
///  - Uses [ApiService] exclusively — never imports Dio.
///  - Returns typed Models only — never raw Maps or JSON.
///  - Contains zero business logic, zero UI logic, zero state management.
///  - All logging and error conversion is handled by [ApiService]'s interceptors.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  // ─── Login ────────────────────────────────────────────────────────────────

  /// POST [ApiConstants.login]
  /// Returns a [LoginModel] on success.
  /// Throws [AppException] on any failure (propagated from [ApiService]).
  Future<LoginModel> login({
    required String email,
    required String password,
  }) async {
    final Map<String, dynamic> response = await ApiService.instance.post(
      ApiConstants.login,
      data: <String, String>{
        'email': email,
        'password': password,
      },
    );
    return LoginModel.fromMap(response);
  }

  // ─── Register ─────────────────────────────────────────────────────────────

  /// POST [ApiConstants.register]
  /// Returns a [RegisterModel] on success.
  /// Throws [AppException] on any failure (propagated from [ApiService]).
  Future<RegisterModel> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final Map<String, dynamic> response = await ApiService.instance.post(
      ApiConstants.register,
      data: <String, String>{
        'username': username,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    return RegisterModel.fromMap(response);
  }
}
