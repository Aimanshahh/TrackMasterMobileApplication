import 'package:flutter/material.dart';
import 'package:track_master/models/register_model.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/sign_in/screen.dart';
import 'package:track_master/services/auth_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/utils/app_snackbar.dart';

/// Owns ALL business logic for the sign-up screen.
///
/// Flow: UI → SignUpProvider → AuthService → ApiService → API
///
/// Responsibilities:
///  - TextEditingControllers (username, email, password, confirm password)
///  - Form validation
///  - Loading state + notifyListeners()
///  - Triggers AuthService.register()
///  - Handles [AppException] from the service layer
///  - Shows snackbars (success / error)
///  - Navigates on success
///
/// The UI must NEVER contain any of the above.
class SignUpProvider extends ChangeNotifier {
  static const String _tag = 'SignUpProvider';

  // ─── Controllers ──────────────────────────────────────────────────────────
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // ─── State ────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  RegisterModel? _registerResult;
  RegisterModel? get registerResult => _registerResult;

  // ─── Helpers ──────────────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // ─── Validation ───────────────────────────────────────────────────────────

  bool _validate(BuildContext context) {
    final String username = usernameController.text.trim();
    final String email = emailController.text.trim();
    final String password = passwordController.text;
    final String confirmPassword = confirmPasswordController.text;

    if (username.isEmpty) {
      AppSnackbar.error(context, 'Username is required');
      return false;
    }
    if (username.length < 3) {
      AppSnackbar.error(context, 'Username must be at least 3 characters');
      return false;
    }
    if (username.contains(' ')) {
      AppSnackbar.error(context, 'Username must not contain spaces');
      return false;
    }

    if (email.isEmpty) {
      AppSnackbar.error(context, 'Email is required');
      return false;
    }
    const String emailPattern =
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    if (!RegExp(emailPattern).hasMatch(email)) {
      AppSnackbar.error(context, 'Please enter a valid email address');
      return false;
    }

    if (password.isEmpty) {
      AppSnackbar.error(context, 'Password is required');
      return false;
    }
    if (password.length < 6) {
      AppSnackbar.error(context, 'Password must be at least 6 characters');
      return false;
    }

    if (confirmPassword.isEmpty) {
      AppSnackbar.error(context, 'Please confirm your password');
      return false;
    }
    if (confirmPassword != password) {
      AppSnackbar.error(context, 'Passwords do not match');
      return false;
    }

    return true;
  }

  // ─── Submit ───────────────────────────────────────────────────────────────

  Future<void> submitForm(BuildContext context) async {
    AppLogger.d('[$_tag] submitForm() called');

    if (!_validate(context)) {
      AppLogger.w('[$_tag] Validation failed — aborting');
      return;
    }
    AppLogger.d('[$_tag] Validation passed');

    _setLoading(true);

    try {
      final RegisterModel result = await AuthService.instance.register(
        username: usernameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        passwordConfirmation: confirmPasswordController.text,
      );

      AppLogger.i('[$_tag] Register result: $result');
      _registerResult = result;

      if (result.status) {
        AppLogger.i('[$_tag] status=true → Registration successful');
        AppSnackbar.success(
          context,
          result.message.isNotEmpty
              ? result.message
              : 'Account created successfully!',
        );
        await Future<void>.delayed(const Duration(milliseconds: 600));
        Nav.off(const SignInScreen());
      } else {
        AppLogger.w(
          '[$_tag] status=false → Server rejected: "${result.message}"',
        );
        AppSnackbar.error(
          context,
          result.message.isNotEmpty
              ? result.message
              : 'Registration failed. Please try again.',
        );
      }
    } on AppException catch (e) {
      AppLogger.e('[$_tag] AppException: ${e.message}', error: e);
      AppSnackbar.error(context, e.message);
    } catch (e, stack) {
      AppLogger.e('[$_tag] Unexpected error', error: e, stackTrace: stack);
      AppSnackbar.error(context, 'Something went wrong. Please try again.');
    } finally {
      _setLoading(false);
      AppLogger.d('[$_tag] Loading = false');
    }
  }

  // ─── Cleanup ──────────────────────────────────────────────────────────────

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
