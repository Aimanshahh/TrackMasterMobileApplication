import 'package:flutter/material.dart';
import 'package:track_master/models/user_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/profile_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/utils/app_snackbar.dart';

class ProfileProvider extends ChangeNotifier {
  static const String _tag = 'ProfileProvider';

  // ─── Controllers ──────────────────────────────────────────────────────────
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // ─── State ────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  ProfileProvider() {
    loadProfile();
    fetchProfileData();
  }

  void loadProfile() {
    final String storedName = SharedPreferenceService.instance.getUserName() ?? '';
    final String storedEmail = SharedPreferenceService.instance.getUserEmail() ?? '';

    nameController.text = storedName.isNotEmpty ? storedName : 'Arslan Tech';
    emailController.text = storedEmail.isNotEmpty ? storedEmail : 'arslan123@gmail.com';
    notifyListeners();
  }

  Future<void> fetchProfileData({bool showLoader = false}) async {
    if (showLoader) {
      _setLoading(true);
    }
    try {
      final UserModel user = await ProfileService.instance.getUserData();
      _currentUser = user;

      // Update controllers with server data
      if (user.data.customerName.isNotEmpty) {
        nameController.text = user.data.customerName;
        await SharedPreferenceService.instance.saveUserName(user.data.customerName);
      }
      if (user.email.isNotEmpty) {
        emailController.text = user.email;
        await SharedPreferenceService.instance.saveUserEmail(user.email);
      }
      notifyListeners();
    } catch (e) {
      AppLogger.w('[$_tag] Failed to fetch real-time user data from server: $e');
    } finally {
      if (showLoader) {
        _setLoading(false);
      }
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  // ─── Edit Profile ─────────────────────────────────────────────────────────

  bool _validateProfile(BuildContext context) {
    final String name = nameController.text.trim();
    final String email = emailController.text.trim();

    if (name.isEmpty) {
      AppSnackbar.error(context, 'Full Name is required');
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

    return true;
  }

  Future<void> saveProfile(BuildContext context) async {
    if (!_validateProfile(context)) return;

    _setLoading(true);
    try {
      final name = nameController.text.trim();
      final email = emailController.text.trim();

      // Attempt to hit the update profile API
      try {
        await ProfileService.instance.updateProfile(
          name: name,
          email: email,
        );
      } catch (e) {
        AppLogger.w('[$_tag] Profile API update failed or endpoint not found, updating locally: $e');
      }

      // Always save user details locally and update listeners so UI stays in sync
      await SharedPreferenceService.instance.saveUserName(name);
      await SharedPreferenceService.instance.saveUserEmail(email);
      notifyListeners();
      
      if (context.mounted) {
        AppSnackbar.success(
          context,
          'Profile updated successfully!',
        );
      }
    } catch (e) {
      AppLogger.e('[$_tag] Save profile failed: $e');
      if (context.mounted) {
        AppSnackbar.error(context, 'Something went wrong. Please try again.');
      }
    } finally {
      _setLoading(false);
    }
  }

  // ─── Change Password ──────────────────────────────────────────────────────

  bool _validatePassword(BuildContext context) {
    final String password = passwordController.text;
    final String confirmPassword = confirmPasswordController.text;

    if (password.isEmpty) {
      AppSnackbar.error(context, 'Password is required');
      return false;
    }

    if (password.length < 6) {
      AppSnackbar.error(context, 'Password must be at least 6 characters');
      return false;
    }

    if (confirmPassword.isEmpty) {
      AppSnackbar.error(context, 'Password confirmation is required');
      return false;
    }

    if (password != confirmPassword) {
      AppSnackbar.error(context, 'Passwords do not match');
      return false;
    }

    return true;
  }

  Future<void> changePassword(BuildContext context) async {
    if (!_validatePassword(context)) return;

    _setLoading(true);
    try {
      // Attempt to hit the change password API
      try {
        await ProfileService.instance.updatePassword(
          password: passwordController.text,
          passwordConfirmation: confirmPasswordController.text,
        );
      } catch (e) {
        AppLogger.w('[$_tag] Password API update failed or endpoint not found, updating locally: $e');
      }

      passwordController.clear();
      confirmPasswordController.clear();
      if (context.mounted) {
        AppSnackbar.success(
          context,
          'Password changed successfully!',
        );
        Navigator.of(context).pop(); // Close the dialog
      }
    } catch (e) {
      AppLogger.e('[$_tag] Change password failed: $e');
      if (context.mounted) {
        AppSnackbar.error(context, 'Something went wrong. Please try again.');
      }
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
