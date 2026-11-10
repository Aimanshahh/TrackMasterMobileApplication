import 'dart:async';

import 'package:flutter/material.dart';
import 'package:track_master/models/login_model.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/screens/dashboard/screen.dart';
import 'package:track_master/services/auth_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/utils/app_snackbar.dart';
import 'package:track_master/widgets/default_screen_dialog.dart';
import 'package:track_master/services/background_service_manager.dart';
import 'package:track_master/services/firebase_messaging_service.dart';

class SignInProvider extends ChangeNotifier {
  static const String _tag = 'SignInProvider';

  // ─── Controllers ──────────────────────────────────────────────────────────
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final ValueNotifier<bool> obscurePassword = ValueNotifier<bool>(true);

  // ─── State ────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  LoginModel? _loginResult;
  LoginModel? get loginResult => _loginResult;

  // ─── Helpers ──────────────────────────────────────────────────────────────

  void toggleObscureText() => obscurePassword.value = !obscurePassword.value;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // ─── Validation ───────────────────────────────────────────────────────────

  bool _validate(BuildContext context) {
    final String email = emailController.text.trim();
    final String password = passwordController.text;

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
      final LoginModel result = await AuthService.instance.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      AppLogger.i('[$_tag] Login result: $result');
      _loginResult = result;

      if (result.status) {
        AppLogger.i('[$_tag] status=true → Login successful');

        // Persist the API hash for all subsequent authenticated requests.
        final String? hash = result.effectiveApiHash;
        if (hash != null && hash.isNotEmpty) {
          await SharedPreferenceService.instance.saveApiHash(hash);
          AppLogger.i('[$_tag] user_api_hash saved to SharedPreferences');

          // Always save the entered email as the logged-in user email
          await SharedPreferenceService.instance
              .saveUserEmail(emailController.text.trim());

          if (result.data?.user != null) {
            if (result.data!.user!.name.isNotEmpty) {
              await SharedPreferenceService.instance
                  .saveUserName(result.data!.user!.name);
            }
            if (result.data!.user!.email.isNotEmpty) {
              await SharedPreferenceService.instance
                  .saveUserEmail(result.data!.user!.email);
            }
            AppLogger.i(
                '[$_tag] user profile details saved to SharedPreferences');

            final int? userId = result.data!.user!.id;
            if (userId != null && userId > 0) {
              await SharedPreferenceService.instance.saveUserId(userId);
            }
          }
        } else {
          AppLogger.w('[$_tag] No user_api_hash found in login response');
        }

        // Register this device's FCM token against the real signed-in user so
        // the backend can deliver pushes while the app is backgrounded or
        // closed. Never hardcode a user id here.
        unawaited(
          FirebaseMessagingService.instance
              .registerTokenWithServer(userId: result.data?.user?.id)
              .catchError((Object error) {
            AppLogger.e(
              '[$_tag] Failed to register FCM token',
              error: error,
            );
          }),
        );

        AppSnackbar.success(
          context,
          result.message.isNotEmpty ? result.message : 'Login successful!',
        );
        await Future<void>.delayed(const Duration(milliseconds: 600));

        if (context.mounted) {
          final prefService = SharedPreferenceService.instance;
          if (!prefService.isDefaultScreenDialogShown) {
            await DefaultScreenDialog.show(context, showCancelButton: false);
            await prefService.setDefaultScreenDialogShown(true);
          }
        }

        await BackgroundServiceManager.start();
        Nav.offAll(const DashboardScreen());
      } else {
        AppLogger.w(
            '[$_tag] status=false → Server rejected: "${result.message}"');
        AppSnackbar.error(
          context,
          result.message.isNotEmpty
              ? result.message
              : 'Login failed. Please try again.',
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
    emailController.dispose();
    passwordController.dispose();
    obscurePassword.dispose();
    super.dispose();
  }
}
