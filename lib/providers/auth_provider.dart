import 'package:flutter/material.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/screens/sign_in/screen.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/services/background_service_manager.dart';

/// Manages the authenticated session lifecycle.
///
/// Responsibilities:
///  - Expose `isLoggedIn` state derived from [SharedPreferenceService]
///  - `logout()` → clears hash + navigates to [SignInScreen]
///
/// UI must NEVER access [SharedPreferenceService] directly.
class AuthProvider extends ChangeNotifier {
  static const String _tag = 'AuthProvider';

  bool get isLoggedIn => SharedPreferenceService.instance.isLoggedIn;

  String? get apiHash => SharedPreferenceService.instance.getApiHash();

  bool _isLoggingOut = false;
  bool get isLoggingOut => _isLoggingOut;

  /// Clears the saved [user_api_hash] and navigates back to [SignInScreen].
  ///
  /// Called from logout button — no logic in UI.
  Future<void> logout() async {
    AppLogger.i('[$_tag] logout() called — clearing session');
    _isLoggingOut = true;
    notifyListeners();
    // 2 seconds artificial delay for visual feedback
    await Future<void>.delayed(const Duration(seconds: 2));
    await BackgroundServiceManager.stop();
    // Cancel any Parking Guard alarm still showing for this account.
    await BackgroundServiceManager.clearParkingGuard();
    await SharedPreferenceService.instance.removeApiHash();
    AppLogger.i('[$_tag] user_api_hash removed from SharedPreferences');
    _isLoggingOut = false;
    notifyListeners();
    Nav.offAll(const SignInScreen());
  }
}
