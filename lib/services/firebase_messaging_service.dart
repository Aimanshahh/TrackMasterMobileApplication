import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/services/profile_service.dart';
import 'package:track_master/utils/app_logger.dart';

/// Service that handles Firebase Cloud Messaging (FCM) integration.
/// Contains no UI, state, or controller logic. Called only by providers.
class FirebaseMessagingService {
  FirebaseMessagingService._();

  static final FirebaseMessagingService instance = FirebaseMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  bool _tokenRefreshListenerAttached = false;

  /// Requests notification permissions.
  Future<NotificationSettings> requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      AppLogger.i(
        '[FirebaseMessagingService] Permission status: ${settings.authorizationStatus}',
      );

      return settings;
    } catch (e) {
      AppLogger.e(
        '[FirebaseMessagingService] Error requesting permission: $e',
      );
      rethrow;
    }
  }

  /// Gets the unique registration token for this device.
  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();

      AppLogger.i(
        '[FirebaseMessagingService] Device token: $token',
      );

      return token;
    } catch (e) {
      AppLogger.e(
        '[FirebaseMessagingService] Error fetching token: $e',
      );
      return null;
    }
  }

  // ================================================================
  // FCM TOKEN REGISTRATION WITH SERVER
  //
  // The backend can only push to a device whose current FCM token is
  // stored against the signed-in user. Registration is idempotent and
  // runs at login, on cold start with an existing session, and whenever
  // FCM rotates the token.
  // ================================================================

  Future<void> registerTokenWithServer({int? userId}) async {
    try {
      final SharedPreferenceService prefs = SharedPreferenceService.instance;

      final String? hash = prefs.getApiHash();
      if (hash == null || hash.isEmpty) {
        AppLogger.d(
          '[FirebaseMessagingService] No session yet — '
          'token registration deferred until login.',
        );
        return;
      }

      final String? token = await getToken();
      if (token == null || token.isEmpty) {
        AppLogger.w(
          '[FirebaseMessagingService] No FCM token available — '
          'device cannot be registered for push.',
        );
        return;
      }

      int? resolvedUserId = userId ?? prefs.getUserId();
      resolvedUserId ??= await _fetchUserId();

      if (resolvedUserId == null || resolvedUserId <= 0) {
        AppLogger.w(
          '[FirebaseMessagingService] User id unknown — '
          'token not registered with server.',
        );
        return;
      }

      if (prefs.getUserId() != resolvedUserId) {
        await prefs.saveUserId(resolvedUserId);
      }

      // A push-capable device needs this row on the server. A single failed
      // request used to leave the device silently unregistered, so retry with
      // backoff before giving up until the next app start / token refresh.
      const int maxAttempts = 3;
      for (int attempt = 1; attempt <= maxAttempts; attempt++) {
        try {
          await ApiService.instance.post(
            ApiConstants.saveDeviceToken,
            data: <String, dynamic>{
              'user_id': resolvedUserId,
              'token': token,
              'platform': defaultTargetPlatform == TargetPlatform.android
                  ? 'android'
                  : 'ios',
              'user_api_hash': hash,
            },
          );

          AppLogger.i(
            '[FirebaseMessagingService] Token registered for user '
            '$resolvedUserId (attempt $attempt).',
          );
          return;
        } catch (e) {
          AppLogger.w(
            '[FirebaseMessagingService] Token registration attempt '
            '$attempt/$maxAttempts failed: $e',
          );

          if (attempt == maxAttempts) {
            AppLogger.e(
              '[FirebaseMessagingService] Token registration gave up; it '
              'will retry on the next app start or token refresh.',
            );
            return;
          }

          await Future<void>.delayed(Duration(seconds: 2 * attempt));
        }
      }
    } catch (e) {
      AppLogger.e(
        '[FirebaseMessagingService] Failed to register token: $e',
      );
    }
  }

  /// Resolves the signed-in user's id for sessions that were created
  /// before the id was persisted locally.
  Future<int?> _fetchUserId() async {
    try {
      final user = await ProfileService.instance.getUserData();
      if (user.userId > 0) return user.userId;
      if (user.data.id > 0) return user.data.id;
    } catch (e) {
      AppLogger.w(
        '[FirebaseMessagingService] Could not resolve user id: $e',
      );
    }
    return null;
  }

  /// Subscribes to FCM token rotations (fire-and-forget, once per process).
  void listenTokenRefresh() {
    if (_tokenRefreshListenerAttached) return;
    _tokenRefreshListenerAttached = true;

    _messaging.onTokenRefresh.listen((String token) {
      AppLogger.i('[FirebaseMessagingService] FCM token refreshed.');
      unawaited(registerTokenWithServer());
    });
  }

  /// Stream of messages received while the app is in the foreground.
  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;

  /// Stream of messages received when the app is opened from a notification.
  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;

  /// Retrieves the message that caused the app to open from a terminated state.
  Future<RemoteMessage?> getInitialMessage() async {
    try {
      return await _messaging.getInitialMessage();
    } catch (e) {
      AppLogger.e(
        '[FirebaseMessagingService] Error getting initial message: $e',
      );
      return null;
    }
  }
}
