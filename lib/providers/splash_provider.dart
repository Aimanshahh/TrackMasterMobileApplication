import 'dart:async';
import 'package:flutter/material.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/screens/dashboard/screen.dart';
import 'package:track_master/screens/sign_in/screen.dart';
import 'package:track_master/services/background_service_manager.dart';
import 'package:track_master/services/firebase_messaging_service.dart';

/// Handles splash screen logic — checks session and routes accordingly.
///
/// Flow:
///  - isLoggedIn (hash in SharedPrefs) → DashboardScreen
///  - not logged in → SignInScreen
class SplashProvider extends ChangeNotifier {
  void startTimer() {
    Timer(const Duration(milliseconds: 300), () {
      final bool isLoggedIn = SharedPreferenceService.instance.isLoggedIn;
      if (isLoggedIn) {
        BackgroundServiceManager.start();

        // Re-register on every cold start: FCM tokens can rotate while the
        // app is closed, and a stale server-side token means no pushes.
        unawaited(
          FirebaseMessagingService.instance.registerTokenWithServer(),
        );

        Nav.offAll(const DashboardScreen());
      } else {
        Nav.off(const SignInScreen());
      }
    });
  }
}
